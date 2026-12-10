// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';

class HtmlBridgeView extends StatefulWidget {
  final String html;
  final String baseUrl;
  final String channelName;
  final String? webIframeUrl;
  final ValueChanged<Map<String, dynamic>> onMessage;
  final Future<bool> Function(String url)? onExternalNavigation;
  final Color backgroundColor;

  const HtmlBridgeView({
    super.key,
    required this.html,
    required this.baseUrl,
    required this.channelName,
    this.webIframeUrl,
    required this.onMessage,
    this.onExternalNavigation,
    this.backgroundColor = const Color(0xFFF8FAFC),
  });

  @override
  State<HtmlBridgeView> createState() => _HtmlBridgeViewState();
}

class _HtmlBridgeViewState extends State<HtmlBridgeView> {
  static int _viewCounter = 0;
  late final String _viewType;
  StreamSubscription<html.MessageEvent>? _msgSub;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _viewCounter++;
    _viewType = 'az-html-bridge-${widget.channelName}-$_viewCounter';

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = html.IFrameElement()
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allow = 'otp-credentials';
      iframe.onLoad.listen((_) {
        if (mounted) setState(() => _loading = false);
      });
      if (widget.webIframeUrl != null && widget.webIframeUrl!.isNotEmpty) {
        iframe.src = widget.webIframeUrl!;
      } else {
        iframe.srcdoc = widget.html;
      }
      return iframe;
    });

    _msgSub = html.window.onMessage.listen((event) {
      final raw = event.data;
      if (raw is Map && raw['bridge'] == widget.channelName) {
        final payload = raw['payload'];
        if (payload is String) {
          try {
            final decoded = jsonDecode(payload);
            if (decoded is Map<String, dynamic> && mounted) {
              widget.onMessage(decoded);
            }
          } catch (_) {}
        } else if (payload is Map && mounted) {
          widget.onMessage(Map<String, dynamic>.from(payload));
        }
      }
    });
  }

  @override
  void dispose() {
    _msgSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        HtmlElementView(viewType: _viewType),
        if (_loading) const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
