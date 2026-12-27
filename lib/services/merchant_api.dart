import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/merchant_preview.dart';

class MerchantConfig {
  const MerchantConfig({
    this.storeName = 'Toko Merchant',
    int balance = 0,
    this.todayTxLabel = 'Belum ada transaksi hari ini',
    this.todayTxValue = '- -',
    this.securityPct = 75,
    this.qrisAlertEnabled = true,
    this.qrisAlertTitle = 'QRIS toko ini dinonaktifkan',
    this.qrisAlertDesc =
        'Hubungi kami melalui Bantuan untuk informasi lebih lanjut.',
    this.ticketTitle = 'Proses investigasi akun',
    this.ticketNumber = '421021822',
    this.ticketDate = '18 Dec 2026, 17:46',
    this.ticketStatus = 'Selesai, butuh masuk...',
    this.ticketOpen = false,
    this.ticketChatEnabled = false,
    this.appLocked = false,
    this.appLockMessage = 'Akses aplikasi dinonaktifkan sementara. Hubungi developer untuk aktivasi lisensi.',
  }) : _serverBalance = balance;

  final String storeName;
  final int _serverBalance;
  int get balance => previewQrisBalance ?? _serverBalance;
  final String todayTxLabel;
  final String todayTxValue;
  final int securityPct;
  final bool qrisAlertEnabled;
  final String qrisAlertTitle;
  final String qrisAlertDesc;
  final String ticketTitle;
  final String ticketNumber;
  final String ticketDate;
  final String ticketStatus;
  final bool ticketOpen;
  final bool ticketChatEnabled;
  final bool appLocked;
  final String appLockMessage;

  factory MerchantConfig.fromJson(Map<String, dynamic> json) => MerchantConfig(
    storeName: json['store_name']?.toString() ?? 'Toko Merchant',
    balance: (json['balance'] as num?)?.toInt() ?? 0,
    todayTxLabel:
        json['today_tx_label']?.toString() ?? 'Belum ada transaksi hari ini',
    todayTxValue: json['today_tx_value']?.toString() ?? '- -',
    securityPct: ((json['security_pct'] as num?)?.toInt() ?? 75).clamp(0, 100),
    qrisAlertEnabled: json['qris_alert_enabled'] != false,
    qrisAlertTitle:
        json['qris_alert_title']?.toString() ?? 'QRIS toko ini dinonaktifkan',
    qrisAlertDesc:
        json['qris_alert_desc']?.toString() ??
        'Hubungi kami melalui Bantuan untuk informasi lebih lanjut.',
    ticketTitle: json['ticket_title']?.toString() ?? 'Proses investigasi akun',
    ticketNumber: json['ticket_number']?.toString() ?? '421021822',
    ticketDate: json['ticket_date']?.toString() ?? '18 Dec 2026, 17:46',
    ticketStatus:
        json['ticket_status']?.toString() ?? 'Selesai, butuh masuk...',
    ticketOpen: json['ticket_open'] == true,
    ticketChatEnabled: json['ticket_chat_enabled'] == true,
    appLocked:
        json['app_locked'] == true ||
        json['app_locked']?.toString() == 'true' ||
        json['app_locked']?.toString() == '1',
    appLockMessage: json['app_lock_message']?.toString() ?? 'Akses aplikasi dinonaktifkan sementara. Hubungi developer untuk aktivasi lisensi.',
  );

  String get formattedBalance {
    final s = balance.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return balance < 0 ? '-${buf.toString()}' : buf.toString();
  }
}

class CsMessage {
  const CsMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.createdAt,
    this.senderName = '',
  });

  final String id;
  final String sender;
  final String text;
  final int createdAt;
  final String senderName;

  bool get isCs => sender == 'cs';
  bool get isSystem => sender == 'system';

  factory CsMessage.fromJson(Map<String, dynamic> json) => CsMessage(
    id: json['id']?.toString() ?? '',
    sender: json['sender']?.toString() ?? 'user',
    text: json['text']?.toString() ?? '',
    createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
    senderName: json['sender_name']?.toString() ?? '',
  );
}

class SendMessageResult {
  const SendMessageResult({
    this.message,
    this.error,
    this.statusCode = 0,
    this.retryAfterSec = 0,
  });

  final CsMessage? message;
  final String? error;
  final int statusCode;
  final int retryAfterSec;

  bool get isOk => message != null;
}

class MerchantApi {
  MerchantApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? _defaultBaseUrl();

  final http.Client _client;
  final String baseUrl;

  static String _defaultBaseUrl() {
    const envUrl = String.fromEnvironment('API_URL');
    if (envUrl.isNotEmpty) return envUrl;
    return 'https://gopay.ultramaxo.id';
  }

  Future<MerchantConfig?> fetchConfig() async {
    try {
      final resp = await _client
          .get(Uri.parse('$baseUrl/api/config'))
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      if (body['ok'] == true && body['config'] is Map<String, dynamic>) {
        return MerchantConfig.fromJson(body['config'] as Map<String, dynamic>);
      }
    } catch (_) {
      // Graceful offline fallback
    }
    return null;
  }

  Future<List<CsMessage>> fetchMessages({
    String clientId = 'merchant_default',
  }) async {
    try {
      final uri = Uri.parse(
        '$baseUrl/api/chat/messages?client_id=${Uri.encodeQueryComponent(clientId)}',
      );
      final resp = await _client.get(uri).timeout(const Duration(seconds: 3));
      if (resp.statusCode != 200) return const [];
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      if (body['ok'] == true && body['messages'] is List) {
        return (body['messages'] as List)
            .whereType<Map<String, dynamic>>()
            .map(CsMessage.fromJson)
            .toList();
      }
    } catch (_) {
      // Offline fallback
    }
    return const [];
  }

  Future<SendMessageResult> sendMessage({
    required String text,
    String clientId = 'merchant_default',
    String senderName = 'Toko Merchant (APK)',
  }) async {
    try {
      final resp = await _client
          .post(
            Uri.parse('$baseUrl/api/chat/send'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'client_id': clientId,
              'sender': 'user',
              'sender_name': senderName,
              'text': text,
            }),
          )
          .timeout(const Duration(seconds: 6));
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      if (resp.statusCode == 200 &&
          body['ok'] == true &&
          body['message'] is Map<String, dynamic>) {
        return SendMessageResult(
          message: CsMessage.fromJson(body['message'] as Map<String, dynamic>),
          statusCode: resp.statusCode,
        );
      }
      return SendMessageResult(
        error: body['error']?.toString() ?? 'Gagal mengirim pesan.',
        statusCode: resp.statusCode,
        retryAfterSec: (body['retry_after'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return const SendMessageResult(
        error: 'Koneksi bermasalah. Pesan gagal terkirim.',
      );
    }
  }
}
