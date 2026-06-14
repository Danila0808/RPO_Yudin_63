import 'package:flutter/material.dart';
import 'package:terminal_dart/backend_api.dart';
import 'package:terminal_dart/native_nfc.dart';

const _defaultConnstring = 'pn532_uart:/dev/cu.usbserial-TFGTPBFT:115200';
const _defaultTerminalLogin = 'terminal1';
const _defaultTerminalPassword = 'terminal123';
const _defaultCardPassword = '1234';

void main() {
  runApp(const TerminalApp());
}

class TerminalApp extends StatelessWidget {
  const TerminalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MIFARE Terminal',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff23d18b),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xff121417),
        useMaterial3: true,
      ),
      home: const TerminalHome(),
    );
  }
}

enum _TerminalMode { idle, waiting, processing, result }

class TerminalHome extends StatefulWidget {
  const TerminalHome({super.key});

  @override
  State<TerminalHome> createState() => _TerminalHomeState();
}

class _TerminalHomeState extends State<TerminalHome> {
  final _api = BackendApi();
  final _events = <String>[];

  _TerminalMode _mode = _TerminalMode.idle;
  String _headline = 'Терминал готов';
  String _details = 'Баланс хранится на карте и сверяется с сервером.';
  bool _busy = false;
  String _terminalLogin = _defaultTerminalLogin;
  String _terminalPassword = _defaultTerminalPassword;

  @override
  Widget build(BuildContext context) {
    final disabled = _busy || _mode == _TerminalMode.waiting;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 760;
              final actions = _ActionPanel(
                disabled: disabled,
                onDebit: _startDebit,
                onTopUp: _startTopUp,
                onRead: _startRead,
              );
              final screen = _TerminalScreen(
                mode: _mode,
                headline: _headline,
                details: _details,
                events: _events,
                login: _terminalLogin,
                password: _terminalPassword,
                onLoginChanged: (value) =>
                    setState(() => _terminalLogin = value),
                onPasswordChanged: (value) =>
                    setState(() => _terminalPassword = value),
                disabled: disabled,
              );

              if (narrow) {
                return Column(
                  children: [
                    Expanded(child: screen),
                    const SizedBox(height: 16),
                    actions,
                  ],
                );
              }

              return Row(
                children: [
                  SizedBox(width: 260, child: actions),
                  const SizedBox(width: 20),
                  Expanded(child: screen),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _startRead() async {
    await _withBusy('Ожидание...', 'Приложите карту к считывателю.', () async {
      final scan = await _scanCard();
      TerminalCard? serverCard;
      try {
        final token = await _api.loginTerminal(
          _terminalLogin,
          _terminalPassword,
        );
        serverCard = await _api.getTerminalCard(
          token: token,
          cardNumber: scan.uid,
        );
      } on Object catch (error) {
        _log('Сервер: $error');
      }

      final lines = [
        'UID: ${scan.uid}',
        'Баланс на карте: ${scan.card.balance}',
        'Формат: v${scan.card.version}',
        'Flags: ${scan.card.flags}',
        if (serverCard != null) ...[
          'Владелец: ${serverCard.ownerName}',
          'Баланс сервера: ${serverCard.balance}',
          'Блокировка: ${serverCard.isBlocked ? 'да' : 'нет'}',
          if (serverCard.expiresAt != null)
            'Действует до: ${_formatDate(serverCard.expiresAt!)}',
          'Синхронизация: ${serverCard.balance == scan.card.balance ? 'ok' : 'расхождение'}',
        ],
      ];

      _showResult('Данные карты', lines.join('\n'));
    });
  }

  Future<void> _startDebit() async {
    final amount = await _askAmount(title: 'Списать');
    if (amount == null) {
      _reset();
      return;
    }

    await _withBusy(
      'Ожидание...',
      'Приложите карту для списания $amount.',
      () async {
        final scan = await _scanCard();
        final token = await _api.loginTerminal(
          _terminalLogin,
          _terminalPassword,
        );
        final serverCard = await _api.getTerminalCard(
          token: token,
          cardNumber: scan.uid,
        );
        final synced = await _ensureSynced(scan, serverCard, token);
        if (!synced) {
          _reset();
          return;
        }

        final cardPassword = await _askCardPassword();
        if (cardPassword == null) {
          _reset();
          return;
        }
        if (!_verifyCardPassword(scan, cardPassword)) {
          _showResult('Операция отменена', 'Неверный пароль карты');
          await _showOk('Операция отменена', 'Неверный пароль карты');
          _reset();
          return;
        }

        final result = await _api.authorize(
          token: token,
          cardNumber: scan.uid,
          amount: amount,
        );
        await _applyOperationResult(
          scan,
          result,
          successTitle: 'Списание выполнено',
        );
      },
    );
  }

  Future<void> _startTopUp() async {
    final amount = await _askAmount(title: 'Начислить');
    if (amount == null) {
      _reset();
      return;
    }

    await _withBusy(
      'Ожидание...',
      'Приложите карту для начисления $amount.',
      () async {
        final scan = await _scanCard();
        final token = await _api.loginTerminal(
          _terminalLogin,
          _terminalPassword,
        );
        final serverCard = await _api.getTerminalCard(
          token: token,
          cardNumber: scan.uid,
        );
        final synced = await _ensureSynced(scan, serverCard, token);
        if (!synced) {
          _reset();
          return;
        }

        final result = await _api.topUpTerminalCard(
          token: token,
          cardNumber: scan.uid,
          amount: amount,
        );
        await _applyOperationResult(
          scan,
          result,
          successTitle: 'Начисление выполнено',
        );
      },
    );
  }

  Future<_CardScan> _scanCard() async {
    _log('Ожидание карты');
    await Future<void>.delayed(const Duration(milliseconds: 80));

    final nfc = NativeNfc();
    nfc.open(mock: false, connstring: _defaultConnstring);
    try {
      while (mounted) {
        try {
          final uid = nfc.pollUid();
          final card = nfc.readCardData();
          _log('Карта считана: $uid');
          return _CardScan(uid: uid, card: card);
        } on NativeNfcException catch (error) {
          if (!_isNoCardError(error)) {
            rethrow;
          }
          await Future<void>.delayed(const Duration(milliseconds: 350));
        }
      }

      throw StateError('Ожидание карты отменено');
    } finally {
      nfc.close();
    }
  }

  bool _verifyCardPassword(_CardScan scan, String password) {
    // Demo PIN until the card format gets a dedicated PIN/hash block.
    return password == _defaultCardPassword || password == scan.uid;
  }

  bool _isNoCardError(NativeNfcException error) {
    final message = error.message.toLowerCase();
    return message.contains('no iso14443a card') ||
        message.contains('no card') ||
        message.contains('timeout');
  }

  Future<bool> _ensureSynced(
    _CardScan scan,
    TerminalCard serverCard,
    String token,
  ) async {
    if (scan.card.balance == serverCard.balance) {
      _log('Баланс синхронизирован');
      return true;
    }

    final shouldSync = await _confirmSync(
      scan.card.balance,
      serverCard.balance,
    );
    if (!shouldSync) {
      _log('Операция отменена из-за расхождения');
      return false;
    }

    final fresh = await _api.syncTerminalCard(
      token: token,
      cardNumber: scan.uid,
    );
    final nfc = NativeNfc();
    nfc.open(mock: false, connstring: _defaultConnstring);
    try {
      final uid = nfc.pollUid();
      if (uid != scan.uid) {
        throw StateError('Приложена другая карта');
      }
      final updated = nfc.writeCardData(fresh.balance, flags: scan.card.flags);
      scan.card = updated;
      _log('Карта обновлена с сервера: ${fresh.balance}');
      return true;
    } finally {
      nfc.close();
    }
  }

  Future<void> _applyOperationResult(
    _CardScan scan,
    TerminalOperationResult result, {
    required String successTitle,
  }) async {
    if (!result.approved) {
      final message = _friendlyReason(result.reasonCode);
      _showResult('Операция отклонена', message);
      await _showOk('Операция отклонена', message);
      _reset();
      return;
    }

    final nfc = NativeNfc();
    nfc.open(mock: false, connstring: _defaultConnstring);
    try {
      final uid = nfc.pollUid();
      if (uid != scan.uid) {
        throw StateError('Приложена другая карта');
      }
      final updated = nfc.writeCardData(
        result.balanceAfter,
        flags: scan.card.flags,
      );
      _showResult(successTitle, 'Баланс: ${updated.balance}');
      await _showOk(successTitle, 'Баланс: ${updated.balance}');
      _reset();
    } finally {
      nfc.close();
    }
  }

  Future<void> _withBusy(
    String headline,
    String details,
    Future<void> Function() action,
  ) async {
    setState(() {
      _busy = true;
      _mode = _TerminalMode.waiting;
      _headline = headline;
      _details = details;
    });
    await Future<void>.delayed(const Duration(milliseconds: 80));

    try {
      await action();
    } on Object catch (error) {
      final message = _friendlyError(error);
      _showResult('Ошибка', message);
      await _showOk('Ошибка', message);
      _reset();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<int?> _askAmount({required String title}) async {
    final controller = TextEditingController();
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Сумма'),
          onSubmitted: (_) => _submitAmountDialog(context, controller),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => _submitAmountDialog(context, controller),
            child: const Text('Продолжить'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  void _submitAmountDialog(
    BuildContext context,
    TextEditingController controller,
  ) {
    final value = int.tryParse(controller.text.trim());
    if (value == null || value <= 0) {
      return;
    }
    Navigator.of(context).pop(value);
  }

  Future<String?> _askCardPassword() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Пароль карты'),
        content: TextField(
          controller: controller,
          autofocus: true,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'PIN карты'),
          onSubmitted: (_) => Navigator.of(context).pop(controller.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('ОК'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<bool> _confirmSync(int cardBalance, int serverBalance) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Данные не синхронизированы'),
        content: Text('Карта: $cardBalance\nСервер: $serverBalance'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _showOk(String title, String message) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showResult(String headline, String details) {
    if (!mounted) {
      return;
    }
    setState(() {
      _mode = _TerminalMode.result;
      _headline = headline;
      _details = details;
    });
    _log(headline);
  }

  String _friendlyError(Object error) {
    if (error is BackendApiException) {
      return switch (error.statusCode) {
        401 => 'Неверный логин или пароль терминала',
        403 => 'У терминала нет прав на эту операцию',
        404 => 'Карта не найдена в базе данных',
        _ => _friendlyReason(error.code, fallback: error.message),
      };
    }
    if (error is NativeNfcException) {
      return error.message
          .replaceAll('mt_poll_uid failed: ', '')
          .replaceAll('mt_read_card_data failed: ', '')
          .replaceAll('mt_write_card_data failed: ', '');
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  String _friendlyReason(String reason, {String? fallback}) {
    return switch (reason) {
      'invalid_credentials' => 'Неверный логин или пароль терминала',
      'card_not_found' => 'Карта не зарегистрирована в системе',
      'card_blocked' => 'Карта заблокирована',
      'insufficient_funds' => 'Недостаточно средств на карте',
      'terminal_inactive' =>
        'Терминал отключен или серийный номер не совпадает',
      'invalid_amount' => 'Некорректная сумма операции',
      'top_up' => 'Пополнение выполнено',
      'approved' => 'Операция одобрена',
      _ => fallback ?? reason,
    };
  }

  void _reset() {
    if (!mounted) {
      return;
    }
    setState(() {
      _mode = _TerminalMode.idle;
      _headline = 'Терминал готов';
      _details = 'Баланс хранится на карте и сверяется с сервером.';
      _busy = false;
    });
  }

  void _log(String value) {
    if (!mounted) {
      return;
    }
    setState(() {
      _events.insert(0, '${TimeOfDay.now().format(context)}  $value');
      if (_events.length > 8) {
        _events.removeLast();
      }
    });
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.disabled,
    required this.onDebit,
    required this.onTopUp,
    required this.onRead,
  });

  final bool disabled;
  final VoidCallback onDebit;
  final VoidCallback onTopUp;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xff1b1f24),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xff2f363f)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TerminalButton(
              icon: Icons.remove_circle_outline,
              label: 'Списать',
              color: const Color(0xfff97373),
              onPressed: disabled ? null : onDebit,
            ),
            const SizedBox(height: 12),
            _TerminalButton(
              icon: Icons.add_circle_outline,
              label: 'Начислить',
              color: const Color(0xff23d18b),
              onPressed: disabled ? null : onTopUp,
            ),
            const SizedBox(height: 12),
            _TerminalButton(
              icon: Icons.contactless_outlined,
              label: 'Считать',
              color: const Color(0xff7dd3fc),
              onPressed: disabled ? null : onRead,
            ),
          ],
        ),
      ),
    );
  }
}

class _TerminalButton extends StatelessWidget {
  const _TerminalButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 82,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.18),
          foregroundColor: color,
          disabledBackgroundColor: const Color(0xff242a31),
          disabledForegroundColor: const Color(0xff68717c),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: color.withValues(alpha: 0.36)),
          ),
          textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 28),
        label: Text(label),
      ),
    );
  }
}

class _TerminalScreen extends StatelessWidget {
  const _TerminalScreen({
    required this.mode,
    required this.headline,
    required this.details,
    required this.events,
    required this.login,
    required this.password,
    required this.onLoginChanged,
    required this.onPasswordChanged,
    required this.disabled,
  });

  final _TerminalMode mode;
  final String headline;
  final String details;
  final List<String> events;
  final String login;
  final String password;
  final ValueChanged<String> onLoginChanged;
  final ValueChanged<String> onPasswordChanged;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final accent = switch (mode) {
      _TerminalMode.idle => const Color(0xff23d18b),
      _TerminalMode.waiting => const Color(0xfffacc15),
      _TerminalMode.processing => const Color(0xff7dd3fc),
      _TerminalMode.result => const Color(0xff23d18b),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xff0c0f12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xff2f363f), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 28,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 620;
                final title = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.train_outlined, color: accent, size: 30),
                    const SizedBox(width: 12),
                    Text(
                      'MIFARE TERMINAL',
                      style: TextStyle(
                        color: accent,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                );
                final fields = [
                  Expanded(
                    child: TextFormField(
                      enabled: !disabled,
                      initialValue: login,
                      decoration: const InputDecoration(
                        isDense: true,
                        labelText: 'Логин',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: onLoginChanged,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      enabled: !disabled,
                      initialValue: password,
                      obscureText: true,
                      decoration: const InputDecoration(
                        isDense: true,
                        labelText: 'Пароль терминала',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: onPasswordChanged,
                    ),
                  ),
                ];

                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title,
                      const SizedBox(height: 12),
                      Row(children: fields),
                    ],
                  );
                }

                return Row(
                  children: [
                    title,
                    const Spacer(),
                    SizedBox(width: 350, child: Row(children: fields)),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xff07110d),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: accent.withValues(alpha: 0.38)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (mode == _TerminalMode.waiting)
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: accent,
                              ),
                            )
                          else
                            Icon(Icons.circle, color: accent, size: 14),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              headline,
                              style: TextStyle(
                                color: accent,
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(
                            details,
                            style: const TextStyle(
                              color: Color(0xffd1fae5),
                              fontSize: 18,
                              height: 1.45,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                      ),
                      const Divider(color: Color(0xff214337)),
                      SizedBox(
                        height: 96,
                        child: ListView(
                          children: [
                            for (final event in events)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                  event,
                                  style: const TextStyle(
                                    color: Color(0xff83c7a6),
                                    fontSize: 13,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardScan {
  _CardScan({required this.uid, required this.card});

  final String uid;
  CardData card;
}

String _formatDate(DateTime value) {
  final local = value.toLocal();
  return '${local.day.toString().padLeft(2, '0')}.${local.month.toString().padLeft(2, '0')}.${local.year}';
}
