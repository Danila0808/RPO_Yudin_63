#include "mifare_terminal.h"

#include <libusb.h>
#include <mifare.h>
#include <nfc/nfc.h>
#include <stdbool.h>
#include <limits.h>
#include <stdio.h>
#include <string.h>

static nfc_context *g_context = NULL;
static nfc_device *g_device = NULL;
static bool g_mock = true;
static char g_last_error[256] = "ok";
static uint8_t g_mock_blocks[MT_MIFARE_CLASSIC_1K_BLOCK_COUNT][MT_MIFARE_CLASSIC_BLOCK_SIZE];
static bool g_mock_blocks_initialized = false;

static const uint8_t g_default_mock_uid[] = {0x1d, 0xfc, 0x7d, 0x05};
static const uint8_t g_card_magic[] = {'R', 'P', 'O', '4'};

static int mt_encode_card_block(int64_t balance, uint8_t flags, uint8_t out_block[MT_MIFARE_CLASSIC_BLOCK_SIZE]);

static void mt_set_error(const char *message)
{
  if (message == NULL) {
    message = "unknown error";
  }
  snprintf(g_last_error, sizeof(g_last_error), "%s", message);
}

static void mt_set_nfc_error(const char *prefix)
{
  const char *details = g_device != NULL ? nfc_strerror(g_device) : "nfc device is not open";
  snprintf(g_last_error, sizeof(g_last_error), "%s: %s", prefix, details);
}

static void mt_init_mock_blocks(void)
{
  if (g_mock_blocks_initialized) {
    return;
  }

  memset(g_mock_blocks, 0, sizeof(g_mock_blocks));
  memcpy(g_mock_blocks[0], g_default_mock_uid, sizeof(g_default_mock_uid));
  g_mock_blocks[0][4] = (uint8_t)(g_mock_blocks[0][0] ^ g_mock_blocks[0][1] ^ g_mock_blocks[0][2] ^ g_mock_blocks[0][3]);
  g_mock_blocks[0][5] = 0x08;
  g_mock_blocks[0][6] = 0x00;
  g_mock_blocks[0][7] = 0x04;

  for (uint8_t block = 0; block < MT_MIFARE_CLASSIC_1K_BLOCK_COUNT; block++) {
    if (mt_get_block_type(block) == MT_BLOCK_TRAILER) {
      memset(g_mock_blocks[block], 0xff, 6);
      g_mock_blocks[block][6] = 0xff;
      g_mock_blocks[block][7] = 0x07;
      g_mock_blocks[block][8] = 0x80;
      g_mock_blocks[block][9] = 0x69;
      memset(g_mock_blocks[block] + 10, 0xff, 6);
    }
  }
  mt_encode_card_block(0, 0, g_mock_blocks[MT_CARD_DATA_BLOCK]);

  g_mock_blocks_initialized = true;
}

static void mt_uid_to_hex(mt_card_uid *out_uid)
{
  static const char hex[] = "0123456789abcdef";
  size_t pos = 0;

  for (size_t i = 0; i < out_uid->length && pos + 2 < MT_UID_HEX_LEN; i++) {
    out_uid->hex[pos++] = hex[(out_uid->bytes[i] >> 4) & 0x0f];
    out_uid->hex[pos++] = hex[out_uid->bytes[i] & 0x0f];
  }
  out_uid->hex[pos] = '\0';
}

static uint16_t mt_crc16_ccitt(const uint8_t *data, size_t len)
{
  uint16_t crc = 0xffff;
  for (size_t i = 0; i < len; i++) {
    crc ^= (uint16_t)data[i] << 8;
    for (int bit = 0; bit < 8; bit++) {
      if ((crc & 0x8000) != 0) {
        crc = (uint16_t)((crc << 1) ^ 0x1021);
      } else {
        crc = (uint16_t)(crc << 1);
      }
    }
  }
  return crc;
}

static void mt_write_i64_le(uint8_t *out, int64_t value)
{
  uint64_t raw = (uint64_t)value;
  for (size_t i = 0; i < 8; i++) {
    out[i] = (uint8_t)((raw >> (i * 8)) & 0xff);
  }
}

static int64_t mt_read_i64_le(const uint8_t *data)
{
  uint64_t raw = 0;
  for (size_t i = 0; i < 8; i++) {
    raw |= (uint64_t)data[i] << (i * 8);
  }
  return (int64_t)raw;
}

static int mt_encode_card_block(int64_t balance, uint8_t flags, uint8_t out_block[MT_MIFARE_CLASSIC_BLOCK_SIZE])
{
  if (out_block == NULL) {
    mt_set_error("out_block is required");
    return MT_ERR_ARGUMENT;
  }
  if (balance < 0) {
    mt_set_error("card balance cannot be negative");
    return MT_ERR_BALANCE;
  }

  memset(out_block, 0, MT_MIFARE_CLASSIC_BLOCK_SIZE);
  memcpy(out_block, g_card_magic, sizeof(g_card_magic));
  out_block[4] = MT_CARD_FORMAT_VERSION;
  out_block[5] = flags;
  mt_write_i64_le(out_block + 6, balance);

  uint16_t crc = mt_crc16_ccitt(out_block, 14);
  out_block[14] = (uint8_t)(crc & 0xff);
  out_block[15] = (uint8_t)((crc >> 8) & 0xff);
  return MT_OK;
}

static int mt_decode_card_block(const uint8_t block[MT_MIFARE_CLASSIC_BLOCK_SIZE], mt_card_data *out_data)
{
  if (block == NULL || out_data == NULL) {
    mt_set_error("block and out_data are required");
    return MT_ERR_ARGUMENT;
  }
  if (memcmp(block, g_card_magic, sizeof(g_card_magic)) != 0) {
    mt_set_error("card data block has unknown magic");
    return MT_ERR_CARD_FORMAT;
  }
  if (block[4] != MT_CARD_FORMAT_VERSION) {
    mt_set_error("unsupported card data format version");
    return MT_ERR_CARD_FORMAT;
  }

  uint16_t expected_crc = mt_crc16_ccitt(block, 14);
  uint16_t actual_crc = (uint16_t)block[14] | ((uint16_t)block[15] << 8);
  if (actual_crc != expected_crc) {
    mt_set_error("card data checksum mismatch");
    return MT_ERR_CARD_FORMAT;
  }

  int64_t balance = mt_read_i64_le(block + 6);
  if (balance < 0) {
    mt_set_error("card data balance is negative");
    return MT_ERR_CARD_FORMAT;
  }

  out_data->balance = balance;
  out_data->version = block[4];
  out_data->flags = block[5];
  mt_set_error("ok");
  return MT_OK;
}

int mt_init(int use_mock, const char *connstring)
{
  mt_close();
  g_mock = use_mock != 0;
  mt_set_error("ok");

  if (g_mock) {
    mt_init_mock_blocks();
    return MT_OK;
  }

  nfc_init(&g_context);
  if (g_context == NULL) {
    mt_set_error("nfc_init failed");
    return MT_ERR_NFC_INIT;
  }

  g_device = nfc_open(g_context, (connstring != NULL && connstring[0] != '\0') ? connstring : NULL);
  if (g_device == NULL) {
    mt_set_error("nfc_open failed");
    mt_close();
    return MT_ERR_NFC_OPEN;
  }

  if (nfc_initiator_init(g_device) < 0) {
    mt_set_nfc_error("nfc_initiator_init failed");
    mt_close();
    return MT_ERR_NFC_OPERATION;
  }

  return MT_OK;
}

void mt_close(void)
{
  if (g_device != NULL) {
    nfc_close(g_device);
    g_device = NULL;
  }

  if (g_context != NULL) {
    nfc_exit(g_context);
    g_context = NULL;
  }
}

int mt_poll_uid(mt_card_uid *out_uid)
{
  if (out_uid == NULL) {
    mt_set_error("out_uid is null");
    return MT_ERR_ARGUMENT;
  }

  memset(out_uid, 0, sizeof(*out_uid));

  if (g_mock) {
    mt_init_mock_blocks();
    memcpy(out_uid->bytes, g_default_mock_uid, sizeof(g_default_mock_uid));
    out_uid->length = sizeof(g_default_mock_uid);
    mt_uid_to_hex(out_uid);
    mt_set_error("ok");
    return MT_OK;
  }

  if (g_device == NULL) {
    mt_set_error("nfc device is not initialized");
    return MT_ERR_NFC_OPEN;
  }

  const nfc_modulation modulation = {
    .nmt = NMT_ISO14443A,
    .nbr = NBR_106,
  };
  nfc_target target;
  memset(&target, 0, sizeof(target));

  int selected = nfc_initiator_select_passive_target(g_device, modulation, NULL, 0, &target);
  if (selected <= 0) {
    mt_set_nfc_error("no ISO14443A card selected");
    return MT_ERR_NO_CARD;
  }

  size_t uid_len = target.nti.nai.szUidLen;
  if (uid_len > MT_UID_MAX_LEN) {
    uid_len = MT_UID_MAX_LEN;
  }

  memcpy(out_uid->bytes, target.nti.nai.abtUid, uid_len);
  out_uid->length = uid_len;
  mt_uid_to_hex(out_uid);
  mt_set_error("ok");
  return MT_OK;
}

static int mt_validate_block_index(uint8_t block_index)
{
  if (block_index >= MT_MIFARE_CLASSIC_1K_BLOCK_COUNT) {
    mt_set_error("MIFARE Classic 1K block index must be in 0..63");
    return MT_ERR_ARGUMENT;
  }
  return MT_OK;
}

static int mt_select_real_card(nfc_target *target)
{
  if (g_device == NULL) {
    mt_set_error("nfc device is not initialized");
    return MT_ERR_NFC_OPEN;
  }

  const nfc_modulation modulation = {
    .nmt = NMT_ISO14443A,
    .nbr = NBR_106,
  };

  memset(target, 0, sizeof(*target));
  int selected = nfc_initiator_select_passive_target(g_device, modulation, NULL, 0, target);
  if (selected <= 0) {
    mt_set_nfc_error("no ISO14443A card selected");
    return MT_ERR_NO_CARD;
  }

  if (target->nti.nai.szUidLen < 4) {
    mt_set_error("selected card UID is too short for MIFARE Classic authentication");
    return MT_ERR_NFC_OPERATION;
  }

  return MT_OK;
}

static int mt_authenticate_real_block(uint8_t block_index, const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, const nfc_target *target)
{
  mifare_param params;
  memset(&params, 0, sizeof(params));
  memcpy(params.mpa.abtKey, key, MT_MIFARE_KEY_SIZE);
  memcpy(params.mpa.abtAuthUid, target->nti.nai.abtUid + target->nti.nai.szUidLen - 4, 4);

  mifare_cmd auth_cmd = use_key_b ? MC_AUTH_B : MC_AUTH_A;
  if (!nfc_initiator_mifare_cmd(g_device, auth_cmd, block_index, &params)) {
    mt_set_nfc_error("MIFARE authentication failed");
    return MT_ERR_AUTH;
  }

  return MT_OK;
}

mt_block_type mt_get_block_type(uint8_t block_index)
{
  if (block_index == 0) {
    return MT_BLOCK_MANUFACTURER;
  }
  if ((block_index + 1) % 4 == 0) {
    return MT_BLOCK_TRAILER;
  }
  return MT_BLOCK_DATA;
}

int mt_read_block(uint8_t block_index, const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, uint8_t out_data[MT_MIFARE_CLASSIC_BLOCK_SIZE])
{
  int status = mt_validate_block_index(block_index);
  if (status != MT_OK) {
    return status;
  }
  if (key == NULL || out_data == NULL) {
    mt_set_error("key and out_data are required");
    return MT_ERR_ARGUMENT;
  }

  if (g_mock) {
    mt_init_mock_blocks();
    memcpy(out_data, g_mock_blocks[block_index], MT_MIFARE_CLASSIC_BLOCK_SIZE);
    mt_set_error("ok");
    return MT_OK;
  }

  nfc_target target;
  status = mt_select_real_card(&target);
  if (status != MT_OK) {
    return status;
  }

  status = mt_authenticate_real_block(block_index, key, use_key_b, &target);
  if (status != MT_OK) {
    return status;
  }

  mifare_param params;
  memset(&params, 0, sizeof(params));
  if (!nfc_initiator_mifare_cmd(g_device, MC_READ, block_index, &params)) {
    mt_set_nfc_error("MIFARE block read failed");
    return MT_ERR_READ;
  }

  memcpy(out_data, params.mpd.abtData, MT_MIFARE_CLASSIC_BLOCK_SIZE);
  mt_set_error("ok");
  return MT_OK;
}

int mt_write_block(uint8_t block_index, const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, const uint8_t data[MT_MIFARE_CLASSIC_BLOCK_SIZE])
{
  int status = mt_validate_block_index(block_index);
  if (status != MT_OK) {
    return status;
  }
  if (key == NULL || data == NULL) {
    mt_set_error("key and data are required");
    return MT_ERR_ARGUMENT;
  }
  if (mt_get_block_type(block_index) != MT_BLOCK_DATA) {
    mt_set_error("refusing to write manufacturer or trailer block");
    return MT_ERR_PROTECTED_BLOCK;
  }

  if (g_mock) {
    mt_init_mock_blocks();
    memcpy(g_mock_blocks[block_index], data, MT_MIFARE_CLASSIC_BLOCK_SIZE);
    mt_set_error("ok");
    return MT_OK;
  }

  nfc_target target;
  status = mt_select_real_card(&target);
  if (status != MT_OK) {
    return status;
  }

  status = mt_authenticate_real_block(block_index, key, use_key_b, &target);
  if (status != MT_OK) {
    return status;
  }

  mifare_param params;
  memset(&params, 0, sizeof(params));
  memcpy(params.mpd.abtData, data, MT_MIFARE_CLASSIC_BLOCK_SIZE);
  if (!nfc_initiator_mifare_cmd(g_device, MC_WRITE, block_index, &params)) {
    mt_set_nfc_error("MIFARE block write failed");
    return MT_ERR_WRITE;
  }

  mt_set_error("ok");
  return MT_OK;
}

int mt_dump_classic_1k(const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, mt_mifare_block out_blocks[MT_MIFARE_CLASSIC_1K_BLOCK_COUNT])
{
  if (key == NULL || out_blocks == NULL) {
    mt_set_error("key and out_blocks are required");
    return MT_ERR_ARGUMENT;
  }

  memset(out_blocks, 0, sizeof(mt_mifare_block) * MT_MIFARE_CLASSIC_1K_BLOCK_COUNT);
  int read_count = 0;

  for (uint8_t block = 0; block < MT_MIFARE_CLASSIC_1K_BLOCK_COUNT; block++) {
    out_blocks[block].type = mt_get_block_type(block);

    int status = mt_read_block(block, key, use_key_b, out_blocks[block].data);
    if (status == MT_OK) {
      out_blocks[block].authenticated = 1;
      out_blocks[block].read_ok = 1;
      read_count++;
    } else if (status == MT_ERR_AUTH) {
      out_blocks[block].authenticated = 0;
      out_blocks[block].read_ok = 0;
    } else {
      return status;
    }
  }

  snprintf(g_last_error, sizeof(g_last_error), "read %d of %d blocks", read_count, MT_MIFARE_CLASSIC_1K_BLOCK_COUNT);
  return read_count;
}

int mt_read_card_data(const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, mt_card_data *out_data)
{
  if (key == NULL || out_data == NULL) {
    mt_set_error("key and out_data are required");
    return MT_ERR_ARGUMENT;
  }

  uint8_t block[MT_MIFARE_CLASSIC_BLOCK_SIZE];
  int status = mt_read_block(MT_CARD_DATA_BLOCK, key, use_key_b, block);
  if (status != MT_OK) {
    return status;
  }

  return mt_decode_card_block(block, out_data);
}

int mt_write_card_data(const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, int64_t balance, uint8_t flags)
{
  if (key == NULL) {
    mt_set_error("key is required");
    return MT_ERR_ARGUMENT;
  }

  uint8_t block[MT_MIFARE_CLASSIC_BLOCK_SIZE];
  int status = mt_encode_card_block(balance, flags, block);
  if (status != MT_OK) {
    return status;
  }

  return mt_write_block(MT_CARD_DATA_BLOCK, key, use_key_b, block);
}

int mt_debit_card(const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, int64_t amount, mt_card_data *out_data)
{
  if (amount <= 0) {
    mt_set_error("debit amount must be positive");
    return MT_ERR_ARGUMENT;
  }

  mt_card_data current;
  int status = mt_read_card_data(key, use_key_b, &current);
  if (status != MT_OK) {
    return status;
  }
  if (current.balance < amount) {
    mt_set_error("insufficient card balance");
    return MT_ERR_BALANCE;
  }

  current.balance -= amount;
  status = mt_write_card_data(key, use_key_b, current.balance, current.flags);
  if (status != MT_OK) {
    return status;
  }

  if (out_data != NULL) {
    *out_data = current;
  }
  mt_set_error("ok");
  return MT_OK;
}

int mt_credit_card(const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, int64_t amount, mt_card_data *out_data)
{
  if (amount <= 0) {
    mt_set_error("credit amount must be positive");
    return MT_ERR_ARGUMENT;
  }

  mt_card_data current;
  int status = mt_read_card_data(key, use_key_b, &current);
  if (status != MT_OK) {
    return status;
  }
  if (current.balance > INT64_MAX - amount) {
    mt_set_error("card balance overflow");
    return MT_ERR_BALANCE;
  }

  current.balance += amount;
  status = mt_write_card_data(key, use_key_b, current.balance, current.flags);
  if (status != MT_OK) {
    return status;
  }

  if (out_data != NULL) {
    *out_data = current;
  }
  mt_set_error("ok");
  return MT_OK;
}

const char *mt_last_error(void)
{
  return g_last_error;
}

const char *mt_libusb_runtime_version(void)
{
  static char version[64];
  const struct libusb_version *libusb_version = libusb_get_version();
  snprintf(
    version,
    sizeof(version),
    "%u.%u.%u.%u",
    libusb_version->major,
    libusb_version->minor,
    libusb_version->micro,
    libusb_version->nano);
  return version;
}
