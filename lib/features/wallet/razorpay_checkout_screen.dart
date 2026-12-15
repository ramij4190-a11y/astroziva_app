import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/glass_ui.dart';
import '../../core/html_bridge_view.dart';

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
  Razorpay? _razorpay;
  bool _popped = false;
  String? _nativeError;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _razorpay = Razorpay();
      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleNativeSuccess);
      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handleNativeError);
      _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
      WidgetsBinding.instance.addPostFrameCallback((_) => _openNativeCheckout());
    }
  }

  @override
  void dispose() {
    _razorpay?.clear();
    super.dispose();
  }

  void _safePop(Map<String, dynamic> result) {
    if (_popped || !mounted) return;
    _popped = true;
    Navigator.of(context).pop(result);
  }

  void _handleNativeSuccess(PaymentSuccessResponse response) {
    _safePop({
      'status': 'success',
      'razorpay_payment_id': response.paymentId ?? '',
      'razorpay_order_id': response.orderId ?? widget.orderId,
      'razorpay_signature': response.signature ?? '',
    });
  }

  void _handleNativeError(PaymentFailureResponse response) {
    final code = response.code;
    final msg = (response.message ?? '').trim();
    if (code == Razorpay.PAYMENT_CANCELLED ||
        msg.toLowerCase().contains('cancel') ||
        msg.toLowerCase().contains('dismiss')) {
      _safePop({'status': 'dismissed'});
      return;
    }
    _safePop({
      'status': 'failed',
      'error': msg.isNotEmpty ? msg : 'Payment failed (code: $code)',
    });
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening ${response.walletName ?? 'External Wallet'}...')),
    );
  }

  void _openNativeCheckout() {
    if (!mounted || _razorpay == null) return;
    final cleanPhone = widget.userPhone.replaceAll(RegExp(r'[^0-9+]'), '');
    final formattedPhone = cleanPhone.length == 10 ? '+91$cleanPhone' : cleanPhone;

    final options = <String, dynamic>{
      'key': widget.keyId,
      'amount': widget.amountPaise,
      'currency': 'INR',
      'name': widget.title,
      'description': widget.description,
      'order_id': widget.orderId,
      'prefill': <String, dynamic>{
        'name': widget.userName,
        if (formattedPhone.isNotEmpty) 'contact': formattedPhone,
        if (widget.userEmail.isNotEmpty) 'email': widget.userEmail,
      },
      'theme': {'color': '#EA580C'},
      'retry': {'enabled': true, 'max_count': 2},
    };

    try {
      setState(() => _nativeError = null);
      _razorpay!.open(options);
    } catch (e) {
      if (mounted) {
        setState(() => _nativeError = e.toString());
      }
    }
  }

  Future<bool> _handleExternal(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri != null && !['http', 'https', 'about', 'data', 'javascript'].contains(uri.scheme.toLowerCase())) {
      Uri target = uri;
      if (uri.scheme.toLowerCase() == 'intent') {
        final m = RegExp(r'scheme=([a-zA-Z0-9+.-]+)').firstMatch(rawUrl);
        final scheme = m?.group(1) ?? 'upi';
        final cleaned = rawUrl.replaceFirst(RegExp(r'^intent://'), '$scheme://').split('#Intent;').first;
        target = Uri.tryParse(cleaned) ?? uri;
      }
      try {
        await launchUrl(target, mode: LaunchMode.externalApplication);
      } catch (_) {}
      return true;
    }
    return false;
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
    .box { text-align: center; padding: 24px; max-width: 340px; }
    button { margin-top: 12px; padding: 12px 22px; border: none; border-radius: 999px; background: #EA580C; color: #fff; font-weight: 700; font-size: 14px; }
  </style>
</head>
<body>
  <div class="box">
    <h3 id="msgTitle">Opening Secure Razorpay Checkout...</h3>
    <p id="msgSub">Please do not press Back while payment is processing.</p>
    <button id="retryBtn" style="display:none;" onclick="openCheckout()">Retry Payment</button>
  </div>
  <script>
    function openCheckout() {
      if (typeof Razorpay === 'undefined') {
        document.getElementById('msgTitle').innerText = 'Unable to load Razorpay';
        document.getElementById('msgSub').innerText = 'Please check your internet connection and tap Retry.';
        document.getElementById('retryBtn').style.display = 'inline-block';
        return;
      }
      function postRzp(payload) {
        var s = JSON.stringify(payload);
        if (window.RazorpayBridge && window.RazorpayBridge.postMessage) {
          window.RazorpayBridge.postMessage(s);
        } else if (window.parent) {
          window.parent.postMessage({ bridge: 'RazorpayBridge', payload: s }, '*');
        }
      }
      var opts = $options;
      opts.handler = function (response) {
        postRzp({
          status: 'success',
          razorpay_payment_id: response.razorpay_payment_id,
          razorpay_order_id: response.razorpay_order_id,
          razorpay_signature: response.razorpay_signature
        });
      };
      opts.modal = {
        ondismiss: function () {
          postRzp({ status: 'dismissed' });
        }
      };
      var rzp = new Razorpay(opts);
      rzp.on('payment.failed', function (resp) {
        postRzp({
          status: 'failed',
          error: (resp.error && resp.error.description) || 'Payment failed'
        });
      });
      rzp.open();
    }
    window.onload = openCheckout;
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
      body: kIsWeb
          ? HtmlBridgeView(
              html: _buildHtml(),
              baseUrl: 'https://www.astroziva.com',
              channelName: 'RazorpayBridge',
              backgroundColor: Colors.white,
              onExternalNavigation: _handleExternal,
              onMessage: (decoded) => _safePop(decoded),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_nativeError == null) ...[
                      const CircularProgressIndicator(color: Color(0xFFEA580C)),
                      const SizedBox(height: 16),
                      const Text(
                        'Opening Secure Razorpay Checkout...',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'UPI, GPay, PhonePe, Paytm, Cards & NetBanking supported.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                      ),
                    ] else ...[
                      const Icon(Icons.error_outline_rounded, size: 42, color: Color(0xFFDC2626)),
                      const SizedBox(height: 12),
                      const Text(
                        'Unable to open Razorpay',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _nativeError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: _openNativeCheckout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEA580C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text('Retry Payment', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
