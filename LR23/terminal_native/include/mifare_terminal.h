#ifndef MIFARE_TERMINAL_H
#define MIFARE_TERMINAL_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define MT_UID_MAX_LEN 10
#define MT_UID_HEX_LEN 21
#define MT_MIFARE_CLASSIC_1K_BLOCK_COUNT 64
#define MT_MIFARE_CLASSIC_BLOCK_SIZE 16
#define MT_MIFARE_KEY_SIZE 6
#define MT_CARD_DATA_BLOCK 4
#define MT_CARD_FORMAT_VERSION 1

typedef enum {
  MT_OK = 0,
  MT_ERR_ARGUMENT = -1,
  MT_ERR_NFC_INIT = -2,
  MT_ERR_NFC_OPEN = -3,
  MT_ERR_NFC_OPERATION = -4,
  MT_ERR_NO_CARD = -5,
  MT_ERR_AUTH = -6,
  MT_ERR_READ = -7,
  MT_ERR_WRITE = -8,
  MT_ERR_PROTECTED_BLOCK = -9,
  MT_ERR_CARD_FORMAT = -10,
  MT_ERR_BALANCE = -11
} mt_status;

typedef struct {
  uint8_t bytes[MT_UID_MAX_LEN];
  size_t length;
  char hex[MT_UID_HEX_LEN];
} mt_card_uid;

typedef enum {
  MT_BLOCK_MANUFACTURER = 0,
  MT_BLOCK_DATA = 1,
  MT_BLOCK_TRAILER = 2
} mt_block_type;

typedef struct {
  uint8_t data[MT_MIFARE_CLASSIC_BLOCK_SIZE];
  mt_block_type type;
  int authenticated;
  int read_ok;
} mt_mifare_block;

typedef struct {
  int64_t balance;
  uint8_t version;
  uint8_t flags;
} mt_card_data;

int mt_init(int use_mock, const char *connstring);
void mt_close(void);
int mt_poll_uid(mt_card_uid *out_uid);
mt_block_type mt_get_block_type(uint8_t block_index);
int mt_read_block(uint8_t block_index, const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, uint8_t out_data[MT_MIFARE_CLASSIC_BLOCK_SIZE]);
int mt_write_block(uint8_t block_index, const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, const uint8_t data[MT_MIFARE_CLASSIC_BLOCK_SIZE]);
int mt_dump_classic_1k(const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, mt_mifare_block out_blocks[MT_MIFARE_CLASSIC_1K_BLOCK_COUNT]);
int mt_read_card_data(const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, mt_card_data *out_data);
int mt_write_card_data(const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, int64_t balance, uint8_t flags);
int mt_debit_card(const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, int64_t amount, mt_card_data *out_data);
int mt_credit_card(const uint8_t key[MT_MIFARE_KEY_SIZE], int use_key_b, int64_t amount, mt_card_data *out_data);
const char *mt_last_error(void);
const char *mt_libusb_runtime_version(void);

#ifdef __cplusplus
}
#endif

#endif
