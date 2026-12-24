import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api_client.dart';
import '../../core/glass_ui.dart';
import '../../core/html_bridge_view.dart';
import '../auth/login_screen.dart';
import '../wallet/wallet_screen.dart';

/// Starts an instant Live Chat session with an online astrologer and opens UserLiveChatScreen directly.
Future<void> startInstantLiveChat(BuildContext context, Map<String, dynamic> astrologer) async {
  final ok = await ensureLoggedIn(context);
  if (!ok || !context.mounted) return;

  final astroId = (astrologer['id'] as num?)?.toInt() ?? 0;
  final astroName = (astrologer['name'] ?? 'Astrologer').toString();

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator(color: AzColors.saffron)),
  );

  try {
    final res = await ApiClient().client.post(
      '/mobile_app.php',
      queryParameters: {'action': 'user_chat_start'},
      data: {'astrologer_id': astroId},
    );
    if (context.mounted) Navigator.of(context).pop();
    final data = res.data as Map<String, dynamic>;
    final sessionId = (data['session_id'] as num?)?.toInt() ?? 0;
    if (sessionId <= 0 || !context.mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UserLiveChatScreen(
          sessionId: sessionId,
          astrologer: astrologer,
          initialSession: data['session'] as Map<String, dynamic>?,
        ),
      ),
    );
  } on DioException catch (e) {
    if (context.mounted) Navigator.of(context).pop();
    final data = e.response?.data;
    if (data is Map && data['code'] == 'INSUFFICIENT_BALANCE' && context.mounted) {
      final minReq = data['min_required'] ?? 75;
      final bal = data['wallet_balance'] ?? 0;
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Wallet Balance Low', style: TextStyle(fontWeight: FontWeight.w800)),
          content: Text(
            'Minimum ₹$minReq (5 mins) is needed to start Live Chat with $astroName.\n\nYour Ziva Wallet Balance: ₹$bal',
            style: const TextStyle(fontSize: 13.5, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AzColors.saffron,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WalletScreen()));
              },
              child: const Text('Recharge Wallet', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      );
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ApiClient.formatError(e))),
      );
    }
  } catch (e) {
    if (context.mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ApiClient.formatError(e))),
      );
    }
  }
}

class UserLiveChatScreen extends StatefulWidget {
  final int sessionId;
  final Map<String, dynamic> astrologer;
  final Map<String, dynamic>? initialSession;

  const UserLiveChatScreen({
    super.key,
    required this.sessionId,
    required this.astrologer,
    this.initialSession,
  });

  @override
  State<UserLiveChatScreen> createState() => _UserLiveChatScreenState();
}

class _UserLiveChatScreenState extends State<UserLiveChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _timer;
  List<Map<String, dynamic>> _messages = [];
  String _status = 'pending';
  bool _loading = true;
  bool _sending = false;
  bool _uploadingImage = false;
  final String _baseOrigin = ApiClient.baseUrl.replaceFirst('/api', '');

  @override
  void initState() {
    super.initState();
    _status = (widget.initialSession?['status'] ?? 'pending').toString().toLowerCase();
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
      final res = await ApiClient().client.get(
        '/mobile_app.php',
        queryParameters: {'action': 'user_chat_messages', 'session_id': widget.sessionId},
      );
      if (!mounted) return;
      final data = res.data as Map<String, dynamic>;
      final sess = data['session'] as Map<String, dynamic>?;
      final msgs = (data['messages'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
      final prevLen = _messages.length;
      setState(() {
        _loading = false;
        _status = (sess?['status'] ?? _status).toString().toLowerCase();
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
      if (!silent && mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sending || _status == 'ended') return;
    setState(() => _sending = true);
    try {
      await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'user_chat_send'},
        data: {'session_id': widget.sessionId, 'message': text},
      );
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

  String _resolveMediaUrl(String raw) {
    final s = raw.trim();
    if (s.startsWith('http://') || s.startsWith('https://')) return s;
    final clean = s.startsWith('/') ? s : '/$s';
    return '$_baseOrigin$clean';
  }

  void _openImageViewer(String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(child: Center(child: Image.network(url, fit: BoxFit.contain))),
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

  Future<void> _pickAndSendImage() async {
    if (_uploadingImage || _status == 'ended') return;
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
      final form = FormData.fromMap({
        'session_id': widget.sessionId,
        'media': await MultipartFile.fromFile(picked.path),
      });
      await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'user_chat_send_media'},
        data: form,
      );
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

  Widget _buildMessageBody(String raw, bool isMe) {
    final trimmed = raw.trim();
    final textColor = isMe ? Colors.white : AzColors.textPrimary;

    // 1. Image / File Attachment: [media:{...}]
    if (trimmed.startsWith('[media:') && trimmed.endsWith(']')) {
      try {
        final m = jsonDecode(trimmed.substring(7, trimmed.length - 1));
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
                        color: AzColors.surfaceWarm,
                        child: const Center(child: Icon(Icons.broken_image_rounded, color: AzColors.saffron)),
                      ),
                    ),
                  ),
                ),
                if (caption.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(caption, style: TextStyle(fontSize: 13.5, color: textColor)),
                ],
                const SizedBox(height: 4),
                Text('Tap photo to zoom', style: TextStyle(fontSize: 10, color: isMe ? Colors.white70 : AzColors.textMuted)),
              ],
            );
          }
          return GestureDetector(
            onTap: () => launchTrustedUrl(context, url),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.attach_file_rounded, size: 18, color: textColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    (m['name'] ?? 'Open File').toString(),
                    style: TextStyle(fontSize: 13, color: textColor, fontWeight: FontWeight.w700, decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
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
                color: isMe ? Colors.white : AzColors.saffron,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.play_arrow_rounded, color: isMe ? AzColors.saffron : Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Voice Note', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: textColor)),
                Text('Tap to play • $dur', style: TextStyle(fontSize: 11, color: isMe ? Colors.white70 : AzColors.textSecondary)),
              ],
            ),
            const SizedBox(width: 6),
            Icon(Icons.mic_rounded, size: 16, color: isMe ? Colors.white70 : AzColors.saffron),
          ],
        ),
      );
    }

    // 3. Recommended Product Card: [product:{...}]
    if (trimmed.startsWith('[product:') && trimmed.endsWith(']')) {
      try {
        final p = jsonDecode(trimmed.substring(9, trimmed.length - 1));
        if (p is Map) {
          final title = (p['title'] ?? p['name'] ?? 'Sacred Remedy').toString();
          final price = (p['price'] ?? '').toString();
          final img = _resolveMediaUrl((p['image'] ?? '').toString());
          final link = (p['url'] ?? p['product_url'] ?? '').toString();
          return Container(
            width: 220,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AzColors.surfaceWarm,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AzColors.borderAccent),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((p['image'] ?? '').toString().isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      img,
                      height: 110,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                const SizedBox(height: 6),
                const Text('RECOMMENDED REMEDY', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: AzColors.saffronDeep)),
                const SizedBox(height: 2),
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                if (price.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text('₹$price', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AzColors.saffron)),
                ],
                if (link.startsWith('https://')) ...[
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AzColors.saffron,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => launchTrustedUrl(context, link),
                      child: const Text('View Remedy', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ],
            ),
          );
        }
      } catch (_) {}
    }

    return Text(raw, style: TextStyle(fontSize: 14, color: textColor, height: 1.35));
  }

  Future<void> _endChat() async {
    try {
      await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'user_chat_end'},
        data: {'session_id': widget.sessionId},
      );
      if (mounted) setState(() => _status = 'ended');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final astroName = (widget.astrologer['name'] ?? 'Astrologer').toString();
    final rate = (widget.astrologer['price_per_minute'] ?? 15).toString();
    final ended = _status == 'ended';

    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: buildAzHeader(
          showBack: true,
          subtitle: '• $astroName (₹$rate/min)',
          actions: [
            if (!ended)
              TextButton(
                onPressed: _endChat,
                child: const Text('End Chat', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w800)),
              ),
          ],
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: ended
                  ? Colors.red.shade50
                  : (_status == 'active' ? const Color(0xFFECFDF5) : AzColors.surfaceWarm),
              child: Text(
                ended
                    ? 'Chat session ended.'
                    : (_status == 'active'
                        ? '● Live Chat Connected • ₹$rate/min'
                        : 'Waiting for $astroName to join... You can send your question below.'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: ended ? Colors.redAccent : (_status == 'active' ? AzColors.emerald : AzColors.saffronDeep),
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AzColors.saffron))
                  : _messages.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Say Namaste to $astroName and type your birth details or question below.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 14, color: AzColors.textSecondary, fontWeight: FontWeight.w600),
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollCtrl,
                          padding: const EdgeInsets.all(14),
                          itemCount: _messages.length,
                          itemBuilder: (_, i) {
                            final m = _messages[i];
                            final isMe = (m['sender_type'] ?? '').toString().toLowerCase() == 'user';
                            return Align(
                              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                                decoration: BoxDecoration(
                                  color: isMe ? AzColors.saffron : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: isMe ? null : Border.all(color: AzColors.borderLight),
                                ),
                                child: _buildMessageBody((m['message'] ?? '').toString(), isMe),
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
                            hintText: 'Type your message...',
                            filled: true,
                            fillColor: AzColors.bgCanvas,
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
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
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
