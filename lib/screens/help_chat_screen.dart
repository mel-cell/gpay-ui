import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../services/merchant_api.dart';
import '../theme/app_theme.dart';

@Preview(name: 'CS Chat GoPay Merchant', size: Size(390, 844))
Widget previewHelpChatScreen() => MaterialApp(
  theme: AppTheme.light,
  home: HelpChatScreen(api: MerchantApi()),
);

class HelpChatScreen extends StatefulWidget {
  const HelpChatScreen({
    super.key,
    required this.api,
    this.storeName = 'Toko Merchant',
    this.onOpenReports,
    this.onOpenHelp,
    this.startNew = false,
  });

  final MerchantApi api;
  final String storeName;
  final VoidCallback? onOpenReports;
  final VoidCallback? onOpenHelp;
  final bool startNew;

  @override
  State<HelpChatScreen> createState() => _HelpChatScreenState();
}

class _HelpChatScreenState extends State<HelpChatScreen> {
  static const _defaultCsReport =
      'Terima kasih telah menghubungi Pusat bantuan GoPay Merchant.\n\n'
      'Berdasarkan email yang telah kami sampaikan sebelumnya permohonan banding Anda tidak dapat kami terima, karena ditemukannya aktivitas penyalahgunaan akun yang melanggar Pasal 37 Peraturan Bank Indonesia Nomor 10 Tahun 2024, Ketentuan Asosiasi Sistem Pembayaran Indonesia, serta pasal 16 Syarat dan Ketentuan Pemberian Layanan GoPay Merchant.\n\n'
      'Sehubungan dengan proses pencairan dana hasil usaha Anda, kami pastikan bahwa dana yang memenuhi syarat pengembalian telah dan akan diproses sesuai dengan prosedur, maksimal dalam 30 hari kerja sejak akun Anda tidak aktif. Silakan cek kembali dana Anda langsung di aplikasi setelah proses selesai.';

  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  MerchantConfig _config = const MerchantConfig();
  List<CsMessage> _messages = const [];
  final Set<String> _expandedMessages = <String>{};
  bool _loading = true;
  bool _sending = false;
  bool _isNewChat = false;
  int _cooldownSec = 0;
  int _resetAtMs = 0;
  String? _bannerError;
  Timer? _pollTimer;
  Timer? _cooldownTimer;
  late final TapGestureRecognizer _helpLink = TapGestureRecognizer()
    ..onTap = () {
      final open = widget.onOpenHelp;
      if (open != null) {
        open();
      } else {
        Navigator.maybePop(context);
      }
    };
  late final TapGestureRecognizer _reportsLink = TapGestureRecognizer()
    ..onTap = () {
      final open = widget.onOpenReports;
      if (open != null) {
        open();
      } else {
        Navigator.maybePop(context);
      }
    };

  bool get _canSend => _config.ticketChatEnabled;

  @override
  void initState() {
    super.initState();
    _isNewChat = widget.startNew;
    if (_isNewChat) {
      _resetAtMs = DateTime.now().millisecondsSinceEpoch;
    }
    _loadConfig();
    _loadMessages();
    _pollTimer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      _loadConfig();
      _loadMessages();
    });
  }

  Future<void> _loadConfig() async {
    final cfg = await widget.api.fetchConfig();
    if (!mounted || cfg == null) return;
    setState(() => _config = cfg);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _cooldownTimer?.cancel();
    _helpLink.dispose();
    _reportsLink.dispose();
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
    final filtered = _isNewChat
        ? list.where((m) => m.createdAt >= _resetAtMs).toList()
        : list;
    final changed = filtered.length != _messages.length;
    setState(() {
      _loading = false;
      if (filtered.isNotEmpty) {
        _messages = filtered;
      } else if (_isNewChat) {
        if (_messages.isEmpty ||
            !_messages.first.id.startsWith('new_chat_welcome_')) {
          final ts = _resetAtMs > 0
              ? _resetAtMs
              : DateTime.now().millisecondsSinceEpoch;
          _messages = [
            CsMessage(
              id: 'new_chat_welcome_$ts',
              sender: 'cs',
              text: 'Halo Kak! Silakan ceritakan kendala Anda, tim CS GoPay Merchant siap membantu.',
              createdAt: ts,
            ),
          ];
        }
      } else if (_messages.isEmpty) {
        _messages = [
          CsMessage(
            id: 'local_welcome',
            sender: 'cs',
            senderName: 'GoPay Help',
            text: _defaultCsReport,
            createdAt: DateTime(2026, 12, 2, 11, 3).millisecondsSinceEpoch,
          ),
          CsMessage(
            id: 'local_user_followup',
            sender: 'user',
            text: 'masih lama engga cairnya ya?',
            createdAt: DateTime(2026, 11, 27, 6, 17).millisecondsSinceEpoch,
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
    if (!_canSend || _sending || _cooldownSec > 0) return;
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
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final hh = hour12.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hh:$mm $suffix';
  }

  Widget _statusPill(String text) => Center(
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.muted,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final canSend = _canSend;
    final isClosedReport = !_isNewChat && !_config.ticketOpen && !canSend;
    final closedBubbleWidth = (MediaQuery.sizeOf(context).width * .774).clamp(
      0.0,
      318.0,
    );
    final isBlocked = _sending || _cooldownSec > 0;
    final messages = isClosedReport
        ? _messages
              .where((message) => message.id != 'local_user_followup')
              .toList()
        : _messages;
    return Scaffold(
      backgroundColor: AppColors.walletBackground,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.line),
        ),
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _isNewChat
                    ? AppColors.keuanganGreen
                    : AppColors.qrisArtOrange,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isNewChat
                    ? Icons.support_agent_rounded
                    : Icons.confirmation_number_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _isNewChat
                              ? 'Chat bantuan baru'
                              : _config.ticketTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: AppColors.keuanganGreen,
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    _isNewChat
                        ? 'Aktif · Terhubung ke CS'
                        : '${_config.ticketOpen ? 'Aktif' : 'Selesai'} #${_config.ticketNumber}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                    itemCount: messages.length,
                    itemBuilder: (context, idx) {
                      final m = messages[idx];
                      if (m.isSystem) {
                        return _statusPill(m.text);
                      }
                      final isCs = m.isCs;
                      final isExpanded = _expandedMessages.contains(m.id);
                      final showReadMore = isCs && m.text.length > 260;
                      final showPreview = showReadMore && !isExpanded;
                      final isSampleReport = m.id == 'local_welcome';
                      final visibleText =
                          isClosedReport && isSampleReport && showPreview
                          ? m.text.split('\n\n').take(2).join('\n\n')
                          : m.text;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_isNewChat && idx == 0) _statusPill('Hari ini'),
                          Align(
                            alignment: isCs
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            child: isCs
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (m.senderName.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 2,
                                            bottom: 3,
                                          ),
                                          child: Text(
                                            m.senderName,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.ink,
                                            ),
                                          ),
                                        ),
                                      Container(
                                        constraints: BoxConstraints(
                                          maxWidth: isClosedReport
                                              ? closedBubbleWidth
                                              : 318,
                                        ),
                                        margin: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        padding: const EdgeInsets.fromLTRB(
                                          14,
                                          10,
                                          14,
                                          9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.ink.withValues(
                                                alpha: 0.04,
                                              ),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: IntrinsicWidth(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Text(
                                                visibleText,
                                                maxLines:
                                                    showPreview &&
                                                        !(isClosedReport &&
                                                            isSampleReport)
                                                    ? 12
                                                    : null,
                                                overflow:
                                                    showPreview &&
                                                        !(isClosedReport &&
                                                            isSampleReport)
                                                    ? TextOverflow.ellipsis
                                                    : TextOverflow.visible,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  height: 1.45,
                                                  color: AppColors.ink,
                                                ),
                                              ),
                                              if (showReadMore) ...[
                                                const SizedBox(height: 6),
                                                GestureDetector(
                                                  onTap: () => setState(() {
                                                    if (isExpanded) {
                                                      _expandedMessages.remove(
                                                        m.id,
                                                      );
                                                    } else {
                                                      _expandedMessages.add(
                                                        m.id,
                                                      );
                                                    }
                                                  }),
                                                  child: Text(
                                                    isExpanded
                                                        ? 'Lebih sedikit'
                                                        : 'Selengkapnya',
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColors.ink,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                              const SizedBox(height: 4),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text(
                                                  _fmtTime(m.createdAt),
                                                  style: const TextStyle(
                                                    fontSize: 10.5,
                                                    color: AppColors.muted,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (m.senderName.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            right: 4,
                                            bottom: 3,
                                          ),
                                          child: Text(
                                            m.senderName,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.ink,
                                            ),
                                          ),
                                        ),
                                      Container(
                                        constraints: const BoxConstraints(
                                          maxWidth: 300,
                                        ),
                                        margin: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.keuanganGreen,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                m.text,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  height: 1.35,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              _fmtTime(m.createdAt),
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                color: Colors.white.withValues(
                                                  alpha: 0.85,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                          if (m.id == 'local_welcome') ...[
                            _statusPill(
                              'Laporan ditanggapi: 02 Dec 2026 - ${_fmtTime(m.createdAt)}',
                            ),
                            if (canSend || _config.ticketOpen)
                              _statusPill('27 Nov'),
                          ] else if (m.id == 'local_user_followup') ...[
                            _statusPill(
                              'Laporan dibahas lagi: 27 Nov 2026 - 06:18 AM',
                            ),
                            _statusPill(
                              'Laporan ditanggapi: 27 Nov 2026 - 09:41 AM',
                            ),
                            _statusPill('04 Dec'),
                          ],
                        ],
                      );
                    },
                  ),
          ),
          if (!canSend)
            SafeArea(
              top: false,
              child: Container(
                width: double.infinity,
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: _config.ticketChatEnabled
                            ? 'Untuk bantuan lebih lanjut, kamu bisa hubungi kami lagi di '
                            : 'Chat sedang dinonaktifkan sementara. Untuk bantuan lebih lanjut, kamu bisa hubungi kami di ',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.45,
                          color: AppColors.muted,
                        ),
                        children: [
                          TextSpan(
                            text: 'Halaman Bantuan',
                            style: const TextStyle(
                              color: AppColors.keuanganGreen,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.keuanganGreen,
                            ),
                            recognizer: _helpLink,
                          ),
                          const TextSpan(
                            text: ' atau kamu juga bisa lihat laporan kamu di ',
                          ),
                          TextSpan(
                            text: 'Laporan Saya',
                            style: const TextStyle(
                              color: AppColors.keuanganGreen,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.keuanganGreen,
                            ),
                            recognizer: _reportsLink,
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          if (canSend && _bannerError != null)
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
          if (!_isNewChat && _config.ticketChatEnabled && !_config.ticketOpen)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => HelpChatScreen(
                          api: widget.api,
                          storeName: widget.storeName,
                          onOpenReports: widget.onOpenReports,
                          onOpenHelp: widget.onOpenHelp,
                          startNew: true,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Buat tiket baru'),
                  ),
                ),
              ),
            ),
          if (canSend)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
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
