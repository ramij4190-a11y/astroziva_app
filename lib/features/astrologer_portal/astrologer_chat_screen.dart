import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/astrologer_service.dart';
import '../../core/glass_ui.dart';
import 'astrologer_client_history_screen.dart';
import 'astrologer_kundli_screen.dart';

class AstrologerChatScreen extends StatefulWidget {
  final int sessionId;
  final String userName;

  const AstrologerChatScreen({
    super.key,
    required this.sessionId,
    required this.userName,
  });

  @override
  State<AstrologerChatScreen> createState() => _AstrologerChatScreenState();
}

class _AstrologerChatScreenState extends State<AstrologerChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _timer;
  List<Map<String, dynamic>> _messages = [];
  String _status = 'active';
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    try {
      final data = await AstrologerService.fetchChatMessages(widget.sessionId);
      if (!mounted) return;
      final sess = data['session'] as Map<String, dynamic>?;
      final msgs = (data['messages'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
      final prevLen = _messages.length;
      setState(() {
        _loading = false;
        _status = (sess?['status'] ?? 'active').toString().toLowerCase();
        _messages = msgs;
      });
      if (msgs.length > prevLen && _scrollCtrl.hasClients) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollCtrl.hasClients) {
            _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
          }
        });
      }
    } catch (e) {
      if (!silent && mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await AstrologerService.sendChatMessage(widget.sessionId, text);
      _msgCtrl.clear();
      await _load(silent: true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ApiClient.formatError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _changeStatus(String next) async {
    try {
      await AstrologerService.updateChatStatus(widget.sessionId, next);
      await _load(silent: true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ApiClient.formatError(e))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ended = _status == 'ended';
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: buildAzHeader(
          showBack: true,
          subtitle: '• ${widget.userName}',
          actions: [
            IconButton(
              tooltip: 'View Client Kundli',
              icon: const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFDE047)),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AstrologerKundliScreen(
                    clientName: widget.userName,
                    sessionId: widget.sessionId,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Client History',
              icon: const Icon(Icons.history_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AstrologerClientHistoryScreen(
                    clientName: widget.userName,
                    sessionId: widget.sessionId,
                  ),
                ),
              ),
            ),
            if (_status == 'pending' || _status == 'accepted')
              TextButton(
                onPressed: () => _changeStatus('active'),
                child: const Text('Accept', style: TextStyle(color: Color(0xFF4ADE80), fontWeight: FontWeight.w800)),
              )
            else if (!ended)
              TextButton(
                onPressed: () => _changeStatus('ended'),
                child: const Text('End Chat', style: TextStyle(color: Color(0xFFFCA5A5), fontWeight: FontWeight.w800)),
              ),
          ],
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: ended ? const Color(0xFFFEE2E2) : const Color(0xFFECFDF5),
              child: Text(
                ended ? 'Chat session has ended.' : 'Live Chat Active • Messages auto-refresh every 3s',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: ended ? const Color(0xFFDC2626) : AzColors.emerald,
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _messages.isEmpty
                      ? const Center(
                          child: Text('No messages yet. Say Namaste to start!', style: TextStyle(color: AzColors.textSecondary, fontWeight: FontWeight.w600)),
                        )
                      : ListView.builder(
                          controller: _scrollCtrl,
                          padding: const EdgeInsets.all(14),
                          itemCount: _messages.length,
                          itemBuilder: (_, i) {
                            final m = _messages[i];
                            final isAstro = (m['sender_type'] ?? '').toString().toLowerCase() == 'astrologer';
                            return Align(
                              alignment: isAstro ? Alignment.centerRight : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isAstro ? AzColors.saffron : Colors.white,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(16),
                                    topRight: const Radius.circular(16),
                                    bottomLeft: Radius.circular(isAstro ? 16 : 2),
                                    bottomRight: Radius.circular(isAstro ? 2 : 16),
                                  ),
                                  border: isAstro ? null : Border.all(color: AzColors.borderLight),
                                ),
                                child: Text(
                                  (m['message'] ?? '').toString(),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: isAstro ? Colors.white : AzColors.textPrimary,
                                    height: 1.38,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
            if (!ended)
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AzColors.borderLight)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: 'Write your reply to ${widget.userName}...',
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: const BorderSide(color: AzColors.borderLight),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: const BorderSide(color: AzColors.borderLight),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: AzColors.saffron,
                        child: IconButton(
                          icon: _sending
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.send_rounded, color: Colors.white, size: 19),
                          onPressed: _sending ? null : _send,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
