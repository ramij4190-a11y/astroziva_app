import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Recharge Successful! Payment ID: ${res.paymentId}')),
    );
  }

  void _onError(PaymentFailureResponse res) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Payment Cancelled/Failed: ${res.message ?? "Error"}')),
    );
  }

  void _startRazorpay() {
    final options = {
      'key': 'YOUR_RAZORPAY_KEY_ID',
      'amount': _selectedAmount * 100,
      'name': 'AstroZiva',
      'description': 'Wallet Recharge ₹$_selectedAmount',
      'currency': 'INR',
    };
    _razorpay.open(options);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet & Recharge')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Select Recharge Amount', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _amounts.map((amt) {
                final selected = amt == _selectedAmount;
                return ChoiceChip(
                  label: Text('₹$amt', style: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.white : Colors.black87)),
                  selected: selected,
                  selectedColor: const Color(0xFFEA580C),
                  onSelected: (_) => setState(() => _selectedAmount = amt),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _startRazorpay,
              icon: const Icon(Icons.bolt),
              label: Text('Recharge ₹$_selectedAmount via UPI / Card'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
