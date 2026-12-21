import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/merchant_api.dart';
import '../theme/app_theme.dart';

class HelpChatScreen extends StatefulWidget {
  const HelpChatScreen({
    super.key,
    required this.api,
    this.storeName = 'Toko Merchant',
  });

  final MerchantApi api;
  final String storeName;

  @override
  State<HelpChatScreen> createState() => _HelpChatScreenState();
}

class _HelpChatScreenState extends State<HelpChatScreen> {
  static const List<String> _quickTopics = [
    'QRIS toko dinonaktifkan',
    'Kendala cairkan saldo',
    'Cek status transaksi',
  ];

  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  List<CsMessage> _messages = const [];
  bool _loading = true;
  bool _sending = false;
  int _cooldownSec = 0;
  String? _bannerError;
  Timer? _pollTimer;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _pollTimer = Timer.periodic(
      const Duration(milliseconds: 2500),
      (_) => _loadMessages(),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _cooldownTimer?.cancel();
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    if (seconds <= 0) return;
    _cooldownTimer?.cancel();
    setState(() => _cooldownSec = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_cooldownSec <= 1) {
        t.cancel();
        setState(() {
          _cooldownSec = 0;
          _bannerError = null;
        });
      } else {
        setState(() => _cooldownSec -= 1);
      }
    });
  }

  Future<void> _loadMessages() async {
    final list = await widget.api.fetchMessages();
    if (!mounted) return;
    final changed = list.length != _messages.length;
    setState(() {
      _loading = false;
      if (list.isNotEmpty) {
        _messages = list;
      } else if (_messages.isEmpty) {
        _messages = [
          CsMessage(
            id: 'local_welcome',
            sender: 'cs',
            text:
                'Halo Kak! Selamat datang di Pusat Bantuan GoPay Merchant. Ada yang bisa kami bantu?',
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        ];
      }
    });
    if (changed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _send([String? preset]) async {
    final raw = preset ?? _ctrl.text;
    final text = raw.trim();
    if (_sending || _cooldownSec > 0) return;
    if (text.isEmpty) {
      setState(() => _bannerError = 'Tulis pesan terlebih dahulu.');
      return;
    }
    if (text.length > 1000) {
      setState(() => _bannerError = 'Pesan maksimal 1000 karakter.');
      return;
    }

    if (preset == null) _ctrl.clear();
    setState(() {
      _sending = true;
      _bannerError = null;
    });

    final result = await widget.api.sendMessage(
      text: text,
      senderName: '${widget.storeName} (APK)',
    );
    if (!mounted) return;

    if (result.isOk) {
      setState(() {
        _sending = false;
        _messages = [..._messages, result.message!];
      });
      await _loadMessages();
      return;
    }

    setState(() {
      _sending = false;
      _bannerError = result.error ?? 'Gagal mengirim pesan.';
      if (preset == null && result.statusCode != 400) {
        _ctrl.text = text;
        _ctrl.selection = TextSelection.collapsed(offset: text.length);
      }
    });
    if (result.retryAfterSec > 0) {
      _startCooldown(result.retryAfterSec);
    }
  }

  String _fmtTime(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final isBlocked = _sending || _cooldownSec > 0;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.headerDark,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bantuan GoPay Merchant',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4ADE80),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        'CS Aktif · Balas cepat',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFFD8EFF5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _quickTopics
                    .map(
                      (topic) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: isBlocked ? null : () => _send(topic),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.softBlue.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.primaryBlue.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            ),
                            child: Text(
                              topic,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.headerDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    itemCount: _messages.length + 1,
                    itemBuilder: (context, idx) {
                      if (idx == 0) {
                        return Center(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7EDF2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Hari ini',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        );
                      }
                      final m = _messages[idx - 1];
                      final isCs = m.isCs;
                      return Align(
                        alignment: isCs
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 300),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isCs
                                ? AppColors.surface
                                : AppColors.headerDark,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isCs ? 4 : 16),
                              bottomRight: Radius.circular(isCs ? 16 : 4),
                            ),
                            border: isCs
                                ? Border.all(color: AppColors.line)
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: isCs
                                ? CrossAxisAlignment.start
                                : CrossAxisAlignment.end,
                            children: [
                              if (isCs)
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 3),
                                  child: Text(
                                    'CS GoPay Merchant',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ),
                              Text(
                                m.text,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.4,
                                  color: isCs ? AppColors.ink : Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _fmtTime(m.createdAt),
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: isCs
                                          ? AppColors.muted
                                          : const Color(0xFFD8EFF5),
                                    ),
                                  ),
                                  if (!isCs) ...[
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.done_all_rounded,
                                      size: 13,
                                      color: Color(0xFF93E2FA),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_bannerError != null)
            Container(
              width: double.infinity,
              color: const Color(0xFFFEF2F2),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 16,
                    color: Color(0xFFDC2626),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _cooldownSec > 0
                          ? '${_bannerError!} (${_cooldownSec}d)'
                          : _bannerError!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB91C1C),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      maxLength: 1000,
                      maxLines: 3,
                      minLines: 1,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: _cooldownSec > 0
                            ? 'Tunggu $_cooldownSec detik...'
                            : 'Tulis pesan ke CS...',
                        hintStyle: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                        filled: true,
                        fillColor: AppColors.canvas,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.line),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.line),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: isBlocked ? null : _send,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isBlocked
                            ? AppColors.muted.withValues(alpha: 0.45)
                            : AppColors.actionGreen,
                        shape: BoxShape.circle,
                      ),
                      child: _sending
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
