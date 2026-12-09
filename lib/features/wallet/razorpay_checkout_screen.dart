import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../core/glass_ui.dart';

class RazorpayCheckoutScreen extends StatefulWidget {
  final String keyId;
  final String orderId;
  final int amountPaise;
  final String title;
  final String description;
  final String userName;
  final String userPhone;
  final String userEmail;

  const RazorpayCheckoutScreen({
    super.key,
    required this.keyId,
    required this.orderId,
    required this.amountPaise,
    required this.title,
    required this.description,
    required this.userName,
    required this.userPhone,
    this.userEmail = '',
  });

  @override
  State<RazorpayCheckoutScreen> createState() => _RazorpayCheckoutScreenState();
}

class _RazorpayCheckoutScreenState extends State<RazorpayCheckoutScreen> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..addJavaScriptChannel(
        'RazorpayBridge',
        onMessageReceived: (msg) {
          try {
            final decoded = jsonDecode(msg.message);
            if (decoded is Map<String, dynamic> && mounted) {
              if (decoded['status'] == 'success') {
                Navigator.of(context).pop(decoded);
              } else {
                Navigator.of(context).pop(null);
              }
            }
          } catch (_) {
            if (mounted) Navigator.of(context).pop(null);
          }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onNavigationRequest: (req) async {
            final uri = Uri.tryParse(req.url);
            if (uri != null && !['http', 'https', 'about', 'data', 'javascript'].contains(uri.scheme.toLowerCase())) {
              // Launch native UPI / payment app cleanly (GPay, PhonePe, Paytm, BHIM)
              await launchUrl(uri, mode: LaunchMode.externalApplication);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadHtmlString(_buildHtml(), baseUrl: 'https://www.astroziva.com');
  }

  String _buildHtml() {
    final options = jsonEncode({
      'key': widget.keyId,
      'amount': widget.amountPaise,
      'currency': 'INR',
      'name': widget.title,
      'description': widget.description,
      'order_id': widget.orderId,
      'prefill': {
        'name': widget.userName,
        'contact': widget.userPhone,
        'email': widget.userEmail,
      },
      'theme': {'color': '#EA580C'},
    });

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <script src="https://checkout.razorpay.com/v1/checkout.js"></script>
  <style>
    body { font-family: -apple-system, sans-serif; display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0; background: #F8FAFC; color: #0F172A; }
    .box { text-align: center; padding: 24px; }
  </style>
</head>
<body>
  <div class="box">
    <h3>Opening Secure Razorpay Checkout...</h3>
    <p>Please do not press Back while payment is processing.</p>
  </div>
  <script>
    window.onload = function () {
      var opts = $options;
      opts.handler = function (response) {
        RazorpayBridge.postMessage(JSON.stringify({
          status: 'success',
          razorpay_payment_id: response.razorpay_payment_id,
          razorpay_order_id: response.razorpay_order_id,
          razorpay_signature: response.razorpay_signature
        }));
      };
      opts.modal = {
        ondismiss: function () {
          RazorpayBridge.postMessage(JSON.stringify({ status: 'dismissed' }));
        }
      };
      var rzp = new Razorpay(opts);
      rzp.on('payment.failed', function (resp) {
        RazorpayBridge.postMessage(JSON.stringify({ status: 'failed', error: (resp.error && resp.error.description) || 'Payment failed' }));
      });
      rzp.open();
    };
  </script>
</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: buildAzHeader(showBack: true, subtitle: '• Secure Payment'),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            const Center(
              child: CircularProgressIndicator(color: AzColors.saffron),
            ),
        ],
      ),
    );
  }
}
