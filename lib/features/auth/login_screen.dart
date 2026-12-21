import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_updater.dart';
import '../../core/auth_service.dart';
import '../../core/glass_ui.dart';
import 'firebase_otp_screen.dart';
import '../astrologer_portal/astrologer_login_screen.dart';

/// Ensures a logged-in user exists; opens a simple phone-first bottom sheet if needed.
Future<bool> ensureLoggedIn(BuildContext context) async {
  if (AuthService.currentUser.value != null) return true;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (_) => const _QuickPhoneLoginSheet(),
  );
  return ok == true || AuthService.currentUser.value != null;
}

/// Friendly inline banner shown on home screens when the user is not logged in yet.
class QuickLoginBanner extends StatelessWidget {
  const QuickLoginBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AzUser?>(
      valueListenable: AuthService.currentUser,
      builder: (context, user, _) {
        if (user != null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassCard(
            borderRadius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () => ensureLoggedIn(context),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AzColors.peachWash,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.phone_android_rounded, color: AzColors.saffronDeep, size: 22),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Login with Phone Number',
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Quick OTP sign in for easy booking',
                        style: TextStyle(fontSize: 12, color: AzColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AzColors.saffronDeep, AzColors.saffron]),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Login',
                    style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickPhoneLoginSheet extends StatelessWidget {
  const _QuickPhoneLoginSheet();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AzColors.borderLight,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AzColors.peachWash,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.phone_android_rounded, color: AzColors.saffronDeep, size: 22),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Phone Login',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                      ),
                      Text(
                        'Enter your mobile number to continue',
                        style: TextStyle(fontSize: 12.5, color: AzColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AzColors.textMuted),
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _PhoneLoginForm(
              autofocusPhone: true,
              onSuccess: (user) => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneLoginForm extends StatefulWidget {
  final bool autofocusPhone;
  final ValueChanged<AzUser> onSuccess;

  const _PhoneLoginForm({
    this.autofocusPhone = false,
    required this.onSuccess,
  });

  @override
  State<_PhoneLoginForm> createState() => _PhoneLoginFormState();
}

class _PhoneLoginFormState extends State<_PhoneLoginForm> {
  final _phoneCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();

  bool _usePinMode = false;
  bool _phoneChecked = false;
  bool _isExistingWithPin = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _pinCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendSmsOtpAndLogin() async {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      setState(() => _error = 'Please enter your 10-digit mobile number.');
      return;
    }
    setState(() => _error = null);
    final otpRes = await Navigator.of(context).push<Map<String, dynamic>?>(
      MaterialPageRoute(builder: (_) => FirebaseOtpScreen(phone: digits)),
    );
    if (otpRes == null || otpRes['status'] != 'success' || !mounted) return;

    setState(() { _loading = true; _error = null; });
    try {
      final user = await AuthService.authWithFirebaseOtp(
        firebaseIdToken: (otpRes['firebase_id_token'] ?? '').toString(),
        phone: digits,
        name: _nameCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() => _loading = false);
      widget.onSuccess(user);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = ApiClient.formatError(e);
      });
    }
  }

  Future<void> _continueWithPhone() async {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      setState(() => _error = 'Please enter your 10-digit mobile number.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final res = await AuthService.checkPhone(digits);
      if (!mounted) return;
      setState(() {
        _phoneChecked = true;
        _isExistingWithPin = res['has_pin'] == true;
        if (res['name'] != null && res['name'].toString().isNotEmpty) {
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

  Future<void> _submitPinAuth() async {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    final pin = _pinCtrl.text.trim();
    if (digits.length != 10) {
      setState(() => _error = 'Please enter your 10-digit mobile number.');
      return;
    }
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      setState(() => _error = 'Please enter a 4-digit PIN.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final user = await AuthService.authMobile(
        phone: digits,
        pin: pin,
        name: _nameCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() => _loading = false);
      widget.onSuccess(user);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _phoneCtrl,
          autofocus: widget.autofocusPhone,
          enabled: !_usePinMode || !_phoneChecked,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: 1.0),
          decoration: azInputDecoration(
            'Mobile Number',
            prefixText: '+91 ',
            hint: '10-digit phone number',
            icon: Icons.call_rounded,
          ),
        ),
        if (_usePinMode && _phoneChecked) ...[
          if (!_isExistingWithPin) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _nameCtrl,
              decoration: azInputDecoration('Your Name', hint: 'Enter your name', icon: Icons.person_outline_rounded),
            ),
          ],
          const SizedBox(height: 10),
          TextField(
            controller: _pinCtrl,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 6,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 4),
            decoration: azInputDecoration(
              _isExistingWithPin ? 'Enter 4-Digit PIN' : 'Set 4-Digit PIN',
              hint: '4 digits (e.g. 1234)',
              icon: Icons.lock_outline_rounded,
            ),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Text(
              _error!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
        const SizedBox(height: 12),
        SaffronGlowButton(
          icon: !_usePinMode
              ? Icons.sms_outlined
              : (_phoneChecked ? Icons.check_circle_outline_rounded : Icons.arrow_forward_rounded),
          label: _loading
              ? 'Please wait...'
              : (!_usePinMode
                  ? 'Send OTP & Continue  →'
                  : (!_phoneChecked ? 'Continue  →' : (_isExistingWithPin ? 'Login Now' : 'Create & Login'))),
          onTap: _loading
              ? () {}
              : (!_usePinMode ? _sendSmsOtpAndLogin : (_phoneChecked ? _submitPinAuth : _continueWithPhone)),
          padding: const EdgeInsets.symmetric(vertical: 15),
        ),
        const SizedBox(height: 6),
        Center(
          child: TextButton(
            onPressed: () => setState(() {
              _usePinMode = !_usePinMode;
              _phoneChecked = false;
              _pinCtrl.clear();
              _error = null;
            }),
            child: Text(
              _usePinMode ? 'Use Phone OTP Instead (Easiest)' : 'Or Login with 4-Digit PIN',
              style: const TextStyle(color: AzColors.textSecondary, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
}

class LoginScreen extends StatefulWidget {
  final bool popOnSuccess;
  const LoginScreen({super.key, this.popOnSuccess = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _tobCtrl = TextEditingController();
  final _pobCtrl = TextEditingController();

  bool _loading = false;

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
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _dobCtrl.dispose();
    _tobCtrl.dispose();
    _pobCtrl.dispose();
    super.dispose();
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
          const Text(
            'Easy Phone Login',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
          ),
          const SizedBox(height: 4),
          const Text(
            'Enter your 10-digit mobile number to get an OTP and start booking in seconds.',
            style: TextStyle(fontSize: 13, color: AzColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 14),
          _PhoneLoginForm(
            onSuccess: (user) {
              _syncControllers(user);
              if (widget.popOnSuccess) {
                Navigator.of(context).pop(true);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Welcome, ${user.name}!')),
                );
              }
            },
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
