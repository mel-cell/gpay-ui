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
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  List<CsMessage> _messages = const [];
  bool _loading = true;
  bool _sending = false;
  Timer? _pollTimer;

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
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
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
                'Halo Kak! Selamat datang di Pusat Bantuan GoPay Merchant. Silakan tulis kendala Anda.',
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

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _sending) return;
    _ctrl.clear();
    setState(() => _sending = true);

    final sent = await widget.api.sendMessage(
      text: text,
      senderName: '${widget.storeName} (APK)',
    );
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (sent != null) {
        _messages = [..._messages, sent];
      } else {
        _messages = [
          ..._messages,
          CsMessage(
            id: 'offline_${DateTime.now().millisecondsSinceEpoch}',
            sender: 'user',
            text: text,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        ];
      }
    });
    await _loadMessages();
  }

  String _fmtTime(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.canvas,
    appBar: AppBar(
      backgroundColor: AppColors.headerDark,
      foregroundColor: Colors.white,
      titleSpacing: 0,
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bantuan GoPay Merchant',
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
          ),
          Text(
            'Live Chat CS · Terhubung ke Web Admin',
            style: TextStyle(fontSize: 11.5, color: Color(0xFFD8EFF5)),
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
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, idx) {
                    final m = _messages[idx];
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
                          color: isCs ? AppColors.surface : AppColors.headerDark,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(isCs ? 4 : 16),
                            bottomRight: Radius.circular(isCs ? 16 : 4),
                          ),
                          border: isCs
                              ? Border.all(color: AppColors.line)
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                                fontSize: 13,
                                height: 1.4,
                                color: isCs ? AppColors.ink : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _fmtTime(m.createdAt),
                              style: TextStyle(
                                fontSize: 10.5,
                                color: isCs
                                    ? AppColors.muted
                                    : const Color(0xFFD8EFF5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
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
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Tulis pesan ke CS...',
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
                  onTap: _send,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.actionGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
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
