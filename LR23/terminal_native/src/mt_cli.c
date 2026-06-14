#include "mifare_terminal.h"

#include <ctype.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const uint8_t DEFAULT_KEY_A[MT_MIFARE_KEY_SIZE] = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff};

static void print_usage(const char *program)
{
  fprintf(stderr, "Usage:\n");
  fprintf(stderr, "  %s --mock uid\n", program);
  fprintf(stderr, "  %s --connstring <libnfc-connstring> uid\n", program);
  fprintf(stderr, "  %s --connstring <libnfc-connstring> read-block <0-63> [key-hex] [A|B]\n", program);
  fprintf(stderr, "  %s --connstring <libnfc-connstring> dump [key-hex] [A|B]\n", program);
  fprintf(stderr, "  %s --connstring <libnfc-connstring> write-block-hex <0-63> <32-hex-bytes> [key-hex] [A|B]\n", program);
  fprintf(stderr, "  %s --connstring <libnfc-connstring> card-read [key-hex] [A|B]\n", program);
  fprintf(stderr, "  %s --connstring <libnfc-connstring> card-write <balance> [key-hex] [A|B]\n", program);
  fprintf(stderr, "  %s --connstring <libnfc-connstring> card-debit <amount> [key-hex] [A|B]\n", program);
  fprintf(stderr, "  %s --connstring <libnfc-connstring> card-credit <amount> [key-hex] [A|B]\n", program);
  fprintf(stderr, "  %s libusb-version\n", program);
}

static int hex_nibble(char c)
{
  if (c >= '0' && c <= '9') {
    return c - '0';
  }
  c = (char)tolower((unsigned char)c);
  if (c >= 'a' && c <= 'f') {
    return c - 'a' + 10;
  }
  return -1;
}

static int parse_hex_bytes(const char *hex, uint8_t *out, size_t out_len)
{
  if (hex == NULL || out == NULL || strlen(hex) != out_len * 2) {
    return 0;
  }

  for (size_t i = 0; i < out_len; i++) {
    int high = hex_nibble(hex[i * 2]);
    int low = hex_nibble(hex[i * 2 + 1]);
    if (high < 0 || low < 0) {
      return 0;
    }
    out[i] = (uint8_t)((high << 4) | low);
  }

  return 1;
}

static int parse_block_index(const char *raw, uint8_t *out)
{
  if (raw == NULL || out == NULL) {
    return 0;
  }

  char *end = NULL;
  long value = strtol(raw, &end, 10);
  if (*raw == '\0' || *end != '\0' || value < 0 || value >= MT_MIFARE_CLASSIC_1K_BLOCK_COUNT) {
    return 0;
  }

  *out = (uint8_t)value;
  return 1;
}

static int parse_key_type(const char *raw)
{
  if (raw == NULL) {
    return 0;
  }
  return raw[0] == 'B' || raw[0] == 'b';
}

static int parse_positive_i64(const char *raw, int64_t *out)
{
  if (raw == NULL || out == NULL) {
    return 0;
  }

  char *end = NULL;
  long long value = strtoll(raw, &end, 10);
  if (*raw == '\0' || *end != '\0' || value < 0) {
    return 0;
  }

  *out = (int64_t)value;
  return 1;
}

static void parse_optional_key_args(int argc, char **argv, int key_arg_index, uint8_t key[MT_MIFARE_KEY_SIZE], int *use_key_b)
{
  if (key_arg_index < argc && !parse_hex_bytes(argv[key_arg_index], key, MT_MIFARE_KEY_SIZE)) {
    fprintf(stderr, "Invalid key hex, expected 12 hex characters\n");
    exit(2);
  }
  if (key_arg_index + 1 < argc) {
    *use_key_b = parse_key_type(argv[key_arg_index + 1]);
  }
}

static void print_block_hex(uint8_t block_index, const uint8_t data[MT_MIFARE_CLASSIC_BLOCK_SIZE], mt_block_type type, int read_ok)
{
  const char *type_label = "data";
  if (type == MT_BLOCK_MANUFACTURER) {
    type_label = "manufacturer";
  } else if (type == MT_BLOCK_TRAILER) {
    type_label = "trailer";
  }

  printf("%02u %-12s %s ", block_index, type_label, read_ok ? "ok  " : "fail");
  if (read_ok) {
    for (size_t i = 0; i < MT_MIFARE_CLASSIC_BLOCK_SIZE; i++) {
      printf("%02x", data[i]);
      if (i + 1 < MT_MIFARE_CLASSIC_BLOCK_SIZE) {
        putchar(' ');
      }
    }
  }
  putchar('\n');
}

static void print_card_data(const mt_card_data *data)
{
  printf("Card data: version=%u flags=%u balance=%lld\n", data->version, data->flags, (long long)data->balance);
}

int main(int argc, char **argv)
{
  int use_mock = 0;
  const char *connstring = NULL;
  int command_index = 0;

  for (int i = 1; i < argc; i++) {
    if (strcmp(argv[i], "--mock") == 0) {
      use_mock = 1;
      continue;
    }
    if (strcmp(argv[i], "--connstring") == 0 && i + 1 < argc) {
      connstring = argv[++i];
      continue;
    }
    command_index = i;
    break;
  }

  if (command_index == 0) {
    print_usage(argv[0]);
    return 2;
  }

  const char *command = argv[command_index];

  if (strcmp(command, "libusb-version") == 0) {
    printf("%s\n", mt_libusb_runtime_version());
    return 0;
  }

  uint8_t key[MT_MIFARE_KEY_SIZE];
  memcpy(key, DEFAULT_KEY_A, sizeof(key));
  int use_key_b = 0;

  if (strcmp(command, "uid") == 0) {
    int status = mt_init(use_mock, connstring);
    if (status != MT_OK) {
      fprintf(stderr, "mt_init failed: %s\n", mt_last_error());
      return 1;
    }

    mt_card_uid uid;
    status = mt_poll_uid(&uid);
    mt_close();

    if (status != MT_OK) {
      fprintf(stderr, "mt_poll_uid failed: %s\n", mt_last_error());
      return 1;
    }

    printf("UID: %s\n", uid.hex);
    return 0;
  }

  if (strcmp(command, "read-block") == 0) {
    if (command_index + 1 >= argc) {
      print_usage(argv[0]);
      return 2;
    }

    uint8_t block_index = 0;
    if (!parse_block_index(argv[command_index + 1], &block_index)) {
      fprintf(stderr, "Invalid block index: %s\n", argv[command_index + 1]);
      return 2;
    }
    if (command_index + 2 < argc && !parse_hex_bytes(argv[command_index + 2], key, sizeof(key))) {
      fprintf(stderr, "Invalid key hex, expected 12 hex characters\n");
      return 2;
    }
    if (command_index + 3 < argc) {
      use_key_b = parse_key_type(argv[command_index + 3]);
    }

    int status = mt_init(use_mock, connstring);
    if (status != MT_OK) {
      fprintf(stderr, "mt_init failed: %s\n", mt_last_error());
      return 1;
    }

    uint8_t data[MT_MIFARE_CLASSIC_BLOCK_SIZE];
    status = mt_read_block(block_index, key, use_key_b, data);
    mt_close();

    if (status != MT_OK) {
      fprintf(stderr, "mt_read_block failed: %s\n", mt_last_error());
      return 1;
    }

    print_block_hex(block_index, data, mt_get_block_type(block_index), 1);
    return 0;
  }

  if (strcmp(command, "dump") == 0) {
    if (command_index + 1 < argc && !parse_hex_bytes(argv[command_index + 1], key, sizeof(key))) {
      fprintf(stderr, "Invalid key hex, expected 12 hex characters\n");
      return 2;
    }
    if (command_index + 2 < argc) {
      use_key_b = parse_key_type(argv[command_index + 2]);
    }

    int status = mt_init(use_mock, connstring);
    if (status != MT_OK) {
      fprintf(stderr, "mt_init failed: %s\n", mt_last_error());
      return 1;
    }

    mt_mifare_block blocks[MT_MIFARE_CLASSIC_1K_BLOCK_COUNT];
    status = mt_dump_classic_1k(key, use_key_b, blocks);
    mt_close();

    if (status < 0) {
      fprintf(stderr, "mt_dump_classic_1k failed: %s\n", mt_last_error());
      return 1;
    }

    for (uint8_t block = 0; block < MT_MIFARE_CLASSIC_1K_BLOCK_COUNT; block++) {
      print_block_hex(block, blocks[block].data, blocks[block].type, blocks[block].read_ok);
    }
    fprintf(stderr, "%s\n", mt_last_error());
    return 0;
  }

  if (strcmp(command, "write-block-hex") == 0) {
    if (command_index + 2 >= argc) {
      print_usage(argv[0]);
      return 2;
    }

    uint8_t block_index = 0;
    uint8_t data[MT_MIFARE_CLASSIC_BLOCK_SIZE];
    if (!parse_block_index(argv[command_index + 1], &block_index)) {
      fprintf(stderr, "Invalid block index: %s\n", argv[command_index + 1]);
      return 2;
    }
    if (!parse_hex_bytes(argv[command_index + 2], data, sizeof(data))) {
      fprintf(stderr, "Invalid block data hex, expected 32 hex characters\n");
      return 2;
    }
    if (command_index + 3 < argc && !parse_hex_bytes(argv[command_index + 3], key, sizeof(key))) {
      fprintf(stderr, "Invalid key hex, expected 12 hex characters\n");
      return 2;
    }
    if (command_index + 4 < argc) {
      use_key_b = parse_key_type(argv[command_index + 4]);
    }

    int status = mt_init(use_mock, connstring);
    if (status != MT_OK) {
      fprintf(stderr, "mt_init failed: %s\n", mt_last_error());
      return 1;
    }

    status = mt_write_block(block_index, key, use_key_b, data);
    mt_close();

    if (status != MT_OK) {
      fprintf(stderr, "mt_write_block failed: %s\n", mt_last_error());
      return 1;
    }

    printf("Wrote block %u\n", block_index);
    return 0;
  }

  if (strcmp(command, "card-read") == 0) {
    parse_optional_key_args(argc, argv, command_index + 1, key, &use_key_b);

    int status = mt_init(use_mock, connstring);
    if (status != MT_OK) {
      fprintf(stderr, "mt_init failed: %s\n", mt_last_error());
      return 1;
    }

    mt_card_data data;
    status = mt_read_card_data(key, use_key_b, &data);
    mt_close();

    if (status != MT_OK) {
      fprintf(stderr, "mt_read_card_data failed: %s\n", mt_last_error());
      return 1;
    }

    print_card_data(&data);
    return 0;
  }

  if (strcmp(command, "card-write") == 0 || strcmp(command, "card-debit") == 0 || strcmp(command, "card-credit") == 0) {
    if (command_index + 1 >= argc) {
      print_usage(argv[0]);
      return 2;
    }

    int64_t amount_or_balance = 0;
    if (!parse_positive_i64(argv[command_index + 1], &amount_or_balance)) {
      fprintf(stderr, "Invalid amount/balance: %s\n", argv[command_index + 1]);
      return 2;
    }

    parse_optional_key_args(argc, argv, command_index + 2, key, &use_key_b);

    int status = mt_init(use_mock, connstring);
    if (status != MT_OK) {
      fprintf(stderr, "mt_init failed: %s\n", mt_last_error());
      return 1;
    }

    mt_card_data data;
    if (strcmp(command, "card-write") == 0) {
      status = mt_write_card_data(key, use_key_b, amount_or_balance, 0);
      if (status == MT_OK) {
        status = mt_read_card_data(key, use_key_b, &data);
      }
    } else if (strcmp(command, "card-debit") == 0) {
      status = mt_debit_card(key, use_key_b, amount_or_balance, &data);
    } else {
      status = mt_credit_card(key, use_key_b, amount_or_balance, &data);
    }
    mt_close();

    if (status != MT_OK) {
      fprintf(stderr, "%s failed: %s\n", command, mt_last_error());
      return 1;
    }

    print_card_data(&data);
    return 0;
  }

  {
    print_usage(argv[0]);
    return 2;
  }
}
