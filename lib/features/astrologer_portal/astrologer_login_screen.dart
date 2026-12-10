import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/astrologer_service.dart';
import '../../core/glass_ui.dart';
import 'astrologer_dashboard_screen.dart';

class AstrologerLoginScreen extends StatefulWidget {
  const AstrologerLoginScreen({super.key});

  @override
  State<AstrologerLoginScreen> createState() => _AstrologerLoginScreenState();
}

class _AstrologerLoginScreenState extends State<AstrologerLoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkExisting();
  }

  Future<void> _checkExisting() async {
    final t = await AstrologerService.getToken();
    if (t != null && t.isNotEmpty && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AstrologerDashboardScreen()),
      );
    }
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_userCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = 'Please enter your Astrologer username and password.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AstrologerService.login(_userCtrl.text.trim(), _passCtrl.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AstrologerDashboardScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = ApiClient.formatError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: buildAzHeader(showBack: true, subtitle: '• Astrologer Portal'),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: GlassCard(
              borderRadius: 24,
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFF7ED),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: AzColors.saffron, size: 30),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Astrologer Panel Login',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Manage consultations, live chats, user questions & payouts',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: AzColors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(_error!, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextField(
                    controller: _userCtrl,
                    decoration: InputDecoration(
                      labelText: 'Username, Slug or Name',
                      prefixIcon: const Icon(Icons.person_outline, color: AzColors.saffron),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline, color: AzColors.saffron),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SaffronGlowButton(
                    icon: Icons.login_rounded,
                    label: _loading ? 'Signing in...' : 'Sign In to Astrologer Panel  →',
                    onTap: _loading ? () {} : _submit,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
