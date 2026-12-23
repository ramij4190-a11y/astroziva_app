import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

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
    this.backgroundColor = const Color(0xFFFFFAF5),
  });

  @override
  State<HtmlBridgeView> createState() => _HtmlBridgeViewState();
}

class _HtmlBridgeViewState extends State<HtmlBridgeView> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(
        'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36',
      )
      ..setBackgroundColor(widget.backgroundColor)
      ..addJavaScriptChannel(
        widget.channelName,
        onMessageReceived: (msg) {
          try {
            final data = jsonDecode(msg.message);
            if (data is Map<String, dynamic> && mounted) {
              widget.onMessage(data);
            }
          } catch (_) {}
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onNavigationRequest: (req) async {
            if (widget.onExternalNavigation != null) {
              final handled = await widget.onExternalNavigation!(req.url);
              if (handled) return NavigationDecision.prevent;
            }
            final uri = Uri.tryParse(req.url);
            if (uri == null) return NavigationDecision.prevent;
            final scheme = uri.scheme.toLowerCase();
            if (scheme == 'https' || scheme == 'about' || scheme == 'data') {
              return NavigationDecision.navigate;
            }
            if (kDebugMode && scheme == 'http' && (uri.host == 'localhost' || uri.host == '127.0.0.1')) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      );
    if (widget.webIframeUrl != null && widget.webIframeUrl!.isNotEmpty && widget.html.isEmpty) {
      _controller.loadRequest(Uri.parse(widget.webIframeUrl!));
    } else {
      _controller.loadHtmlString(widget.html, baseUrl: widget.baseUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_loading) const Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
