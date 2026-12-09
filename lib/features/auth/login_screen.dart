import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/glass_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  bool _saving = false;
  String? _savedPhone;
  String? _statusMsg;

  @override
  void initState() {
    super.initState();
    _loadSavedProfile();
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSavedProfile() async {
    final phone = await ApiClient.storage.read(key: 'user_phone');
    if (mounted && phone != null && phone.isNotEmpty) {
      setState(() {
        _savedPhone = phone;
        _phoneCtrl.text = phone;
      });
    }
  }

  Future<void> _savePhoneLocally() async {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      setState(() => _statusMsg = 'Please enter a valid 10-digit Indian mobile number.');
      return;
    }
    setState(() { _saving = true; _statusMsg = null; });
    await ApiClient.storage.write(key: 'user_phone', value: digits);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _savedPhone = digits;
      _statusMsg = 'Saved securely on this device using Android Encrypted Storage.';
    });
  }

  Future<void> _clearLocalData() async {
    await ApiClient.storage.deleteAll();
    if (!mounted) return;
    setState(() {
      _savedPhone = null;
      _phoneCtrl.clear();
      _statusMsg = 'All local tokens and preferences cleared from this device.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: buildAzHeader(showBack: true, subtitle: '• Account & Privacy'),
        body: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            GlassCard(
              borderRadius: 22,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: Image.asset('assets/images/logobanner.png', height: 30, fit: BoxFit.contain)),
                  const SizedBox(height: 16),
                  Text(
                    _savedPhone != null ? 'Saved Devotee Profile (+91 $_savedPhone)' : 'Devotee Account & Sign-In',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your mobile number stays encrypted in Android Keystore for faster consultations.',
                    style: TextStyle(fontSize: 12, color: AzColors.textSecondary, height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: azInputDecoration(
                      'Mobile Number',
                      prefixText: '+91 ',
                      hint: '10-digit mobile number',
                      icon: Icons.phone_android_rounded,
                    ),
                  ),
                  if (_statusMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(_statusMsg!, style: const TextStyle(color: AzColors.saffron, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                  const SizedBox(height: 12),
                  SaffronGlowButton(
                    icon: Icons.lock_outline_rounded,
                    label: _saving ? 'Saving...' : 'Save Mobile Securely',
                    onTap: _saving ? () {} : _savePhoneLocally,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => launchTrustedUrl(context, 'https://www.astroziva.com/app/wallet.php'),
                    icon: const Icon(Icons.open_in_new_rounded, size: 17),
                    label: const Text('Sign In / Manage Orders on AstroZiva Web'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AzColors.royalPlum,
                      side: const BorderSide(color: AzColors.borderLight),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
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
                    icon: Icons.delete_outline_rounded,
                    title: 'Clear Local Session & App Data',
                    subtitle: 'Erase encrypted tokens & saved phone on this device',
                    iconColor: Colors.redAccent,
                    onTap: _clearLocalData,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'AstroZiva v1.0.0 • com.astroziva.app\nHTTPS Enforced • Hardware Keystore • Zero Ad-ID Tracking',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AzColors.textMuted, height: 1.5),
              ),
            ),
          ],
        ),
      ),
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
