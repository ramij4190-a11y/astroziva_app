import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api_client.dart';
import '../../core/astrologer_service.dart';
import '../../core/glass_ui.dart';
import '../../core/html_bridge_view.dart';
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
  String _baseOrigin = ApiClient.baseUrl.replaceFirst('/api', '');
  bool _loading = true;
  bool _sending = false;
  bool _uploadingImage = false;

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

  String _resolveMediaUrl(String raw) {
    final s = raw.trim();
    if (s.startsWith('http://') || s.startsWith('https://')) return s;
    final clean = s.startsWith('/') ? s : '/$s';
    return '$_baseOrigin$clean';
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
        if ((data['base_origin'] ?? '').toString().isNotEmpty) {
          _baseOrigin = data['base_origin'].toString();
        }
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
    } catch (_) {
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

  Future<void> _pickAndSendImage() async {
    if (_uploadingImage) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AzColors.saffron),
              title: const Text('Choose from Gallery', style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: AzColors.saffron),
              title: const Text('Take a Photo', style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final picked = await ImagePicker().pickImage(source: source, imageQuality: 80, maxWidth: 1600);
    if (picked == null || !mounted) return;
    setState(() => _uploadingImage = true);
    try {
      await AstrologerService.sendChatMedia(widget.sessionId, picked.path);
      await _load(silent: true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ApiClient.formatError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingImage = false);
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

  void _openImageViewer(String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Center(child: Image.network(url, fit: BoxFit.contain)),
            ),
            Positioned(
              right: 6,
              top: 6,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _playVoiceNote(String url, String durationLabel) {
    final safeUrl = jsonEncode(url);
    final html = '''
<!DOCTYPE html>
<html><body style="margin:0;padding:16px;font-family:sans-serif;background:#fff7ed;display:flex;flex-direction:column;align-items:center;justify-content:center;">
  <div style="font-weight:700;color:#ea580c;margin-bottom:10px;">Voice Note ($durationLabel)</div>
  <audio controls autoplay style="width:100%;" src=$safeUrl></audio>
</body></html>
''';
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFF7ED),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SizedBox(
        height: 150,
        child: HtmlBridgeView(
          html: html,
          baseUrl: _baseOrigin,
          channelName: 'VoiceBridge',
          backgroundColor: const Color(0xFFFFF7ED),
          onMessage: (_) {},
        ),
      ),
    );
  }

  Widget _buildMessageBody(String raw, bool isAstro) {
    final trimmed = raw.trim();
    final textColor = isAstro ? Colors.white : AzColors.textPrimary;

    // 1. Image / Media attachment: [media:{...}]
    if (trimmed.startsWith('[media:') && trimmed.endsWith(']')) {
      final jsonStr = trimmed.substring(7, trimmed.length - 1);
      try {
        final m = jsonDecode(jsonStr);
        if (m is Map) {
          final url = _resolveMediaUrl((m['url'] ?? '').toString());
          final caption = (m['caption'] ?? '').toString().trim();
          final type = (m['type'] ?? 'image').toString();
          if (type == 'image') {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _openImageViewer(url),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      url,
                      width: 210,
                      height: 170,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 210,
                        height: 90,
                        color: const Color(0xFFFFF7ED),
                        child: const Center(child: Icon(Icons.broken_image_rounded, color: AzColors.saffron)),
                      ),
                    ),
                  ),
                ),
                if (caption.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(caption, style: TextStyle(fontSize: 13, color: textColor)),
                ],
                const SizedBox(height: 4),
                Text('Tap photo to zoom', style: TextStyle(fontSize: 10, color: isAstro ? Colors.white70 : AzColors.textMuted)),
              ],
            );
          }
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.attach_file_rounded, size: 18, color: textColor),
              const SizedBox(width: 6),
              Flexible(child: Text((m['name'] ?? 'Attachment').toString(), style: TextStyle(fontSize: 13, color: textColor, fontWeight: FontWeight.w700))),
            ],
          );
        }
      } catch (_) {}
    }

    // 2. Voice Note: [audio:/uploads/voice_notes/...webm|3]
    if (trimmed.startsWith('[audio:') && trimmed.endsWith(']')) {
      final inner = trimmed.substring(7, trimmed.length - 1);
      final parts = inner.split('|');
      final url = _resolveMediaUrl(parts.first);
      final secs = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
      final dur = '0:${secs.toString().padLeft(2, '0')}';
      return GestureDetector(
        onTap: () => _playVoiceNote(url, dur),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isAstro ? Colors.white : AzColors.saffron,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.play_arrow_rounded, color: isAstro ? AzColors.saffron : Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Voice Note', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: textColor)),
                Text('Tap to play • $dur', style: TextStyle(fontSize: 11, color: isAstro ? Colors.white70 : AzColors.textSecondary)),
              ],
            ),
            const SizedBox(width: 6),
            Icon(Icons.mic_rounded, size: 16, color: isAstro ? Colors.white70 : AzColors.saffron),
          ],
        ),
      );
    }

    // 3. Product Recommendation: [product:{...}]
    if (trimmed.startsWith('[product:') && trimmed.endsWith(']')) {
      final jsonStr = trimmed.substring(9, trimmed.length - 1);
      try {
        final p = jsonDecode(jsonStr);
        if (p is Map) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_bag_rounded, size: 18, color: textColor),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Recommended: ${p['title'] ?? p['name'] ?? 'Remedy'}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textColor),
                ),
              ),
            ],
          );
        }
      } catch (_) {}
    }

    return Text(raw, style: TextStyle(fontSize: 13.5, color: textColor, height: 1.38));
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
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                                child: _buildMessageBody((m['message'] ?? '').toString(), isAstro),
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
                      IconButton(
                        tooltip: 'Send Photo',
                        icon: _uploadingImage
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: AzColors.saffron, strokeWidth: 2))
                            : const Icon(Icons.add_photo_alternate_rounded, color: AzColors.saffron, size: 24),
                        onPressed: _uploadingImage ? null : _pickAndSendImage,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: InputDecoration(
                            hintText: 'Write your reply to ${widget.userName}...',
                            filled: true,
                            fillColor: const Color(0xFFFFFAF5),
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
