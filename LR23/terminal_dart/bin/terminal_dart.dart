import 'package:terminal_dart/backend_api.dart';
import 'package:terminal_dart/native_nfc.dart';

const defaultConnstring = 'pn532_uart:/dev/cu.usbserial-TFGTPBFT:115200';

Future<void> main(List<String> arguments) async {
  if (arguments.isEmpty) {
    printUsage();
    return;
  }

  final mock = arguments.contains('--mock');
  final connstring = _option(arguments, '--connstring') ?? defaultConnstring;
  final command = arguments.firstWhere(
    (item) => !item.startsWith('--') && item != connstring,
  );

  switch (command) {
    case 'uid':
      final nfc = NativeNfc();
      nfc.open(mock: mock, connstring: mock ? null : connstring);
      try {
        print(nfc.pollUid());
      } finally {
        nfc.close();
      }
    case 'read-block':
      final index = int.parse(_positionalAfter(arguments, 'read-block') ?? '4');
      final nfc = NativeNfc();
      nfc.open(mock: mock, connstring: mock ? null : connstring);
      try {
        print(bytesToHex(nfc.readBlock(index)));
      } finally {
        nfc.close();
      }
    case 'dump':
      final nfc = NativeNfc();
      nfc.open(mock: mock, connstring: mock ? null : connstring);
      try {
        for (final block in nfc.dump()) {
          print(
            '${block.index.toString().padLeft(2, '0')} ${block.typeLabel.padRight(12)} ${block.readOk ? bytesToHex(block.data) : 'failed'}',
          );
        }
      } finally {
        nfc.close();
      }
    case 'card-read':
      final nfc = NativeNfc();
      nfc.open(mock: mock, connstring: mock ? null : connstring);
      try {
        print(nfc.readCardData());
      } finally {
        nfc.close();
      }
    case 'card-write':
      final balance = int.parse(
        _positionalAfter(arguments, 'card-write') ?? '0',
      );
      final nfc = NativeNfc();
      nfc.open(mock: mock, connstring: mock ? null : connstring);
      try {
        print(nfc.writeCardData(balance));
      } finally {
        nfc.close();
      }
    case 'card-debit':
      final amount = int.parse(
        _positionalAfter(arguments, 'card-debit') ?? '0',
      );
      final nfc = NativeNfc();
      nfc.open(mock: mock, connstring: mock ? null : connstring);
      try {
        print(nfc.debitCard(amount));
      } finally {
        nfc.close();
      }
    case 'card-credit':
      final amount = int.parse(
        _positionalAfter(arguments, 'card-credit') ?? '0',
      );
      final nfc = NativeNfc();
      nfc.open(mock: mock, connstring: mock ? null : connstring);
      try {
        print(nfc.creditCard(amount));
      } finally {
        nfc.close();
      }
    case 'backend-health':
      final api = BackendApi();
      print(await api.health());
    case 'terminal-card':
      final cardNumber = _positionalAfter(arguments, 'terminal-card');
      if (cardNumber == null) {
        throw ArgumentError('terminal-card requires card number');
      }
      final api = BackendApi();
      final token = await _terminalToken(api, arguments);
      print(await api.getTerminalCard(token: token, cardNumber: cardNumber));
    case 'terminal-sync':
      final cardNumber = _positionalAfter(arguments, 'terminal-sync');
      if (cardNumber == null) {
        throw ArgumentError('terminal-sync requires card number');
      }
      final api = BackendApi();
      final token = await _terminalToken(api, arguments);
      print(await api.syncTerminalCard(token: token, cardNumber: cardNumber));
    case 'terminal-top-up':
      final cardNumber = _positionalAfter(arguments, 'terminal-top-up');
      if (cardNumber == null) {
        throw ArgumentError('terminal-top-up requires card number');
      }
      final amount = int.parse(_option(arguments, '--amount') ?? '1');
      final api = BackendApi();
      final token = await _terminalToken(api, arguments);
      print(
        await api.topUpTerminalCard(
          token: token,
          cardNumber: cardNumber,
          amount: amount,
        ),
      );
    case 'sync-uid':
      final login = _option(arguments, '--login') ?? 'terminal1';
      final password = _option(arguments, '--password') ?? 'terminal123';
      final nfc = NativeNfc();
      nfc.open(mock: mock, connstring: mock ? null : connstring);
      try {
        final uid = nfc.pollUid();
        final cardBefore = nfc.readCardData();
        final api = BackendApi();
        final token = await api.loginTerminal(login, password);
        final serverCard = await api.syncTerminalCard(
          token: token,
          cardNumber: uid,
        );
        final cardAfter = nfc.writeCardData(
          serverCard.balance,
          flags: cardBefore.flags,
        );
        print({
          'uid': uid,
          'server_card': serverCard.toJson(),
          'card_before': _cardDataJson(cardBefore),
          'card_after': _cardDataJson(cardAfter),
        });
      } finally {
        nfc.close();
      }
    case 'top-up-uid':
      final amount = int.parse(_option(arguments, '--amount') ?? '1');
      final login = _option(arguments, '--login') ?? 'terminal1';
      final password = _option(arguments, '--password') ?? 'terminal123';
      final nfc = NativeNfc();
      nfc.open(mock: mock, connstring: mock ? null : connstring);
      try {
        final uid = nfc.pollUid();
        final cardBefore = nfc.readCardData();
        final api = BackendApi();
        final token = await api.loginTerminal(login, password);
        final result = await api.topUpTerminalCard(
          token: token,
          cardNumber: uid,
          amount: amount,
        );
        CardData? cardAfter;
        if (result.approved) {
          cardAfter = nfc.writeCardData(
            result.balanceAfter,
            flags: cardBefore.flags,
          );
        }
        print({
          'uid': uid,
          'card_before': _cardDataJson(cardBefore),
          'top_up': result.toJson(),
          if (cardAfter != null) 'card_after': _cardDataJson(cardAfter),
        });
      } finally {
        nfc.close();
      }
    case 'authorize-uid':
      final amount = int.parse(_option(arguments, '--amount') ?? '1');
      final login = _option(arguments, '--login') ?? 'terminal1';
      final password = _option(arguments, '--password') ?? 'terminal123';
      final nfc = NativeNfc();
      nfc.open(mock: mock, connstring: mock ? null : connstring);
      try {
        final uid = nfc.pollUid();
        final cardBefore = nfc.readCardData();
        final api = BackendApi();
        final token = await api.loginTerminal(login, password);
        final result = await api.authorize(
          token: token,
          cardNumber: uid,
          amount: amount,
        );
        CardData? cardAfter;
        if (result.approved) {
          cardAfter = nfc.writeCardData(
            result.balanceAfter,
            flags: cardBefore.flags,
          );
        }
        print({
          'uid': uid,
          'card_before': _cardDataJson(cardBefore),
          'authorization': result.toJson(),
          if (cardAfter != null) 'card_after': _cardDataJson(cardAfter),
        });
      } finally {
        nfc.close();
      }
    case 'authorize-card':
      final cardNumber = _positionalAfter(arguments, 'authorize-card');
      if (cardNumber == null) {
        throw ArgumentError('authorize-card requires card number');
      }
      final amount = int.parse(_option(arguments, '--amount') ?? '1');
      final api = BackendApi();
      final token = await _terminalToken(api, arguments);
      print(
        await api.authorize(
          token: token,
          cardNumber: cardNumber,
          amount: amount,
        ),
      );
    default:
      printUsage();
  }
}

Future<String> _terminalToken(BackendApi api, List<String> arguments) {
  final login = _option(arguments, '--login') ?? 'terminal1';
  final password = _option(arguments, '--password') ?? 'terminal123';
  return api.loginTerminal(login, password);
}

Map<String, Object?> _cardDataJson(CardData data) => {
  'balance': data.balance,
  'version': data.version,
  'flags': data.flags,
};

String? _option(List<String> args, String name) {
  final index = args.indexOf(name);
  if (index < 0 || index + 1 >= args.length) {
    return null;
  }
  return args[index + 1];
}

String? _positionalAfter(List<String> args, String command) {
  final index = args.indexOf(command);
  if (index < 0 || index + 1 >= args.length) {
    return null;
  }
  return args[index + 1];
}

void printUsage() {
  print('Commands:');
  print(
    '  dart run bin/terminal_dart.dart uid [--mock] [--connstring <connstring>]',
  );
  print('  dart run bin/terminal_dart.dart read-block <index> [--mock]');
  print('  dart run bin/terminal_dart.dart dump [--mock]');
  print('  dart run bin/terminal_dart.dart card-read [--mock]');
  print('  dart run bin/terminal_dart.dart card-write <balance> [--mock]');
  print('  dart run bin/terminal_dart.dart card-debit <amount> [--mock]');
  print('  dart run bin/terminal_dart.dart card-credit <amount> [--mock]');
  print('  dart run bin/terminal_dart.dart backend-health');
  print('  dart run bin/terminal_dart.dart terminal-card <card-number>');
  print('  dart run bin/terminal_dart.dart terminal-sync <card-number>');
  print(
    '  dart run bin/terminal_dart.dart terminal-top-up <card-number> --amount 1',
  );
  print('  dart run bin/terminal_dart.dart sync-uid');
  print('  dart run bin/terminal_dart.dart top-up-uid --amount 1');
  print('  dart run bin/terminal_dart.dart authorize-uid --amount 1');
  print(
    '  dart run bin/terminal_dart.dart authorize-card <card-number> --amount 1',
  );
}
