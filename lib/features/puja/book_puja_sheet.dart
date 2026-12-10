import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/auth_service.dart';
import '../../core/glass_ui.dart';
import '../auth/login_screen.dart';
import '../wallet/razorpay_checkout_screen.dart';

Future<void> showBookPujaSheet(
  BuildContext context, {
  required Map<String, dynamic> puja,
  Map<String, dynamic>? selectedPackage,
  bool includePrasad = false,
}) async {
  final ok = await ensureLoggedIn(context);
  if (!ok || !context.mounted) return;
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _SankalpCheckoutSheet(
      serviceType: 'puja',
      title: (puja['name'] ?? 'Sacred Puja').toString(),
      subtitle: selectedPackage != null ? '${selectedPackage['name']}' : 'Standard Sankalp Seva',
      itemId: (puja['id'] as num?)?.toInt() ?? 0,
      packageId: (selectedPackage?['id'] as num?)?.toInt(),
      includePrasad: includePrasad,
      amount: ((selectedPackage?['price'] ?? puja['price'] ?? 351) as num).toInt() +
          (includePrasad ? ((puja['prasad_delivery_fee'] ?? 0) as num).toInt() : 0),
    ),
  );
}

Future<void> showBookChadhawaSheet(
  BuildContext context, {
  required Map<String, dynamic> chadhawa,
}) async {
  final ok = await ensureLoggedIn(context);
  if (!ok || !context.mounted) return;
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _SankalpCheckoutSheet(
      serviceType: 'chadhawa',
      title: (chadhawa['title'] ?? 'Sacred Chadhawa').toString(),
      subtitle: (chadhawa['temple_name'] ?? 'Consecrated Temple').toString(),
      itemId: (chadhawa['id'] as num?)?.toInt() ?? 0,
      amount: ((chadhawa['price'] ?? 101) as num).toInt(),
    ),
  );
}

Future<void> showBookChadhawaCartSheet(
  BuildContext context, {
  required Map<String, dynamic> puja,
  required List<Map<String, dynamic>> items,
  required int totalAmount,
}) async {
  if (items.isEmpty) return;
  final ok = await ensureLoggedIn(context);
  if (!ok || !context.mounted) return;
  final firstId = (items.first['id'] as num?)?.toInt() ?? 0;
  final names = items.map((e) => (e['title'] ?? '').toString()).where((s) => s.isNotEmpty).join(', ');
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _SankalpCheckoutSheet(
      serviceType: 'chadhawa',
      title: '${puja['name'] ?? 'Temple'} Chadhawa (${items.length} Sevas)',
      subtitle: names.isNotEmpty ? names : (puja['temple_name'] ?? 'Consecrated Temple').toString(),
      itemId: firstId,
      amount: totalAmount,
    ),
  );
}

class _SankalpCheckoutSheet extends StatefulWidget {
  final String serviceType; // 'puja' | 'chadhawa'
  final String title;
  final String subtitle;
  final int itemId;
  final int? packageId;
  final bool includePrasad;
  final int amount;

  const _SankalpCheckoutSheet({
    required this.serviceType,
    required this.title,
    required this.subtitle,
    required this.itemId,
    this.packageId,
    this.includePrasad = false,
    required this.amount,
  });

  @override
  State<_SankalpCheckoutSheet> createState() => _SankalpCheckoutSheetState();
}

class _SankalpCheckoutSheetState extends State<_SankalpCheckoutSheet> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _gotraCtrl = TextEditingController(text: 'Kashyap');
  final _familyCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();
  String _paymentMethod = 'razorpay';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final u = AuthService.currentUser.value;
    if (u != null) {
      _nameCtrl.text = u.name;
      _phoneCtrl.text = u.phone;
      if (u.walletBalance >= widget.amount) _paymentMethod = 'wallet';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _gotraCtrl.dispose();
    _familyCtrl.dispose();
    _addrCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter Devotee Name and 10-digit Mobile Number.')));
      return;
    }
    setState(() => _submitting = true);
    try {
      final payload = <String, dynamic>{
        'service_type': widget.serviceType,
        'payment_method': _paymentMethod,
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'gotra': _gotraCtrl.text.trim().isEmpty ? 'Kashyap' : _gotraCtrl.text.trim(),
      };
      if (widget.serviceType == 'puja') {
        payload['puja_id'] = widget.itemId;
        if (widget.packageId != null) payload['package_id'] = widget.packageId;
        payload['family_members'] = _familyCtrl.text.trim();
        payload['include_prasad'] = widget.includePrasad;
        payload['shipping_address'] = _addrCtrl.text.trim();
      } else {
        payload['chadhawa_id'] = widget.itemId;
        payload['sankalp_message'] = _familyCtrl.text.trim();
      }

      final res = await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'booking_create'},
        data: payload,
      );
      final data = res.data as Map<String, dynamic>;
      if (data['success'] != true) throw Exception(data['error'] ?? 'Could not create order');

      if (data['paid'] == true) {
        await AuthService.refreshProfile();
        if (!mounted) return;
        Navigator.of(context).pop();
        _showSuccess(data['booking_id'].toString());
        return;
      }

      if (!mounted) return;
      final user = AuthService.currentUser.value;
      final payRes = await Navigator.of(context).push<Map<String, dynamic>?>(
        MaterialPageRoute(
          builder: (_) => RazorpayCheckoutScreen(
            keyId: data['key_id'].toString(),
            orderId: data['razorpay_order_id'].toString(),
            amountPaise: (data['amount_paise'] as num).toInt(),
            title: widget.serviceType == 'puja' ? 'AstroZiva Puja' : 'AstroZiva Chadhawa',
            description: widget.title,
            userName: _nameCtrl.text.trim(),
            userPhone: _phoneCtrl.text.trim(),
            userEmail: user?.email ?? '',
          ),
        ),
      );
      if (payRes == null || payRes['status'] != 'success' || !mounted) {
        if (mounted) {
          setState(() => _submitting = false);
          final err = payRes?['error']?.toString();
          if (err != null && err.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
          }
        }
        return;
      }

      final vRes = await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'booking_verify_payment'},
        data: {
          'service_type': widget.serviceType,
          'db_order_id': data['db_order_id'],
          'razorpay_order_id': payRes['razorpay_order_id'],
          'razorpay_payment_id': payRes['razorpay_payment_id'],
          'razorpay_signature': payRes['razorpay_signature'],
        },
      );
      final vData = vRes.data as Map<String, dynamic>;
      if (vData['success'] == true) {
        await AuthService.refreshProfile();
        if (!mounted) return;
        Navigator.of(context).pop();
        _showSuccess(vData['booking_id'].toString());
      } else {
        throw Exception(vData['error'] ?? 'Payment verification failed');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ApiClient.formatError(e))));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSuccess(String orderId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AzColors.emerald),
            SizedBox(width: 8),
            Text('Sankalp Confirmed!', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          ],
        ),
        content: Text(
          'Your ${widget.title} booking is confirmed.\n\nOrder ID: $orderId\nGotra: ${_gotraCtrl.text.trim()}\nTrack anytime in Wallet & Orders.',
          style: const TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done', style: TextStyle(color: AzColors.saffron, fontWeight: FontWeight.w800))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bal = AuthService.currentUser.value?.walletBalance ?? 0.0;
    final canWallet = bal >= widget.amount;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            Text(widget.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
            const SizedBox(height: 2),
            Text('${widget.subtitle} • ₹${widget.amount}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.saffron)),
            const SizedBox(height: 14),
            TextField(controller: _nameCtrl, decoration: azInputDecoration('Devotee Name (for Sankalp)', icon: Icons.person_outline)),
            const SizedBox(height: 10),
            TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: azInputDecoration('Mobile / WhatsApp', icon: Icons.phone_android_rounded)),
            const SizedBox(height: 10),
            TextField(controller: _gotraCtrl, decoration: azInputDecoration('Gotra (e.g. Kashyap, Bharadwaj)', icon: Icons.auto_awesome)),
            const SizedBox(height: 10),
            TextField(
              controller: _familyCtrl,
              decoration: azInputDecoration(
                widget.serviceType == 'puja' ? 'Family Members (Optional)' : 'Sankalp Wish / Prayer (Optional)',
                icon: Icons.groups_outlined,
              ),
            ),
            if (widget.includePrasad) ...[
              const SizedBox(height: 10),
              TextField(controller: _addrCtrl, maxLines: 2, decoration: azInputDecoration('Prasad Delivery Address & Pincode', icon: Icons.local_shipping_outlined)),
            ],
            const SizedBox(height: 14),
            const Text('Payment Method', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary)),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              value: 'wallet',
              groupValue: _paymentMethod,
              activeColor: AzColors.saffron,
              title: Text('AstroZiva Wallet (₹${bal.toStringAsFixed(0)})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              subtitle: canWallet ? const Text('Instant 1-tap Sankalp', style: TextStyle(fontSize: 11, color: AzColors.emerald)) : Text('Needs ₹${widget.amount}', style: const TextStyle(fontSize: 11, color: AzColors.textMuted)),
              onChanged: canWallet ? (v) => setState(() => _paymentMethod = v!) : null,
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              value: 'razorpay',
              groupValue: _paymentMethod,
              activeColor: AzColors.saffron,
              title: Text('Pay ₹${widget.amount} Online (UPI / Card / NetBanking)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              onChanged: (v) => setState(() => _paymentMethod = v!),
            ),
            const SizedBox(height: 12),
            SaffronGlowButton(
              icon: Icons.lock_rounded,
              label: _submitting ? 'Processing...' : 'Confirm & Pay ₹${widget.amount}  →',
              onTap: _submitting ? () {} : _submit,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ],
        ),
      ),
    );
  }
}
