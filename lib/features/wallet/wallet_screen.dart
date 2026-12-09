import 'package:flutter/material.dart';
import '../../core/glass_ui.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  int _selectedAmount = 200;
  final List<int> _amounts = [100, 200, 500, 1000, 2000];

  void _openSecureCheckout() {
    launchTrustedUrl(
      context,
      'https://www.astroziva.com/wallet.php?amount=$_selectedAmount',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(subtitle: '• Wallet'),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(colors: [Color(0xFF28183A), Color(0xFF4C1D95)]),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF28183A).withValues(alpha: 0.2),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.verified_user_rounded, size: 15, color: Color(0xFF86EFAC)),
                    SizedBox(width: 6),
                    Text(
                      'AstroZiva Consultation Wallet',
                      style: TextStyle(fontSize: 12.5, color: Colors.white70, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'HTTPS Encrypted Checkout',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFFFACC15)),
                ),
                SizedBox(height: 6),
                Text(
                  'Select a pack below to recharge safely for 1:1 live Vedic Chat, Call & Ask Pandit Ji consultations.',
                  style: TextStyle(fontSize: 12, color: Colors.white70, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Select Recharge Pack'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _amounts.map((amt) {
              final selected = amt == _selectedAmount;
              return GestureDetector(
                onTap: () => setState(() => _selectedAmount = amt),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: selected
                        ? const LinearGradient(colors: [Color(0xFFEA580C), Color(0xFFF97316)])
                        : null,
                    color: selected ? null : Colors.white,
                    border: Border.all(color: selected ? Colors.transparent : const Color(0xFFE2E8F0)),
                  ),
                  child: Text(
                    '₹$amt',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: selected ? Colors.white : AzColors.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          SaffronGlowButton(
            icon: Icons.lock_rounded,
            label: 'Continue ₹$_selectedAmount Checkout  →',
            onTap: _openSecureCheckout,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          const SizedBox(height: 18),
          GlassCard(
            borderRadius: 16,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Payment & Refund Assurance',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary),
                ),
                const SizedBox(height: 6),
                const Text(
                  'All payments open directly over verified HTTPS on astroziva.com via UPI, Cards, or NetBanking.',
                  style: TextStyle(fontSize: 12, color: AzColors.textSecondary, height: 1.45),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  children: [
                    TextButton(
                      onPressed: () => launchTrustedUrl(context, 'https://www.astroziva.com/refund_policy.php'),
                      child: const Text('Refund Policy ›', style: TextStyle(color: AzColors.saffron, fontWeight: FontWeight.w700)),
                    ),
                    TextButton(
                      onPressed: () => launchTrustedUrl(context, 'https://www.astroziva.com/terms_conditions.php'),
                      child: const Text('Terms & Conditions ›', style: TextStyle(color: AzColors.saffron, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
