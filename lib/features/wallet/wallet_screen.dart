import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../core/glass_ui.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  late Razorpay _razorpay;
  int _selectedAmount = 200;
  final List<int> _amounts = [100, 200, 500, 1000, 2000];

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onError);
  }

  void _onSuccess(PaymentSuccessResponse res) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Recharge Successful! ID: ${res.paymentId}')));
  }

  void _onError(PaymentFailureResponse res) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment Cancelled: ${res.message ?? "Error"}')));
  }

  void _startRazorpay() {
    _razorpay.open({
      'key': 'YOUR_RAZORPAY_KEY_ID',
      'amount': _selectedAmount * 100,
      'name': 'AstroZiva',
      'description': 'Wallet Recharge ₹$_selectedAmount',
      'currency': 'INR',
    });
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Wallet & Recharge', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 105),
        children: [
          GlassCard(
            borderRadius: 22,
            tint: const Color(0xFF8B5CF6),
            padding: const EdgeInsets.all(20),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Available Balance', style: TextStyle(fontSize: 12.5, color: AzColors.textMuted)),
                SizedBox(height: 6),
                Text('₹250.00', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AzColors.gold)),
                SizedBox(height: 4),
                Text('Use for instant Chat, Call & Ask Pandit Ji questions', style: TextStyle(fontSize: 11.5, color: Color(0xFFCBD5E1))),
              ],
            ),
          ),
          const SizedBox(height: 20),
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
                    gradient: selected ? const LinearGradient(colors: [Color(0xFFFF6B1A), Color(0xFFF59E0B)]) : null,
                    color: selected ? null : Colors.white.withValues(alpha: 0.08),
                    border: Border.all(color: selected ? Colors.transparent : Colors.white.withValues(alpha: 0.16)),
                  ),
                  child: Text('₹$amt', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: selected ? Colors.white : AzColors.textPrimary)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          SaffronGlowButton(
            icon: Icons.bolt,
            label: 'Recharge ₹$_selectedAmount via UPI / Card',
            onTap: _startRazorpay,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ],
      ),
    );
  }
}
