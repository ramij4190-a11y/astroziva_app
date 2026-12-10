import 'dart:convert';
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/glass_ui.dart';
import '../../core/html_bridge_view.dart';

class FirebaseOtpScreen extends StatefulWidget {
  final String phone;
  const FirebaseOtpScreen({super.key, required this.phone});

  @override
  State<FirebaseOtpScreen> createState() => _FirebaseOtpScreenState();
}

class _FirebaseOtpScreenState extends State<FirebaseOtpScreen> {

  String _buildOtpHtml() {
    final safePhone = jsonEncode('+91${widget.phone}');
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <script src="https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js"></script>
  <script src="https://www.gstatic.com/firebasejs/10.12.2/firebase-auth-compat.js"></script>
  <style>
    * { box-sizing: border-box; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; }
    body { margin: 0; padding: 20px; background: #F8FAFC; color: #0F172A; }
    .card { background: #fff; border: 1px solid #E2E8F0; border-radius: 20px; padding: 22px; box-shadow: 0 8px 24px rgba(15,23,42,0.06); }
    .badge { display: inline-block; background: #FFF7ED; color: #EA580C; font-size: 11px; font-weight: 800; padding: 4px 10px; border-radius: 999px; margin-bottom: 10px; }
    h2 { margin: 0 0 6px; font-size: 20px; }
    p { margin: 0 0 16px; color: #475569; font-size: 13px; line-height: 1.45; }
    input { width: 100%; padding: 14px; font-size: 20px; font-weight: 800; letter-spacing: 6px; text-align: center; border-radius: 14px; border: 1.5px solid #CBD5E1; outline: none; margin-bottom: 14px; }
    input:focus { border-color: #EA580C; }
    button { width: 100%; padding: 14px; border: none; border-radius: 999px; font-size: 14px; font-weight: 800; color: #fff; background: linear-gradient(90deg, #EA580C, #F97316); cursor: pointer; }
    button:disabled { opacity: 0.6; }
    .sec { background: transparent; color: #475569; margin-top: 8px; font-size: 13px; }
    .err { color: #DC2626; font-size: 12.5px; font-weight: 600; margin-bottom: 10px; display: none; }
    .ok { color: #16A34A; font-size: 12.5px; font-weight: 700; margin-bottom: 10px; }
    #recaptcha-box { margin: 10px 0; display: flex; justify-content: center; }
  </style>
</head>
<body>
  <div class="card">
    <div class="badge">SMS OTP VERIFICATION</div>
    <h2>Verify +91 ${widget.phone}</h2>
    <p id="statusText" class="ok">Sending 6-digit OTP via SMS...</p>
    <div id="errBox" class="err"></div>
    <div id="recaptcha-box"></div>
    <div id="otpArea" style="display:none;">
      <input id="otpInput" type="tel" maxlength="6" placeholder="••••••" autocomplete="one-time-code" />
      <button id="verifyBtn" onclick="verifyOtp()">Verify OTP &amp; Login</button>
      <button class="sec" onclick="sendOtp(false)">Resend OTP</button>
    </div>
    <button id="retryBtn" class="sec" style="display:none;" onclick="sendOtp(true)">Tap to Retry Sending OTP</button>
  </div>

  <script>
    const firebaseConfig = {
      apiKey: "AIzaSyCs6E9v_rm_WlMNtJlMjyytY9wC_uS3W_Q",
      authDomain: "clininext.firebaseapp.com",
      databaseURL: "https://clininext-default-rtdb.firebaseio.com",
      projectId: "clininext",
      messagingSenderId: "264866650700",
      appId: "1:264866650700:web:0636204acc81661c7c72e9"
    };
    if (!firebase.apps.length) firebase.initializeApp(firebaseConfig);
    const auth = firebase.auth();
    auth.languageCode = 'en';

    let confirmRes = null;
    let verifier = null;
    const phone = $safePhone;

    function showErr(msg) {
      const el = document.getElementById('errBox');
      el.innerText = msg;
      el.style.display = 'block';
    }

    function sendOtp(useVisible) {
      document.getElementById('errBox').style.display = 'none';
      document.getElementById('retryBtn').style.display = 'none';
      document.getElementById('statusText').innerText = useVisible
        ? 'Please complete verification below to receive OTP...'
        : 'Sending 6-digit OTP to ' + phone + '...';
      try {
        if (verifier) { try { verifier.clear(); } catch(_) {} verifier = null; }
        document.getElementById('recaptcha-box').innerHTML = '';
        verifier = new firebase.auth.RecaptchaVerifier('recaptcha-box', { size: useVisible ? 'normal' : 'invisible' });
        auth.signInWithPhoneNumber(phone, verifier).then(function(res) {
          confirmRes = res;
          document.getElementById('statusText').innerText = 'OTP sent! Enter the 6-digit code below.';
          document.getElementById('otpArea').style.display = 'block';
          document.getElementById('otpInput').focus();
        }).catch(function(e) {
          if (!useVisible && (e.code === 'auth/invalid-app-credential' || e.code === 'auth/captcha-check-failed')) {
            sendOtp(true);
            return;
          }
          showErr(e.message || 'Failed to send OTP. Please retry.');
          document.getElementById('retryBtn').style.display = 'block';
          if (verifier) { try { verifier.clear(); } catch(_) {} verifier = null; }
        });
      } catch (e) {
        showErr(e.message || 'Could not start OTP verification.');
        document.getElementById('retryBtn').style.display = 'block';
      }
    }

    function verifyOtp() {
      const code = (document.getElementById('otpInput').value || '').trim();
      if (code.length < 6) {
        showErr('Please enter the 6-digit OTP code.');
        return;
      }
      const btn = document.getElementById('verifyBtn');
      btn.disabled = true;
      btn.innerText = 'Verifying...';
      confirmRes.confirm(code).then(function(cred) {
        return cred.user.getIdToken();
      }).then(function(idToken) {
        OtpBridge.postMessage(JSON.stringify({ status: 'success', firebase_id_token: idToken, phone: phone }));
      }).catch(function(e) {
        btn.disabled = false;
        btn.innerText = 'Verify OTP & Login';
        showErr('Invalid or expired OTP. Please try again.');
      });
    }

    window.onload = function() { sendOtp(false); };
  </script>
</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(showBack: true, subtitle: '• OTP Verification'),
      body: HtmlBridgeView(
        html: _buildOtpHtml(),
        baseUrl: 'https://www.astroziva.com',
        channelName: 'OtpBridge',
        webIframeUrl: '${ApiClient.baseUrl}/mobile_app.php?action=otp_page&phone=${Uri.encodeComponent(widget.phone)}',
        onMessage: (data) {
          if (mounted) Navigator.of(context).pop(data);
        },
      ),
    );
  }
}
