import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_updater.dart';
import '../../core/auth_service.dart';
import '../../core/glass_ui.dart';
import 'firebase_otp_screen.dart';
import '../astrologer_portal/astrologer_login_screen.dart';

/// Ensures a logged-in user exists; opens in-app LoginScreen if needed.
Future<bool> ensureLoggedIn(BuildContext context) async {
  if (AuthService.currentUser.value != null) return true;
  final ok = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => const LoginScreen(popOnSuccess: true)),
  );
  return ok == true || AuthService.currentUser.value != null;
}

class LoginScreen extends StatefulWidget {
  final bool popOnSuccess;
  const LoginScreen({super.key, this.popOnSuccess = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _tobCtrl = TextEditingController();
  final _pobCtrl = TextEditingController();

  bool _usePinMode = false;
  bool _phoneChecked = false;
  bool _isExistingWithPin = false;
  bool _loading = false;
  String? _error;

  Future<void> _sendSmsOtpAndLogin() async {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      setState(() => _error = 'Please enter a valid 10-digit mobile number.');
      return;
    }
    setState(() { _error = null; });
    final otpRes = await Navigator.of(context).push<Map<String, dynamic>?>(
      MaterialPageRoute(builder: (_) => FirebaseOtpScreen(phone: digits)),
    );
    if (otpRes == null || otpRes['status'] != 'success' || !mounted) return;

    setState(() => _loading = true);
    try {
      final user = await AuthService.authWithFirebaseOtp(
        firebaseIdToken: (otpRes['firebase_id_token'] ?? '').toString(),
        phone: digits,
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
      );
      if (!mounted) return;
      _syncControllers(user);
      setState(() => _loading = false);
      if (widget.popOnSuccess) {
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('OTP verified! Welcome, ${user.name}.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = ApiClient.formatError(e);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _syncControllers(AuthService.currentUser.value);
  }

  void _syncControllers(AzUser? u) {
    if (u == null) return;
    _nameCtrl.text = u.name;
    _emailCtrl.text = u.email;
    _dobCtrl.text = u.dob;
    _tobCtrl.text = u.tob;
    _pobCtrl.text = u.pob;
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _pinCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _dobCtrl.dispose();
    _tobCtrl.dispose();
    _pobCtrl.dispose();
    super.dispose();
  }

  Future<void> _continueWithPhone() async {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      setState(() => _error = 'Please enter a valid 10-digit mobile number.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final res = await AuthService.checkPhone(digits);
      if (!mounted) return;
      setState(() {
        _phoneChecked = true;
        _isExistingWithPin = res['has_pin'] == true;
        if ((res['name'] ?? '').toString().isNotEmpty && _nameCtrl.text.isEmpty) {
          _nameCtrl.text = res['name'].toString();
        }
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _phoneChecked = true;
        _isExistingWithPin = false;
        _loading = false;
      });
    }
  }

  Future<void> _submitAuth() async {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    final pin = _pinCtrl.text.trim();
    if (digits.length != 10) {
      setState(() => _error = 'Enter a valid 10-digit mobile number.');
      return;
    }
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      setState(() => _error = 'Enter a 4 to 6 digit numeric PIN.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final user = await AuthService.authMobile(
        phone: digits,
        pin: pin,
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
      );
      if (!mounted) return;
      _syncControllers(user);
      setState(() => _loading = false);
      if (widget.popOnSuccess) {
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Welcome, ${user.name}!')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _loading = true);
    try {
      await AuthService.updateProfile(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        dob: _dobCtrl.text.trim(),
        tob: _tobCtrl.text.trim(),
        pob: _pobCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Birth & profile details saved!')),
      );
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    setState(() {
      _phoneChecked = false;
      _isExistingWithPin = false;
      _pinCtrl.clear();
      _error = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signed out & local data cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AzUser?>(
      valueListenable: AuthService.currentUser,
      builder: (context, user, _) {
        return LightAmbientBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: buildAzHeader(
              showBack: true,
              subtitle: user != null ? '• My Account' : '• Sign In',
            ),
            body: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (user == null) _buildLoginCard() else _buildProfileCard(user),
                const SizedBox(height: 16),
                const SectionHeader(title: 'Privacy, Security & Policies'),
                GlassCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Column(
                    children: [
                      _PolicyTile(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Privacy Policy',
                        subtitle: 'How AstroZiva protects your birth & chat data',
                        onTap: () => launchTrustedUrl(context, 'https://www.astroziva.com/our-policy.php'),
                      ),
                      const Divider(height: 1, color: AzColors.borderLight),
                      _PolicyTile(
                        icon: Icons.description_outlined,
                        title: 'Terms & Conditions',
                        subtitle: 'Platform rules and consultation guidelines',
                        onTap: () => launchTrustedUrl(context, 'https://www.astroziva.com/terms_conditions.php'),
                      ),
                      const Divider(height: 1, color: AzColors.borderLight),
                      _PolicyTile(
                        icon: Icons.currency_rupee_rounded,
                        title: 'Refund & Cancellation Policy',
                        subtitle: 'Transparent wallet and booking refund rules',
                        onTap: () => launchTrustedUrl(context, 'https://www.astroziva.com/refund_policy.php'),
                      ),
                      const Divider(height: 1, color: AzColors.borderLight),
                      _PolicyTile(
                        icon: Icons.info_outline_rounded,
                        title: 'Astrology & Advisory Disclaimer',
                        subtitle: 'Spiritual guidance notice (not medical/legal advice)',
                        onTap: () => launchTrustedUrl(context, 'https://www.astroziva.com/disclaimer.php'),
                      ),
                      const Divider(height: 1, color: AzColors.borderLight),
                      _PolicyTile(
                        icon: Icons.auto_awesome_rounded,
                        title: 'Astrologer Partner Login',
                        subtitle: 'Sign in to manage bookings, live chat, questions & payouts',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AstrologerLoginScreen()),
                        ),
                      ),
                      const Divider(height: 1, color: AzColors.borderLight),
                      _PolicyTile(
                        icon: Icons.system_update_rounded,
                        title: 'Check for App Updates',
                        subtitle: 'Download & install latest AstroZiva update in-app',
                        onTap: () => AppUpdater.checkForUpdate(context, manual: true),
                      ),
                      if (user != null) ...[
                        const Divider(height: 1, color: AzColors.borderLight),
                        _PolicyTile(
                          icon: Icons.logout_rounded,
                          title: 'Sign Out & Clear Local Session',
                          subtitle: 'Remove encrypted token from this device',
                          iconColor: Colors.redAccent,
                          onTap: _logout,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'AstroZiva v1.0.10 • com.astroziva.app\nHTTPS Enforced • Hardware Keystore • Zero Ad-ID Tracking',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: AzColors.textMuted, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoginCard() {
    return GlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Image.asset('assets/images/logobanner.png', height: 30, fit: BoxFit.contain)),
          const SizedBox(height: 16),
          Text(
            !_usePinMode
                ? 'Sign In with Mobile OTP'
                : (!_phoneChecked
                    ? 'Sign In with PIN'
                    : (_isExistingWithPin ? 'Welcome Back' : 'Complete Account Setup')),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            !_usePinMode
                ? 'Receive a 6-digit SMS OTP on your mobile number to book & pay securely.'
                : (!_phoneChecked
                    ? 'Login with your mobile number & 4-digit security PIN.'
                    : (_isExistingWithPin
                        ? 'Enter your 4-digit security PIN to sign in.'
                        : 'Set a 4-digit security PIN for instant future logins.')),
            style: const TextStyle(fontSize: 12, color: AzColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _phoneCtrl,
            enabled: !_usePinMode || !_phoneChecked,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: azInputDecoration(
              'Mobile Number',
              prefixText: '+91 ',
              hint: '10-digit mobile number',
              icon: Icons.phone_android_rounded,
            ),
          ),
          if (!_usePinMode) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _nameCtrl,
              decoration: azInputDecoration('Full Name (Optional)', hint: 'Your name', icon: Icons.person_outline_rounded),
            ),
          ],
          if (_usePinMode && _phoneChecked) ...[
            if (!_isExistingWithPin) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _nameCtrl,
                decoration: azInputDecoration('Full Name', hint: 'Your name', icon: Icons.person_outline_rounded),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: azInputDecoration('Email (Optional)', hint: 'For booking receipts', icon: Icons.email_outlined),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _pinCtrl,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: azInputDecoration(
                _isExistingWithPin ? '4-Digit PIN' : 'Create 4-Digit PIN',
                hint: 'Enter 4-6 digits',
                icon: Icons.lock_outline_rounded,
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 14),
          SaffronGlowButton(
            icon: !_usePinMode
                ? Icons.sms_outlined
                : (_phoneChecked ? Icons.verified_user_rounded : Icons.arrow_forward_rounded),
            label: _loading
                ? 'Please wait...'
                : (!_usePinMode
                    ? 'Send SMS OTP  →'
                    : (!_phoneChecked ? 'Continue  →' : (_isExistingWithPin ? 'Sign In Now' : 'Create Account & Login'))),
            onTap: _loading
                ? () {}
                : (!_usePinMode ? _sendSmsOtpAndLogin : (_phoneChecked ? _submitAuth : _continueWithPhone)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() {
              _usePinMode = !_usePinMode;
              _phoneChecked = false;
              _pinCtrl.clear();
              _error = null;
            }),
            child: Text(
              _usePinMode ? 'Use SMS OTP Instead' : 'Or Login with 4-Digit PIN',
              style: const TextStyle(color: AzColors.textSecondary, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(AzUser user) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: AzColors.headerGradient,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : 'D',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFFFACC15)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text('+91 ${user.phone}', style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
                child: Text(
                  '₹${user.walletBalance.toStringAsFixed(0)}',
                  style: const TextStyle(color: Color(0xFFFACC15), fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          borderRadius: 20,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Saved Birth & Contact Details', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
              const SizedBox(height: 12),
              TextField(controller: _nameCtrl, decoration: azInputDecoration('Full Name', icon: Icons.person_outline)),
              const SizedBox(height: 10),
              TextField(controller: _emailCtrl, decoration: azInputDecoration('Email', icon: Icons.email_outlined)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: _dobCtrl, decoration: azInputDecoration('DOB (YYYY-MM-DD)', icon: Icons.cake_outlined))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: _tobCtrl, decoration: azInputDecoration('Time (HH:MM)', icon: Icons.access_time_rounded))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(controller: _pobCtrl, decoration: azInputDecoration('Birth Place (City, India)', icon: Icons.location_on_outlined)),
              const SizedBox(height: 14),
              SaffronGlowButton(
                label: _loading ? 'Saving...' : 'Save Profile Details',
                onTap: _loading ? () {} : _saveProfile,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PolicyTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color iconColor;

  const _PolicyTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor = AzColors.saffron,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFFFF7ED),
        child: Icon(icon, color: iconColor, size: 19),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AzColors.textPrimary)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AzColors.textMuted),
      onTap: onTap,
    );
  }
}
