import 'dart:convert';
import 'dart:io';

class BackendApi {
  BackendApi({this.baseUrl = 'https://127.0.0.1:8888/api/v1'}) {
    _client.badCertificateCallback = (certificate, host, port) => true;
  }

  final String baseUrl;
  final HttpClient _client = HttpClient();

  Future<Map<String, Object?>> health() async {
    return _request('GET', '/health');
  }

  Future<String> loginTerminal(String login, String password) async {
    final response = await _request(
      'POST',
      '/terminal/auth/login',
      body: {'login': login, 'password': password},
    );
    return response['access_token'] as String;
  }

  Future<TerminalOperationResult> authorize({
    required String token,
    required String cardNumber,
    required int amount,
    String? terminalSerial,
  }) async {
    final response = await _request(
      'POST',
      '/terminal/transactions/authorize',
      token: token,
      body: {
        'card_number': cardNumber,
        'amount': amount,
        'terminal_serial': ?terminalSerial,
      },
    );
    return TerminalOperationResult.fromJson(response);
  }

  Future<TerminalCard> getTerminalCard({
    required String token,
    required String cardNumber,
  }) async {
    final response = await _request(
      'GET',
      '/terminal/cards/${Uri.encodeComponent(cardNumber)}',
      token: token,
    );
    return TerminalCard.fromJson(response);
  }

  Future<TerminalCard> syncTerminalCard({
    required String token,
    required String cardNumber,
  }) async {
    final response = await _request(
      'POST',
      '/terminal/cards/${Uri.encodeComponent(cardNumber)}/sync',
      token: token,
    );
    return TerminalCard.fromJson(response);
  }

  Future<TerminalOperationResult> topUpTerminalCard({
    required String token,
    required String cardNumber,
    required int amount,
    String? terminalSerial,
  }) async {
    final response = await _request(
      'POST',
      '/terminal/cards/${Uri.encodeComponent(cardNumber)}/top-up',
      token: token,
      body: {'amount': amount, 'terminal_serial': ?terminalSerial},
    );
    return TerminalOperationResult.fromJson(response);
  }

  Future<Map<String, Object?>> _request(
    String method,
    String path, {
    String? token,
    Map<String, Object?>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final request = await _client.openUrl(method, uri);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }

    final response = await request.close();
    final text = await response.transform(utf8.decoder).join();
    final decoded = text.isEmpty
        ? <String, Object?>{}
        : jsonDecode(text) as Map<String, Object?>;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = decoded['error'];
      String? code;
      String? message;
      if (error is Map<String, Object?>) {
        code = error['code'] as String?;
        message = error['message'] as String?;
      }
      throw BackendApiException(
        statusCode: response.statusCode,
        code: code ?? 'http_error',
        message: message ?? 'HTTP ${response.statusCode}',
      );
    }

    return decoded;
  }
}

class TerminalCard {
  TerminalCard({
    required this.id,
    required this.cardNumber,
    required this.balance,
    required this.isBlocked,
    required this.ownerName,
    required this.updatedAt,
    this.expiresAt,
  });

  factory TerminalCard.fromJson(Map<String, Object?> json) {
    return TerminalCard(
      id: json['id'] as int,
      cardNumber: json['card_number'] as String,
      balance: json['balance'] as int,
      isBlocked: json['is_blocked'] as bool,
      ownerName: json['owner_name'] as String,
      expiresAt: _optionalDateTime(json['expires_at']),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  final int id;
  final String cardNumber;
  final int balance;
  final bool isBlocked;
  final String ownerName;
  final DateTime? expiresAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'card_number': cardNumber,
    'balance': balance,
    'is_blocked': isBlocked,
    'owner_name': ownerName,
    'expires_at': expiresAt?.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  @override
  String toString() => toJson().toString();
}

class TerminalOperationResult {
  TerminalOperationResult({
    required this.approved,
    required this.status,
    required this.reasonCode,
    required this.balanceAfter,
  });

  factory TerminalOperationResult.fromJson(Map<String, Object?> json) {
    return TerminalOperationResult(
      approved: json['approved'] as bool,
      status: json['status'] as String,
      reasonCode: json['reason_code'] as String,
      balanceAfter: json['balance_after'] as int,
    );
  }

  final bool approved;
  final String status;
  final String reasonCode;
  final int balanceAfter;

  Map<String, Object?> toJson() => {
    'approved': approved,
    'status': status,
    'reason_code': reasonCode,
    'balance_after': balanceAfter,
  };

  @override
  String toString() => toJson().toString();
}

DateTime? _optionalDateTime(Object? value) {
  if (value == null) {
    return null;
  }
  return DateTime.parse(value as String);
}

class BackendApiException implements Exception {
  BackendApiException({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final String code;
  final String message;

  @override
  String toString() => message;
}
