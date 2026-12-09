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
      backgroundColor: AzColors.bgCanvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: const Color(0xFFF1F5F9))),
        title: Row(
          children: [
            Image.asset('assets/images/logobanner.png', height: 24, fit: BoxFit.contain),
            const SizedBox(width: 8),
            const Text('• Wallet', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AzColors.textSecondary)),
          ],
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(colors: [Color(0xFF28183A), Color(0xFF4C1D95)]),
              boxShadow: [BoxShadow(color: const Color(0xFF28183A).withValues(alpha: 0.2), blurRadius: 18, offset: const Offset(0, 8))],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Available Balance', style: TextStyle(fontSize: 12.5, color: Colors.white70)),
                SizedBox(height: 6),
                Text('₹250.00', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFFFACC15))),
                SizedBox(height: 4),
                Text('Use for instant Chat, Call & Ask Pandit Ji questions', style: TextStyle(fontSize: 11.5, color: Colors.white70)),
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
                    gradient: selected ? const LinearGradient(colors: [Color(0xFFEA580C), Color(0xFFF97316)]) : null,
                    color: selected ? null : Colors.white,
                    border: Border.all(color: selected ? Colors.transparent : const Color(0xFFE2E8F0)),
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
