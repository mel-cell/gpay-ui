import 'dart:convert';
import 'dart:io';
import 'dart:math';

const _adminUser = 'admin';
const _adminPass = 'admingopay';
const _cookieName = 'gpay_admin_sid';

/// Lightweight backend server for GoPay Merchant APK + Web Admin Panel.
/// Serves:
///   - Web Admin Panel at `/` (static HTML/CSS/JS from `server/public/index.html`)
///   - REST API at `/api/config` and `/api/chat/*`
/// Persists all state to `server/data/state.json`.
Future<void> main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8085;
  final rootDir = _resolveServerDir();
  final dataFile = File('${rootDir.path}${Platform.pathSeparator}data${Platform.pathSeparator}state.json');
  final indexFile = File('${rootDir.path}${Platform.pathSeparator}public${Platform.pathSeparator}index.html');

  await dataFile.parent.create(recursive: true);
  final store = _AppStore(dataFile);
  await store.load();

  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('GoPay Merchant Admin & API server running on http://127.0.0.1:$port');

  await for (final req in server) {
    _addCors(req.response);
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
          req.response.write('Admin UI not found');
        }
        await req.response.close();
        continue;
      }

      if (path == '/api/health' && req.method == 'GET') {
        await _json(req.response, {'ok': true, 'port': port});
        continue;
      }

      if (path == '/api/auth/me' && req.method == 'GET') {
        final authed = _isAuthed(req, store);
        await _json(req.response, {'ok': true, 'authenticated': authed});
        continue;
      }

      if (path == '/api/auth/login' && req.method == 'POST') {
        final body = await _readJsonBody(req);
        final u = (body['username']?.toString() ?? '').trim();
        final p = body['password']?.toString() ?? '';
        if (u != _adminUser || p != _adminPass) {
          req.response.statusCode = HttpStatus.unauthorized;
          await _json(req.response, {'ok': false, 'error': 'Username atau password salah.'});
          continue;
        }
        final sid = await store.createSession();
        req.response.headers.set('Set-Cookie', '$_cookieName=$sid; Path=/; HttpOnly; SameSite=Lax; Max-Age=604800');
        await _json(req.response, {'ok': true, 'authenticated': true});
        continue;
      }

      if (path == '/api/auth/logout' && req.method == 'POST') {
        final sid = _getCookie(req, _cookieName);
        if (sid != null) await store.deleteSession(sid);
        req.response.headers.set('Set-Cookie', '$_cookieName=; Path=/; HttpOnly; SameSite=Lax; Max-Age=0');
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
          await _json(req.response, {'ok': false, 'error': 'Login admin diperlukan.'});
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
          await _json(req.response, {'ok': false, 'error': 'Login admin diperlukan.'});
          continue;
        }
        await _json(req.response, {'ok': true, 'threads': store.listThreads()});
        continue;
      }

      if (path == '/api/chat/messages' && req.method == 'GET') {
        final cid = (req.uri.queryParameters['client_id'] ?? 'merchant_default').trim();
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
        final cid = (body['client_id']?.toString() ?? 'merchant_default').trim();
        final sender = (body['sender']?.toString() ?? 'user').trim();
        if (sender == 'cs' && !_isAuthed(req, store)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await _json(req.response, {'ok': false, 'error': 'Login admin diperlukan.'});
          continue;
        }
        final text = (body['text']?.toString() ?? '').trim();
        final senderName = (body['sender_name']?.toString() ?? '').trim();
        if (text.isEmpty) {
          req.response.statusCode = HttpStatus.badRequest;
          await _json(req.response, {'ok': false, 'error': 'Pesan tidak boleh kosong'});
          continue;
        }
        final msg = await store.addMessage(
          clientId: cid.isEmpty ? 'merchant_default' : cid,
          sender: sender == 'cs' ? 'cs' : 'user',
          text: text,
          senderName: senderName,
        );
        await _json(req.response, {'ok': true, 'message': msg});
        continue;
      }

      if (path == '/api/chat/clear' && req.method == 'POST') {
        if (!_isAuthed(req, store)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await _json(req.response, {'ok': false, 'error': 'Login admin diperlukan.'});
          continue;
        }
        final body = await _readJsonBody(req);
        final cid = (body['client_id']?.toString() ?? 'merchant_default').trim();
        await store.clearThread(cid);
        await _json(req.response, {'ok': true});
        continue;
      }

      req.response.statusCode = HttpStatus.notFound;
      await _json(req.response, {'ok': false, 'error': 'Not found'});
    } catch (e) {
      req.response.statusCode = HttpStatus.internalServerError;
      await _json(req.response, {'ok': false, 'error': e.toString()});
    }
  }
}

Directory _resolveServerDir() {
  final cwdServer = Directory('${Directory.current.path}${Platform.pathSeparator}server');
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
  return sid != null && store.sessions.contains(sid);
}

void _addCors(HttpResponse res) {
  res.headers.set('Access-Control-Allow-Origin', '*');
  res.headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.headers.set('Access-Control-Allow-Headers', 'Content-Type, Accept');
}

Future<Map<String, dynamic>> _readJsonBody(HttpRequest req) async {
  final raw = await utf8.decoder.bind(req).join();
  if (raw.trim().isEmpty) return <String, dynamic>{};
  final decoded = jsonDecode(raw);
  return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
}

Future<void> _json(HttpResponse res, Map<String, dynamic> payload) async {
  res.headers.contentType = ContentType.json;
  res.write(jsonEncode(payload));
  await res.close();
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
    'qris_alert_desc': 'Hubungi kami melalui Bantuan untuk informasi lebih lanjut.',
  };

  final Map<String, List<Map<String, dynamic>>> threads = {};
  final Map<String, String> threadNames = {};
  final Map<String, int> unreadByCs = {};
  final Set<String> sessions = {};

  Future<String> createSession() async {
    final rng = Random.secure();
    final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
    final sid = base64UrlEncode(bytes);
    sessions.add(sid);
    await save();
    return sid;
  }

  Future<void> deleteSession(String sid) async {
    if (sessions.remove(sid)) {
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
    if (data['sessions'] is List) {
      for (final s in data['sessions'] as List) {
        sessions.add(s.toString());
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
        'sessions': sessions.toList(),
      }),
    );
  }

  Future<void> updateConfig(Map<String, dynamic> patch) async {
    if (patch.containsKey('store_name')) {
      config['store_name'] = patch['store_name'].toString().trim();
    }
    if (patch.containsKey('balance')) {
      config['balance'] = int.tryParse(patch['balance'].toString()) ?? config['balance'];
    }
    if (patch.containsKey('today_tx_label')) {
      config['today_tx_label'] = patch['today_tx_label'].toString();
    }
    if (patch.containsKey('today_tx_value')) {
      config['today_tx_value'] = patch['today_tx_value'].toString();
    }
    if (patch.containsKey('security_pct')) {
      final pct = int.tryParse(patch['security_pct'].toString()) ?? 75;
      config['security_pct'] = pct.clamp(0, 100);
    }
    if (patch.containsKey('qris_alert_enabled')) {
      final v = patch['qris_alert_enabled'];
      config['qris_alert_enabled'] = v == true || v.toString() == 'true' || v.toString() == '1';
    }
    if (patch.containsKey('qris_alert_title')) {
      config['qris_alert_title'] = patch['qris_alert_title'].toString();
    }
    if (patch.containsKey('qris_alert_desc')) {
      config['qris_alert_desc'] = patch['qris_alert_desc'].toString();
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
  }) async {
    final list = threads.putIfAbsent(clientId, () => []);
    if (senderName.isNotEmpty) {
      threadNames[clientId] = senderName;
    } else if (!threadNames.containsKey(clientId)) {
      threadNames[clientId] = clientId == 'merchant_default' ? 'Toko Merchant (APK)' : clientId;
    }
    final msg = {
      'id': '${DateTime.now().microsecondsSinceEpoch}',
      'sender': sender,
      'text': text,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    };
    list.add(msg);
    if (sender == 'user') {
      unreadByCs[clientId] = (unreadByCs[clientId] ?? 0) + 1;
    } else {
      unreadByCs[clientId] = 0;
    }
    await save();
    return msg;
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
