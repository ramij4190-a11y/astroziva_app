import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/api_client.dart';
import '../../core/glass_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _storage = const FlutterSecureStorage();
  final _api = ApiClient();

  bool _otpSent = false;
  bool _loading = false;
  String? _error;

  Future<void> _sendOtp() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.length < 10) {
      setState(() => _error = 'Enter a valid 10-digit mobile number');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await _api.client.post('/send_otp.php', data: {'phone': phone});
      setState(() { _otpSent = true; _loading = false; });
    } catch (e) {
      setState(() { _loading = false; _error = 'Failed to send OTP. Try again.'; });
    }
  }

  Future<void> _verifyOtp() async {
    final phone = _phoneCtrl.text.trim();
    final otp = _otpCtrl.text.trim();
    if (otp.length < 4) {
      setState(() => _error = 'Enter the 4-6 digit OTP');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final res = await _api.client.post('/verify_otp.php', data: {'phone': phone, 'otp': otp});
      final token = res.data['token']?.toString() ?? '';
      if (token.isNotEmpty) {
        await _storage.write(key: 'jwt_token', value: token);
        if (mounted) Navigator.of(context).pop(true);
      } else {
        setState(() { _loading = false; _error = 'Invalid OTP'; });
      }
    } catch (e) {
      setState(() { _loading = false; _error = 'OTP verification failed'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.white.withValues(alpha: 0.90),
          title: const Text('Login to AstroZiva', style: TextStyle(fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: GlassCard(
            borderRadius: 22,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Image.asset('assets/images/logobanner.png', height: 32, fit: BoxFit.contain)),
                const SizedBox(height: 16),
                const Text('Enter Mobile Number', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                const SizedBox(height: 14),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: azInputDecoration('Mobile Number', prefixText: '+91 ', hint: '10-digit mobile number', icon: Icons.phone_android_rounded),
                ),
                if (_otpSent) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: _otpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: azInputDecoration('OTP Code', hint: 'Enter OTP', icon: Icons.lock_outline_rounded),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                ],
                const SizedBox(height: 20),
                SaffronGlowButton(
                  label: _loading ? 'Please wait...' : (_otpSent ? 'Verify OTP & Login' : 'Send OTP'),
                  onTap: _loading ? () {} : (_otpSent ? _verifyOtp : _sendOtp),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
