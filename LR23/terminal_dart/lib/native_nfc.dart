import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

const uidMaxLen = 10;
const uidHexLen = 21;
const mifareClassic1kBlockCount = 64;
const mifareClassicBlockSize = 16;
const mifareKeySize = 6;
const cardDataBlock = 4;

final class MtCardUid extends Struct {
  @Array(uidMaxLen)
  external Array<Uint8> bytes;

  @IntPtr()
  external int length;

  @Array(uidHexLen)
  external Array<Char> hex;
}

final class MtMifareBlock extends Struct {
  @Array(mifareClassicBlockSize)
  external Array<Uint8> data;

  @Int32()
  external int type;

  @Int32()
  external int authenticated;

  @Int32()
  external int readOk;
}

final class MtCardData extends Struct {
  @Int64()
  external int balance;

  @Uint8()
  external int version;

  @Uint8()
  external int flags;
}

typedef _MtInitNative = Int32 Function(Int32 useMock, Pointer<Utf8> connstring);
typedef _MtInitDart = int Function(int useMock, Pointer<Utf8> connstring);
typedef _MtCloseNative = Void Function();
typedef _MtCloseDart = void Function();
typedef _MtPollUidNative = Int32 Function(Pointer<MtCardUid> outUid);
typedef _MtPollUidDart = int Function(Pointer<MtCardUid> outUid);
typedef _MtReadBlockNative =
    Int32 Function(
      Uint8 blockIndex,
      Pointer<Uint8> key,
      Int32 useKeyB,
      Pointer<Uint8> outData,
    );
typedef _MtReadBlockDart =
    int Function(
      int blockIndex,
      Pointer<Uint8> key,
      int useKeyB,
      Pointer<Uint8> outData,
    );
typedef _MtWriteBlockNative =
    Int32 Function(
      Uint8 blockIndex,
      Pointer<Uint8> key,
      Int32 useKeyB,
      Pointer<Uint8> data,
    );
typedef _MtWriteBlockDart =
    int Function(
      int blockIndex,
      Pointer<Uint8> key,
      int useKeyB,
      Pointer<Uint8> data,
    );
typedef _MtDumpNative =
    Int32 Function(
      Pointer<Uint8> key,
      Int32 useKeyB,
      Pointer<MtMifareBlock> outBlocks,
    );
typedef _MtDumpDart =
    int Function(
      Pointer<Uint8> key,
      int useKeyB,
      Pointer<MtMifareBlock> outBlocks,
    );
typedef _MtReadCardDataNative =
    Int32 Function(
      Pointer<Uint8> key,
      Int32 useKeyB,
      Pointer<MtCardData> outData,
    );
typedef _MtReadCardDataDart =
    int Function(Pointer<Uint8> key, int useKeyB, Pointer<MtCardData> outData);
typedef _MtWriteCardDataNative =
    Int32 Function(
      Pointer<Uint8> key,
      Int32 useKeyB,
      Int64 balance,
      Uint8 flags,
    );
typedef _MtWriteCardDataDart =
    int Function(Pointer<Uint8> key, int useKeyB, int balance, int flags);
typedef _MtMutateCardNative =
    Int32 Function(
      Pointer<Uint8> key,
      Int32 useKeyB,
      Int64 amount,
      Pointer<MtCardData> outData,
    );
typedef _MtMutateCardDart =
    int Function(
      Pointer<Uint8> key,
      int useKeyB,
      int amount,
      Pointer<MtCardData> outData,
    );
typedef _MtLastErrorNative = Pointer<Utf8> Function();
typedef _MtLastErrorDart = Pointer<Utf8> Function();

class NativeNfc {
  NativeNfc({String? libraryPath})
    : _lib = DynamicLibrary.open(_resolveNativeLibraryPath(libraryPath)) {
    _init = _lib.lookupFunction<_MtInitNative, _MtInitDart>('mt_init');
    _close = _lib.lookupFunction<_MtCloseNative, _MtCloseDart>('mt_close');
    _pollUid = _lib.lookupFunction<_MtPollUidNative, _MtPollUidDart>(
      'mt_poll_uid',
    );
    _readBlock = _lib.lookupFunction<_MtReadBlockNative, _MtReadBlockDart>(
      'mt_read_block',
    );
    _writeBlock = _lib.lookupFunction<_MtWriteBlockNative, _MtWriteBlockDart>(
      'mt_write_block',
    );
    _dump = _lib.lookupFunction<_MtDumpNative, _MtDumpDart>(
      'mt_dump_classic_1k',
    );
    _readCardData = _lib
        .lookupFunction<_MtReadCardDataNative, _MtReadCardDataDart>(
          'mt_read_card_data',
        );
    _writeCardData = _lib
        .lookupFunction<_MtWriteCardDataNative, _MtWriteCardDataDart>(
          'mt_write_card_data',
        );
    _debitCard = _lib.lookupFunction<_MtMutateCardNative, _MtMutateCardDart>(
      'mt_debit_card',
    );
    _creditCard = _lib.lookupFunction<_MtMutateCardNative, _MtMutateCardDart>(
      'mt_credit_card',
    );
    _lastError = _lib.lookupFunction<_MtLastErrorNative, _MtLastErrorDart>(
      'mt_last_error',
    );
  }

  final DynamicLibrary _lib;
  late final _MtInitDart _init;
  late final _MtCloseDart _close;
  late final _MtPollUidDart _pollUid;
  late final _MtReadBlockDart _readBlock;
  late final _MtWriteBlockDart _writeBlock;
  late final _MtDumpDart _dump;
  late final _MtReadCardDataDart _readCardData;
  late final _MtWriteCardDataDart _writeCardData;
  late final _MtMutateCardDart _debitCard;
  late final _MtMutateCardDart _creditCard;
  late final _MtLastErrorDart _lastError;

  void open({required bool mock, String? connstring}) {
    final connPtr = connstring == null ? nullptr : connstring.toNativeUtf8();
    try {
      final status = _init(mock ? 1 : 0, connPtr);
      _check(status, 'mt_init');
    } finally {
      if (connPtr != nullptr) {
        calloc.free(connPtr);
      }
    }
  }

  void close() => _close();

  String pollUid() {
    final uid = calloc<MtCardUid>();
    try {
      final status = _pollUid(uid);
      _check(status, 'mt_poll_uid');
      return _charArrayToString(uid.ref.hex, uidHexLen);
    } finally {
      calloc.free(uid);
    }
  }

  List<int> readBlock(
    int blockIndex, {
    String keyHex = 'FFFFFFFFFFFF',
    bool useKeyB = false,
  }) {
    final key = _keyPointer(keyHex);
    final out = calloc<Uint8>(mifareClassicBlockSize);
    try {
      final status = _readBlock(blockIndex, key, useKeyB ? 1 : 0, out);
      _check(status, 'mt_read_block');
      return List<int>.generate(mifareClassicBlockSize, (index) => out[index]);
    } finally {
      calloc.free(key);
      calloc.free(out);
    }
  }

  void writeBlock(
    int blockIndex,
    List<int> data, {
    String keyHex = 'FFFFFFFFFFFF',
    bool useKeyB = false,
  }) {
    if (data.length != mifareClassicBlockSize) {
      throw ArgumentError(
        'Block data must contain $mifareClassicBlockSize bytes',
      );
    }

    final key = _keyPointer(keyHex);
    final dataPointer = calloc<Uint8>(mifareClassicBlockSize);
    try {
      for (var i = 0; i < mifareClassicBlockSize; i++) {
        dataPointer[i] = data[i];
      }
      final status = _writeBlock(blockIndex, key, useKeyB ? 1 : 0, dataPointer);
      _check(status, 'mt_write_block');
    } finally {
      calloc.free(key);
      calloc.free(dataPointer);
    }
  }

  List<MifareBlockDump> dump({
    String keyHex = 'FFFFFFFFFFFF',
    bool useKeyB = false,
  }) {
    final key = _keyPointer(keyHex);
    final blocks = calloc<MtMifareBlock>(mifareClassic1kBlockCount);
    try {
      final status = _dump(key, useKeyB ? 1 : 0, blocks);
      _check(status, 'mt_dump_classic_1k', allowPositive: true);
      return List<MifareBlockDump>.generate(mifareClassic1kBlockCount, (index) {
        final block = blocks[index];
        return MifareBlockDump(
          index: index,
          type: block.type,
          readOk: block.readOk != 0,
          data: List<int>.generate(
            mifareClassicBlockSize,
            (i) => block.data[i],
          ),
        );
      });
    } finally {
      calloc.free(key);
      calloc.free(blocks);
    }
  }

  CardData readCardData({
    String keyHex = 'FFFFFFFFFFFF',
    bool useKeyB = false,
  }) {
    final key = _keyPointer(keyHex);
    final out = calloc<MtCardData>();
    try {
      final status = _readCardData(key, useKeyB ? 1 : 0, out);
      _check(status, 'mt_read_card_data');
      return CardData.fromNative(out.ref);
    } finally {
      calloc.free(key);
      calloc.free(out);
    }
  }

  CardData writeCardData(
    int balance, {
    int flags = 0,
    String keyHex = 'FFFFFFFFFFFF',
    bool useKeyB = false,
  }) {
    final key = _keyPointer(keyHex);
    final out = calloc<MtCardData>();
    try {
      final status = _writeCardData(key, useKeyB ? 1 : 0, balance, flags);
      _check(status, 'mt_write_card_data');
      final readStatus = _readCardData(key, useKeyB ? 1 : 0, out);
      _check(readStatus, 'mt_read_card_data');
      return CardData.fromNative(out.ref);
    } finally {
      calloc.free(key);
      calloc.free(out);
    }
  }

  CardData debitCard(
    int amount, {
    String keyHex = 'FFFFFFFFFFFF',
    bool useKeyB = false,
  }) {
    return _mutateCard(
      _debitCard,
      amount,
      'mt_debit_card',
      keyHex: keyHex,
      useKeyB: useKeyB,
    );
  }

  CardData creditCard(
    int amount, {
    String keyHex = 'FFFFFFFFFFFF',
    bool useKeyB = false,
  }) {
    return _mutateCard(
      _creditCard,
      amount,
      'mt_credit_card',
      keyHex: keyHex,
      useKeyB: useKeyB,
    );
  }

  CardData _mutateCard(
    _MtMutateCardDart operation,
    int amount,
    String operationName, {
    required String keyHex,
    required bool useKeyB,
  }) {
    final key = _keyPointer(keyHex);
    final out = calloc<MtCardData>();
    try {
      final status = operation(key, useKeyB ? 1 : 0, amount, out);
      _check(status, operationName);
      return CardData.fromNative(out.ref);
    } finally {
      calloc.free(key);
      calloc.free(out);
    }
  }

  Pointer<Uint8> _keyPointer(String keyHex) {
    final bytes = parseHex(keyHex, expectedBytes: mifareKeySize);
    final pointer = calloc<Uint8>(mifareKeySize);
    for (var i = 0; i < mifareKeySize; i++) {
      pointer[i] = bytes[i];
    }
    return pointer;
  }

  void _check(int status, String operation, {bool allowPositive = false}) {
    if (status == 0 || (allowPositive && status > 0)) {
      return;
    }
    throw NativeNfcException(
      '$operation failed: ${_lastError().toDartString()}',
    );
  }
}

String _resolveNativeLibraryPath(String? explicitPath) {
  if (explicitPath != null && explicitPath.isNotEmpty) {
    return explicitPath;
  }

  final envPath = Platform.environment['MT_NATIVE_LIB'];
  if (envPath != null && envPath.isNotEmpty) {
    return envPath;
  }

  const relativeNativePath =
      'terminal_native/build/app/libmifare_terminal.dylib';
  final candidates = <String>['../$relativeNativePath', relativeNativePath];

  void addParentCandidates(Directory start) {
    var current = start.absolute;
    for (var i = 0; i < 12; i++) {
      candidates.add('${current.path}/$relativeNativePath');
      candidates.add('${current.path}/../$relativeNativePath');
      final parent = current.parent;
      if (parent.path == current.path) {
        break;
      }
      current = parent;
    }
  }

  addParentCandidates(Directory.current);
  addParentCandidates(File(Platform.resolvedExecutable).parent);

  for (final candidate in candidates) {
    if (File(candidate).existsSync()) {
      return File(candidate).absolute.path;
    }
  }

  return '../$relativeNativePath';
}

class NativeNfcException implements Exception {
  NativeNfcException(this.message);
  final String message;

  @override
  String toString() => message;
}

class MifareBlockDump {
  MifareBlockDump({
    required this.index,
    required this.type,
    required this.readOk,
    required this.data,
  });

  final int index;
  final int type;
  final bool readOk;
  final List<int> data;

  String get typeLabel => switch (type) {
    0 => 'manufacturer',
    2 => 'trailer',
    _ => 'data',
  };
}

class CardData {
  CardData({required this.balance, required this.version, required this.flags});

  factory CardData.fromNative(MtCardData data) {
    return CardData(
      balance: data.balance,
      version: data.version,
      flags: data.flags,
    );
  }

  final int balance;
  final int version;
  final int flags;

  @override
  String toString() =>
      'CardData(balance: $balance, version: $version, flags: $flags)';
}

List<int> parseHex(String hex, {required int expectedBytes}) {
  final normalized = hex.replaceAll(RegExp(r'\s+'), '');
  if (normalized.length != expectedBytes * 2) {
    throw ArgumentError('Expected ${expectedBytes * 2} hex characters');
  }

  final result = <int>[];
  for (var i = 0; i < normalized.length; i += 2) {
    result.add(int.parse(normalized.substring(i, i + 2), radix: 16));
  }
  return result;
}

String bytesToHex(List<int> bytes) {
  return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join('');
}

String _charArrayToString(Array<Char> chars, int maxLength) {
  final codes = <int>[];
  for (var i = 0; i < maxLength; i++) {
    final value = chars[i];
    if (value == 0) {
      break;
    }
    codes.add(value);
  }
  return String.fromCharCodes(codes);
}
