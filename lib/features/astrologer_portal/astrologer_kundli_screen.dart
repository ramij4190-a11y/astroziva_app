import 'package:flutter/material.dart';
import '../../core/astrologer_service.dart';
import '../../core/glass_ui.dart';
import '../../core/html_bridge_view.dart';

class AstrologerKundliScreen extends StatefulWidget {
  final String clientName;
  final String? orderId;
  final int? questionId;
  final int? sessionId;
  final String? customDob;
  final String? customTob;
  final String? customPob;

  const AstrologerKundliScreen({
    super.key,
    required this.clientName,
    this.orderId,
    this.questionId,
    this.sessionId,
    this.customDob,
    this.customTob,
    this.customPob,
  });

  @override
  State<AstrologerKundliScreen> createState() => _AstrologerKundliScreenState();
}

class _AstrologerKundliScreenState extends State<AstrologerKundliScreen> {
  late Future<String> _urlFuture;

  @override
  void initState() {
    super.initState();
    _urlFuture = AstrologerService.buildKundliUrl(
      orderId: widget.orderId,
      questionId: widget.questionId,
      sessionId: widget.sessionId,
      customName: widget.clientName,
      customDob: widget.customDob,
      customTob: widget.customTob,
      customPob: widget.customPob,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: buildAzHeader(showBack: true, subtitle: '• Kundli: ${widget.clientName}'),
      body: FutureBuilder<String>(
        future: _urlFuture,
        builder: (context, snap) {
          if (!snap.hasData || snap.data!.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: AzColors.saffron));
          }
          return HtmlBridgeView(
            html: '',
            baseUrl: 'https://www.astroziva.com',
            channelName: 'KundliBridge',
            webIframeUrl: snap.data!,
            backgroundColor: const Color(0xFFF8FAFC),
            onMessage: (_) {},
          );
        },
      ),
    );
  }
}
