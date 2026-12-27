import 'dart:convert';
import 'dart:io';
import 'dart:math';

const _cookieName = 'gpay_admin_sid';
const _maxFailedAttempts = 5;
const _lockoutDurationMs = 5 * 60 * 1000;
const _sessionTtlMs = 7 * 24 * 60 * 60 * 1000;

/// Lightweight, security-hardened backend server for GoPay Merchant APK + Web Console.
Future<void> main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8085;
  final adminUser = Platform.environment['ADMIN_USER'] ?? 'admin';
  final adminPass = Platform.environment['ADMIN_PASS'] ?? 'admingopay';

  final rootDir = _resolveServerDir();
  final dataFile = File(
    '${rootDir.path}${Platform.pathSeparator}data${Platform.pathSeparator}state.json',
  );
  final indexFile = File(
    '${rootDir.path}${Platform.pathSeparator}public${Platform.pathSeparator}index.html',
  );

  await dataFile.parent.create(recursive: true);
  final store = _AppStore(dataFile);
  await store.load();
  final rateLimiter = _LoginRateLimiter();
  final chatLimiter = _ChatRateLimiter();

  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln(
    'GoPay Merchant Console & API running on http://127.0.0.1:$port',
  );

  await for (final req in server) {
    _addSecurityHeaders(req, req.response);
    if (req.method == 'OPTIONS') {
      req.response.statusCode = HttpStatus.noContent;
      await req.response.close();
      continue;
    }

    try {
      final path = req.uri.path;
      if (path == '/' || path == '/admin' || path == '/index.html') {
        if (await indexFile.exists()) {
          req.response.headers.contentType = ContentType.html;
          await req.response.addStream(indexFile.openRead());
        } else {
          req.response.statusCode = HttpStatus.notFound;
          req.response.write('Console UI not found');
        }
        await req.response.close();
        continue;
      }

      if (path == '/api/health' && req.method == 'GET') {
        await _json(req.response, {'ok': true, 'port': port});
        continue;
      }

      if (path == '/api/auth/me' && req.method == 'GET') {
        await _json(req.response, {
          'ok': true,
          'authenticated': _isAuthed(req, store),
        });
        continue;
      }

      if (path == '/api/auth/login' && req.method == 'POST') {
        final ip = _clientIp(req);
        final waitSec = rateLimiter.remainingLockoutSec(ip);
        if (waitSec > 0) {
          req.response.statusCode = HttpStatus.tooManyRequests;
          await _json(req.response, {
            'ok': false,
            'error':
                'Terlalu banyak percobaan gagal. Coba lagi dalam $waitSec detik.',
          });
          continue;
        }
        final body = await _readJsonBody(req);
        final u = (body['username']?.toString() ?? '').trim();
        final p = body['password']?.toString() ?? '';
        if (!_constTimeEq(u, adminUser) || !_constTimeEq(p, adminPass)) {
          rateLimiter.recordFailure(ip);
          req.response.statusCode = HttpStatus.unauthorized;
          await _json(req.response, {
            'ok': false,
            'error': 'Username atau password salah.',
          });
          continue;
        }
        rateLimiter.reset(ip);
        final sid = await store.createSession();
        final isHttps =
            (req.headers.value('x-forwarded-proto') ?? '').toLowerCase() ==
            'https';
        final secureFlag = isHttps ? '; Secure' : '';
        req.response.headers.set(
          'Set-Cookie',
          '$_cookieName=$sid; Path=/; HttpOnly; SameSite=Lax$secureFlag; Max-Age=604800',
        );
        await _json(req.response, {'ok': true, 'authenticated': true});
        continue;
      }

      if (path == '/api/auth/logout' && req.method == 'POST') {
        final sid = _getCookie(req, _cookieName);
        if (sid != null) await store.deleteSession(sid);
        req.response.headers.set(
          'Set-Cookie',
          '$_cookieName=; Path=/; HttpOnly; SameSite=Lax; Max-Age=0',
        );
        await _json(req.response, {'ok': true});
        continue;
      }

      if (path == '/api/config' && req.method == 'GET') {
        await _json(req.response, {'ok': true, 'config': store.config});
        continue;
      }

      if (path == '/api/config' && req.method == 'POST') {
        if (!_isAuthed(req, store)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await _json(req.response, {
            'ok': false,
            'error': 'Login admin diperlukan.',
          });
          continue;
        }
        final body = await _readJsonBody(req);
        await store.updateConfig(body);
        await _json(req.response, {'ok': true, 'config': store.config});
        continue;
      }

      if (path == '/api/chat/threads' && req.method == 'GET') {
        if (!_isAuthed(req, store)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await _json(req.response, {
            'ok': false,
            'error': 'Login admin diperlukan.',
          });
          continue;
        }
        await _json(req.response, {'ok': true, 'threads': store.listThreads()});
        continue;
      }

      if (path == '/api/chat/messages' && req.method == 'GET') {
        final cid = _sanitizeId(req.uri.queryParameters['client_id']);
        final markReadBy = (req.uri.queryParameters['viewer'] ?? '').trim();
        if (markReadBy == 'cs' && _isAuthed(req, store)) {
          await store.markThreadReadByCs(cid);
        }
        await _json(req.response, {
          'ok': true,
          'client_id': cid,
          'messages': store.getMessages(cid),
        });
        continue;
      }

      if (path == '/api/chat/send' && req.method == 'POST') {
        final body = await _readJsonBody(req);
        final cid = _sanitizeId(body['client_id']?.toString());
        final rawSender = (body['sender']?.toString() ?? 'user').trim();
        final isPrivilegedSender = rawSender == 'cs' || rawSender == 'system';
        if (isPrivilegedSender && !_isAuthed(req, store)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await _json(req.response, {
            'ok': false,
            'error': 'Login admin diperlukan.',
          });
          continue;
        }
        // Enforce the admin chat switch at the API boundary as well as in the UI.
        if (!isPrivilegedSender &&
            !_isAuthed(req, store) &&
            store.config['ticket_chat_enabled'] != true) {
          req.response.statusCode = HttpStatus.forbidden;
          await _json(req.response, {
            'ok': false,
            'error': 'Chat sedang dinonaktifkan oleh admin.',
          });
          continue;
        }
        var text = (body['text']?.toString() ?? '')
            .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
            .trim();
        var senderName = (body['sender_name']?.toString() ?? '').trim();
        if (senderName.length > 60) senderName = senderName.substring(0, 60);
        if (text.isEmpty) {
          req.response.statusCode = HttpStatus.badRequest;
          await _json(req.response, {
            'ok': false,
            'error': 'Pesan tidak boleh kosong.',
          });
          continue;
        }
        if (text.length > 2000) {
          req.response.statusCode = HttpStatus.badRequest;
          await _json(req.response, {
            'ok': false,
            'error': 'Pesan maksimal 2000 karakter.',
          });
          continue;
        }
        if (!isPrivilegedSender && !_isAuthed(req, store)) {
          final ip = _clientIp(req);
          final limitErr = chatLimiter.checkAndRecord('$ip:$cid', text);
          if (limitErr != null) {
            req.response.statusCode = limitErr.statusCode;
            await _json(req.response, {
              'ok': false,
              'error': limitErr.message,
              if (limitErr.retryAfterSec > 0)
                'retry_after': limitErr.retryAfterSec,
            });
            continue;
          }
        }
        final createdAtRaw = body['created_at'];
        final createdAt = _isAuthed(req, store) && createdAtRaw != null
            ? int.tryParse(createdAtRaw.toString())
            : null;
        final msg = await store.addMessage(
          clientId: cid,
          sender: rawSender == 'cs'
              ? 'cs'
              : rawSender == 'system'
              ? 'system'
              : 'user',
          text: text,
          senderName: senderName,
          createdAt: createdAt,
        );
        await _json(req.response, {'ok': true, 'message': msg});
        continue;
      }

      if (path == '/api/chat/update' && req.method == 'POST') {
        if (!_isAuthed(req, store)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await _json(req.response, {
            'ok': false,
            'error': 'Login admin diperlukan.',
          });
          continue;
        }
        final body = await _readJsonBody(req);
        final cid = _sanitizeId(body['client_id']?.toString());
        final id = (body['id']?.toString() ?? '').trim();
        if (id.isEmpty) {
          req.response.statusCode = HttpStatus.badRequest;
          await _json(req.response, {
            'ok': false,
            'error': 'ID pesan wajib diisi.',
          });
          continue;
        }
        var text = body['text']?.toString();
        if (text != null) {
          text = text
              .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
              .trim();
          if (text.isEmpty) {
            req.response.statusCode = HttpStatus.badRequest;
            await _json(req.response, {
              'ok': false,
              'error': 'Pesan tidak boleh kosong.',
            });
            continue;
          }
          if (text.length > 2000) {
            req.response.statusCode = HttpStatus.badRequest;
            await _json(req.response, {
              'ok': false,
              'error': 'Pesan maksimal 2000 karakter.',
            });
            continue;
          }
        }
        final sender = body['sender']?.toString().trim();
        final senderName = body['sender_name']?.toString().trim();
        final createdAtRaw = body['created_at'];
        final createdAt = createdAtRaw != null
            ? int.tryParse(createdAtRaw.toString())
            : null;
        final updated = await store.updateMessage(
          clientId: cid,
          id: id,
          text: text,
          sender: sender,
          senderName: senderName,
          createdAt: createdAt,
        );
        if (updated == null) {
          req.response.statusCode = HttpStatus.notFound;
          await _json(req.response, {
            'ok': false,
            'error': 'Pesan tidak ditemukan.',
          });
          continue;
        }
        await _json(req.response, {'ok': true, 'message': updated});
        continue;
      }

      if (path == '/api/chat/delete' && req.method == 'POST') {
        if (!_isAuthed(req, store)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await _json(req.response, {
            'ok': false,
            'error': 'Login admin diperlukan.',
          });
          continue;
        }
        final body = await _readJsonBody(req);
        final cid = _sanitizeId(body['client_id']?.toString());
        final id = (body['id']?.toString() ?? '').trim();
        final ok = await store.deleteMessage(cid, id);
        if (!ok) {
          req.response.statusCode = HttpStatus.notFound;
          await _json(req.response, {
            'ok': false,
            'error': 'Pesan tidak ditemukan.',
          });
          continue;
        }
        await _json(req.response, {'ok': true});
        continue;
      }

      if (path == '/api/chat/seed_investigasi' && req.method == 'POST') {
        if (!_isAuthed(req, store)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await _json(req.response, {
            'ok': false,
            'error': 'Login admin diperlukan.',
          });
          continue;
        }
        final body = await _readJsonBody(req);
        final cid = _sanitizeId(body['client_id']?.toString());
        await store.seedInvestigasiThread(cid);
        await _json(req.response, {
          'ok': true,
          'messages': store.getMessages(cid),
        });
        continue;
      }

      if (path == '/api/chat/clear' && req.method == 'POST') {
        if (!_isAuthed(req, store)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await _json(req.response, {
            'ok': false,
            'error': 'Login admin diperlukan.',
          });
          continue;
        }
        final body = await _readJsonBody(req);
        final cid = _sanitizeId(body['client_id']?.toString());
        await store.clearThread(cid);
        await _json(req.response, {'ok': true});
        continue;
      }

      req.response.statusCode = HttpStatus.notFound;
      await _json(req.response, {'ok': false, 'error': 'Not found'});
    } catch (e) {
      req.response.statusCode = HttpStatus.internalServerError;
      await _json(req.response, {
        'ok': false,
        'error': 'Terjadi kesalahan server',
      });
    }
  }
}

String _sanitizeId(String? raw) {
  final cleaned = (raw ?? '').trim().replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '');
  if (cleaned.isEmpty) return 'merchant_default';
  return cleaned.length > 64 ? cleaned.substring(0, 64) : cleaned;
}

bool _constTimeEq(String a, String b) {
  final ab = utf8.encode(a);
  final bb = utf8.encode(b);
  if (ab.length != bb.length) return false;
  var diff = 0;
  for (var i = 0; i < ab.length; i++) {
    diff |= ab[i] ^ bb[i];
  }
  return diff == 0;
}

String _clientIp(HttpRequest req) {
  final cf = req.headers.value('cf-connecting-ip');
  if (cf != null && cf.trim().isNotEmpty) return cf.trim();
  final xff = req.headers.value('x-forwarded-for');
  if (xff != null && xff.trim().isNotEmpty) return xff.split(',').first.trim();
  return req.connectionInfo?.remoteAddress.address ?? 'unknown';
}

Directory _resolveServerDir() {
  final cwdServer = Directory(
    '${Directory.current.path}${Platform.pathSeparator}server',
  );
  if (cwdServer.existsSync()) return cwdServer;
  return Directory.current;
}

String? _getCookie(HttpRequest req, String name) {
  for (final c in req.cookies) {
    if (c.name == name) return c.value;
  }
  return null;
}

bool _isAuthed(HttpRequest req, _AppStore store) {
  final sid = _getCookie(req, _cookieName);
  return sid != null && store.isSessionValid(sid);
}

void _addSecurityHeaders(HttpRequest req, HttpResponse res) {
  res.headers.set('X-Content-Type-Options', 'nosniff');
  res.headers.set('X-Frame-Options', 'DENY');
  res.headers.set('Referrer-Policy', 'same-origin');
  if (req.uri.path.startsWith('/api/')) {
    res.headers.set('Cache-Control', 'no-store');
  }
  // Allow CORS only for public APK read/send endpoints, not admin routes
  final p = req.uri.path;
  if (p == '/api/health' ||
      p == '/api/config' && req.method == 'GET' ||
      p == '/api/chat/messages' ||
      p == '/api/chat/send') {
    res.headers.set('Access-Control-Allow-Origin', '*');
    res.headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.headers.set('Access-Control-Allow-Headers', 'Content-Type, Accept');
  }
}

Future<Map<String, dynamic>> _readJsonBody(HttpRequest req) async {
  final chunks = <int>[];
  await for (final part in req) {
    chunks.addAll(part);
    if (chunks.length > 65536) {
      throw const FormatException('Payload too large');
    }
  }
  final raw = utf8.decode(chunks);
  if (raw.trim().isEmpty) return <String, dynamic>{};
  final decoded = jsonDecode(raw);
  return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
}

Future<void> _json(HttpResponse res, Map<String, dynamic> payload) async {
  res.headers.contentType = ContentType.json;
  res.write(jsonEncode(payload));
  await res.close();
}

class _LoginRateLimiter {
  final Map<String, List<int>> _failures = {};

  int remainingLockoutSec(String ip) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final list = (_failures[ip] ?? const [])
        .where((t) => now - t < _lockoutDurationMs)
        .toList();
    if (list.isEmpty) {
      _failures.remove(ip);
      return 0;
    }
    _failures[ip] = list;
    if (list.length < _maxFailedAttempts) return 0;
    final remMs = _lockoutDurationMs - (now - list.first);
    return remMs > 0 ? (remMs / 1000).ceil() : 0;
  }

  void recordFailure(String ip) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final list = (_failures[ip] ?? const [])
        .where((t) => now - t < _lockoutDurationMs)
        .toList();
    list.add(now);
    _failures[ip] = list;
  }

  void reset(String ip) => _failures.remove(ip);
}

class _ChatLimitResult {
  const _ChatLimitResult(
    this.statusCode,
    this.message, [
    this.retryAfterSec = 0,
  ]);
  final int statusCode;
  final String message;
  final int retryAfterSec;
}

class _ChatRateLimiter {
  static const int _windowMs = 60 * 1000;
  static const int _maxPerWindow = 8;
  static const int _minIntervalMs = 1200;
  static const int _dupWindowMs = 15 * 1000;

  final Map<String, List<int>> _timestamps = {};
  final Map<String, ({String text, int ts})> _lastMessage = {};

  _ChatLimitResult? checkAndRecord(String key, String text) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final list = (_timestamps[key] ?? const [])
        .where((t) => now - t < _windowMs)
        .toList();

    if (list.isNotEmpty && now - list.last < _minIntervalMs) {
      return const _ChatLimitResult(
        429,
        'Tunggu sebentar sebelum mengirim pesan lagi.',
        2,
      );
    }

    final normalized = text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final prev = _lastMessage[key];
    if (prev != null &&
        prev.text == normalized &&
        now - prev.ts < _dupWindowMs) {
      return const _ChatLimitResult(400, 'Pesan yang sama baru saja dikirim.');
    }

    if (list.length >= _maxPerWindow) {
      final waitSec = ((_windowMs - (now - list.first)) / 1000).ceil().clamp(
        1,
        60,
      );
      _timestamps[key] = list;
      return _ChatLimitResult(
        429,
        'Terlalu banyak pesan. Coba lagi dalam $waitSec detik.',
        waitSec,
      );
    }

    list.add(now);
    _timestamps[key] = list;
    _lastMessage[key] = (text: normalized, ts: now);
    return null;
  }
}

class _AppStore {
  _AppStore(this.file);
  final File file;

  Map<String, dynamic> config = {
    'store_name': 'Toko Merchant',
    'balance': 0,
    'today_tx_label': 'Belum ada transaksi hari ini',
    'today_tx_value': '- -',
    'security_pct': 75,
    'qris_alert_enabled': true,
    'qris_alert_title': 'QRIS toko ini dinonaktifkan',
    'qris_alert_desc':
        'Hubungi kami melalui Bantuan untuk informasi lebih lanjut.',
    'ticket_title': 'Proses investigasi akun',
    'ticket_number': '421021822',
    'ticket_date': '18 Dec 2026, 17:46',
    'ticket_status': 'Selesai, butuh masuk...',
    'ticket_open': false,
    'ticket_chat_enabled': false,
    'app_locked': false,
    'app_lock_message': 'Akses aplikasi dinonaktifkan sementara. Hubungi developer untuk aktivasi lisensi.',
  };

  final Map<String, List<Map<String, dynamic>>> threads = {};
  final Map<String, String> threadNames = {};
  final Map<String, int> unreadByCs = {};
  final Map<String, int> sessions = {}; // sid -> expiresAtMs

  bool isSessionValid(String sid) {
    final exp = sessions[sid];
    if (exp == null) return false;
    if (DateTime.now().millisecondsSinceEpoch > exp) {
      sessions.remove(sid);
      return false;
    }
    return true;
  }

  Future<String> createSession() async {
    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    final sid = base64UrlEncode(bytes);
    sessions[sid] = DateTime.now().millisecondsSinceEpoch + _sessionTtlMs;
    await save();
    return sid;
  }

  Future<void> deleteSession(String sid) async {
    if (sessions.remove(sid) != null) {
      await save();
    }
  }

  Future<void> load() async {
    if (!await file.exists()) {
      threads['merchant_default'] = [
        {
          'id': 'welcome_1',
          'sender': 'cs',
          'text': 'Halo Kak! Selamat datang di Pusat Bantuan GoPay Merchant. Ada yang bisa kami bantu?',
          'created_at': DateTime.now().millisecondsSinceEpoch,
        },
      ];
      threadNames['merchant_default'] = 'Toko Merchant (APK)';
      unreadByCs['merchant_default'] = 0;
      await save();
      return;
    }
    final raw = await file.readAsString();
    final data = jsonDecode(raw) as Map<String, dynamic>;
    if (data['config'] is Map<String, dynamic>) {
      config = {...config, ...(data['config'] as Map<String, dynamic>)};
    }
    if (data['threads'] is Map<String, dynamic>) {
      final tMap = data['threads'] as Map<String, dynamic>;
      threads.clear();
      for (final entry in tMap.entries) {
        final list = (entry.value as List<dynamic>)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        threads[entry.key] = list;
      }
    }
    if (data['thread_names'] is Map<String, dynamic>) {
      for (final e in (data['thread_names'] as Map<String, dynamic>).entries) {
        threadNames[e.key] = e.value.toString();
      }
    }
    if (data['unread_by_cs'] is Map<String, dynamic>) {
      for (final e in (data['unread_by_cs'] as Map<String, dynamic>).entries) {
        unreadByCs[e.key] = (e.value as num).toInt();
      }
    }
    if (data['sessions'] is Map<String, dynamic>) {
      final now = DateTime.now().millisecondsSinceEpoch;
      for (final e in (data['sessions'] as Map<String, dynamic>).entries) {
        final exp = (e.value as num).toInt();
        if (exp > now) sessions[e.key] = exp;
      }
    }
  }

  Future<void> save() async {
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert({
        'config': config,
        'threads': threads,
        'thread_names': threadNames,
        'unread_by_cs': unreadByCs,
        'sessions': sessions,
      }),
    );
  }

  Future<void> updateConfig(Map<String, dynamic> patch) async {
    if (patch.containsKey('store_name')) {
      final s = patch['store_name'].toString().trim();
      if (s.isNotEmpty) {
        config['store_name'] = s.length > 60 ? s.substring(0, 60) : s;
      }
    }
    if (patch.containsKey('balance')) {
      final b =
          int.tryParse(patch['balance'].toString()) ??
          (config['balance'] as int);
      config['balance'] = b.clamp(0, 1000000000);
    }
    if (patch.containsKey('today_tx_label')) {
      final s = patch['today_tx_label'].toString();
      config['today_tx_label'] = s.length > 80 ? s.substring(0, 80) : s;
    }
    if (patch.containsKey('today_tx_value')) {
      final s = patch['today_tx_value'].toString();
      config['today_tx_value'] = s.length > 40 ? s.substring(0, 40) : s;
    }
    if (patch.containsKey('security_pct')) {
      final pct = int.tryParse(patch['security_pct'].toString()) ?? 75;
      config['security_pct'] = pct.clamp(0, 100);
    }
    if (patch.containsKey('qris_alert_enabled')) {
      final v = patch['qris_alert_enabled'];
      config['qris_alert_enabled'] =
          v == true || v.toString() == 'true' || v.toString() == '1';
    }
    if (patch.containsKey('qris_alert_title')) {
      final s = patch['qris_alert_title'].toString();
      config['qris_alert_title'] = s.length > 80 ? s.substring(0, 80) : s;
    }
    if (patch.containsKey('qris_alert_desc')) {
      final s = patch['qris_alert_desc'].toString();
      config['qris_alert_desc'] = s.length > 200 ? s.substring(0, 200) : s;
    }
    for (final key in ['ticket_open', 'ticket_chat_enabled']) {
      if (patch.containsKey(key)) {
        final value = patch[key];
        config[key] =
            value == true ||
            value.toString() == 'true' ||
            value.toString() == '1';
      }
    }
    if (patch.containsKey('ticket_title')) {
      final s = patch['ticket_title'].toString().trim();
      if (s.isNotEmpty) {
        config['ticket_title'] = s.length > 80 ? s.substring(0, 80) : s;
      }
    }
    if (patch.containsKey('ticket_number')) {
      final s = patch['ticket_number'].toString().trim();
      if (s.isNotEmpty) {
        config['ticket_number'] = s.length > 32 ? s.substring(0, 32) : s;
      }
    }
    if (patch.containsKey('ticket_date')) {
      final s = patch['ticket_date'].toString().trim();
      if (s.isNotEmpty) {
        config['ticket_date'] = s.length > 40 ? s.substring(0, 40) : s;
      }
    }
    if (patch.containsKey('ticket_status')) {
      final s = patch['ticket_status'].toString().trim();
      if (s.isNotEmpty) {
        config['ticket_status'] = s.length > 40 ? s.substring(0, 40) : s;
      }
    }
    if (patch.containsKey('app_locked')) {
      final v = patch['app_locked'];
      config['app_locked'] =
          v == true || v.toString() == 'true' || v.toString() == '1';
    }
    if (patch.containsKey('app_lock_message')) {
      final s = patch['app_lock_message'].toString().trim();
      if (s.isNotEmpty) {
        config['app_lock_message'] = s.length > 240 ? s.substring(0, 240) : s;
      }
    }
    await save();
  }

  List<Map<String, dynamic>> getMessages(String clientId) =>
      List<Map<String, dynamic>>.from(threads[clientId] ?? const []);

  List<Map<String, dynamic>> listThreads() {
    final out = <Map<String, dynamic>>[];
    for (final cid in threads.keys) {
      final msgs = threads[cid] ?? const [];
      final last = msgs.isNotEmpty ? msgs.last : null;
      out.add({
        'client_id': cid,
        'name': threadNames[cid] ?? cid,
        'unread_cs': unreadByCs[cid] ?? 0,
        'message_count': msgs.length,
        'last_text': last?['text'] ?? '',
        'last_sender': last?['sender'] ?? '',
        'last_at': last?['created_at'] ?? 0,
      });
    }
    out.sort((a, b) => (b['last_at'] as int).compareTo(a['last_at'] as int));
    return out;
  }

  Future<Map<String, dynamic>> addMessage({
    required String clientId,
    required String sender,
    required String text,
    String senderName = '',
    int? createdAt,
  }) async {
    final list = threads.putIfAbsent(clientId, () => []);
    if (senderName.isNotEmpty) {
      threadNames[clientId] = senderName;
    } else if (!threadNames.containsKey(clientId)) {
      threadNames[clientId] = clientId == 'merchant_default'
          ? 'Toko Merchant (APK)'
          : clientId;
    }
    final msg = {
      'id': '${DateTime.now().microsecondsSinceEpoch}',
      'sender': sender,
      if (senderName.isNotEmpty) 'sender_name': senderName,
      'text': text,
      'created_at': createdAt ?? DateTime.now().millisecondsSinceEpoch,
    };
    list.add(msg);
    if (list.length > 300) {
      list.removeRange(0, list.length - 300);
    }
    if (sender == 'user') {
      unreadByCs[clientId] = (unreadByCs[clientId] ?? 0) + 1;
    } else {
      unreadByCs[clientId] = 0;
    }
    await save();
    return msg;
  }

  Future<Map<String, dynamic>?> updateMessage({
    required String clientId,
    required String id,
    String? text,
    String? sender,
    String? senderName,
    int? createdAt,
  }) async {
    final list = threads[clientId];
    if (list == null) return null;
    for (var i = 0; i < list.length; i++) {
      final m = list[i];
      if (m['id']?.toString() == id) {
        if (text != null) m['text'] = text;
        if (sender == 'cs' || sender == 'user' || sender == 'system') {
          m['sender'] = sender;
        }
        if (senderName != null) {
          if (senderName.isEmpty) {
            m.remove('sender_name');
          } else {
            m['sender_name'] = senderName.length > 60
                ? senderName.substring(0, 60)
                : senderName;
          }
        }
        if (createdAt != null && createdAt > 0) {
          m['created_at'] = createdAt;
        }
        await save();
        return Map<String, dynamic>.from(m);
      }
    }
    return null;
  }

  Future<bool> deleteMessage(String clientId, String id) async {
    final list = threads[clientId];
    if (list == null) return false;
    final before = list.length;
    list.removeWhere((m) => m['id']?.toString() == id);
    if (list.length == before) return false;
    await save();
    return true;
  }

  Future<void> seedInvestigasiThread(String clientId) async {
    threads[clientId] = [
      {
        'id': 'inv_welcome_${DateTime.now().millisecondsSinceEpoch}',
        'sender': 'cs',
        'text':
            'Terima kasih telah menghubungi Pusat bantuan GoPay Merchant.\n\n'
            'Berdasarkan email yang telah kami sampaikan sebelumnya permohonan banding Anda tidak dapat kami terima, karena ditemukannya aktivitas penyalahgunaan akun yang melanggar Pasal 37 Peraturan Bank Indonesia Nomor 10 Tahun 2024, Ketentuan Asosiasi Sistem Pembayaran Indonesia, serta pasal 16 Syarat dan Ketentuan Pemberian Layanan GoPay Merchant.\n\n'
            'Sehubungan dengan proses pencairan dana hasil usaha Anda, kami pastikan bahwa dana yang memenuhi syarat pengembalian telah dan akan diproses sesuai dengan prosedur, maksimal dalam 30 hari kerja sejak akun Anda tidak aktif. Silakan cek kembali dana Anda langsung di aplikasi setelah proses selesai.',
        'created_at': DateTime(2026, 11, 21, 11, 3).millisecondsSinceEpoch,
      },
      {
        'id': 'inv_pill_1_${DateTime.now().millisecondsSinceEpoch}',
        'sender': 'system',
        'text': 'Laporan ditanggapi: 21 Nov 2026 - 11:03 AM',
        'created_at': DateTime(2026, 11, 21, 11, 3).millisecondsSinceEpoch,
      },
      {
        'id': 'inv_date_1_${DateTime.now().millisecondsSinceEpoch}',
        'sender': 'system',
        'text': '27 Nov',
        'created_at': DateTime(2026, 11, 27, 0, 0).millisecondsSinceEpoch,
      },
      {
        'id': 'inv_user_1_${DateTime.now().millisecondsSinceEpoch}',
        'sender': 'user',
        'text': 'masih lama engga cairnya ya?',
        'created_at': DateTime(2026, 11, 27, 6, 17).millisecondsSinceEpoch,
      },
      {
        'id': 'inv_pill_2_${DateTime.now().millisecondsSinceEpoch}',
        'sender': 'system',
        'text': 'Laporan dibahas lagi: 27 Nov 2026 - 06:18 AM',
        'created_at': DateTime(2026, 11, 27, 6, 18).millisecondsSinceEpoch,
      },
      {
        'id': 'inv_pill_3_${DateTime.now().millisecondsSinceEpoch}',
        'sender': 'system',
        'text': 'Laporan ditanggapi: 27 Nov 2026 - 09:41 AM',
        'created_at': DateTime(2026, 11, 27, 9, 41).millisecondsSinceEpoch,
      },
      {
        'id': 'inv_date_2_${DateTime.now().millisecondsSinceEpoch}',
        'sender': 'system',
        'text': '04 Dec',
        'created_at': DateTime(2026, 12, 4, 0, 0).millisecondsSinceEpoch,
      },
    ];
    unreadByCs[clientId] = 0;
    await save();
  }

  Future<void> markThreadReadByCs(String clientId) async {
    if ((unreadByCs[clientId] ?? 0) != 0) {
      unreadByCs[clientId] = 0;
      await save();
    }
  }

  Future<void> clearThread(String clientId) async {
    threads[clientId] = [
      {
        'id': 'welcome_${DateTime.now().millisecondsSinceEpoch}',
        'sender': 'cs',
        'text': 'Halo Kak! Ada yang bisa kami bantu lagi?',
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
    ];
    unreadByCs[clientId] = 0;
    await save();
  }
}
