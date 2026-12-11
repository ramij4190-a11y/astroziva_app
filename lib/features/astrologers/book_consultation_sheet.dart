import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/auth_service.dart';
import '../../core/glass_ui.dart';
import '../auth/login_screen.dart';
import '../wallet/razorpay_checkout_screen.dart';

Future<void> showBookConsultationSheet(
  BuildContext context,
  Map<String, dynamic> astrologer, {
  String initialMode = 'Chat',
  String? initialDateLabel,
  String? initialSlot,
}) async {
  final loggedIn = await ensureLoggedIn(context);
  if (!loggedIn || !context.mounted) return;

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _BookConsultationSheet(
      astrologer: astrologer,
      initialMode: initialMode,
      initialDateLabel: initialDateLabel,
      initialSlot: initialSlot,
    ),
  );
}

class _BookConsultationSheet extends StatefulWidget {
  final Map<String, dynamic> astrologer;
  final String initialMode;
  final String? initialDateLabel;
  final String? initialSlot;

  const _BookConsultationSheet({
    required this.astrologer,
    required this.initialMode,
    this.initialDateLabel,
    this.initialSlot,
  });

  @override
  State<_BookConsultationSheet> createState() => _BookConsultationSheetState();
}

class _BookConsultationSheetState extends State<_BookConsultationSheet> {
  late String _mode;
  int _duration = 15;
  int _dayOffset = 0;
  String? _slot;
  String _paymentMethod = 'razorpay';
  bool _submitting = false;
  List<String> _bookedSlots = [];

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _tobCtrl = TextEditingController();
  final _pobCtrl = TextEditingController();

  List<String> get _allSlots {
    final raw = widget.astrologer['slots'];
    if (raw is List && raw.isNotEmpty) return raw.map((e) => e.toString()).toList();
    final str = (widget.astrologer['available_slots'] ?? '11 AM, 12 PM, 1 PM, 2 PM, 3 PM, 4 PM, 5 PM').toString();
    return str.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  String get _isoDate {
    final d = DateTime.now().add(Duration(days: _dayOffset));
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _dayOffset = widget.initialDateLabel == 'Tomorrow' ? 1 : 0;
    _slot = widget.initialSlot ?? (_allSlots.isNotEmpty ? _allSlots.first : '11 AM');

    final u = AuthService.currentUser.value;
    if (u != null) {
      _nameCtrl.text = u.name;
      _phoneCtrl.text = u.phone;
      _dobCtrl.text = u.dob;
      _tobCtrl.text = u.tob;
      _pobCtrl.text = u.pob;
      final price = _duration == 45 ? AuthService.config.price45 : AuthService.config.price15;
      if (u.walletBalance >= price) _paymentMethod = 'wallet';
    }
    _fetchBookedSlots();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _dobCtrl.dispose();
    _tobCtrl.dispose();
    _pobCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchBookedSlots() async {
    try {
      final res = await ApiClient().client.get('/get_booked_slots.php', queryParameters: {
        'date': _isoDate,
        'astrologer': (widget.astrologer['name'] ?? '').toString(),
      });
      if (res.data is Map && res.data['booked_slots'] is List && mounted) {
        setState(() {
          _bookedSlots = (res.data['booked_slots'] as List).map((e) => e.toString()).toList();
          if (_bookedSlots.contains(_slot)) {
            final free = _allSlots.where((s) => !_bookedSlots.contains(s)).toList();
            _slot = free.isNotEmpty ? free.first : null;
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _confirmAndPay() async {
    if (_slot == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an available time slot.')));
      return;
    }
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your Name and 10-digit Phone.')));
      return;
    }

    setState(() => _submitting = true);
    try {
      final res = await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'booking_create'},
        data: {
          'service_type': 'consultation',
          'payment_method': _paymentMethod,
          'astrologer_id': (widget.astrologer['id'] as num?)?.toInt() ?? 0,
          'consultation_mode': _mode,
          'duration': _duration,
          'preferred_date': _isoDate,
          'preferred_slot': _slot,
          'name': _nameCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
          'dob': _dobCtrl.text.trim(),
          'tob': _tobCtrl.text.trim(),
          'pob': _pobCtrl.text.trim(),
        },
      );
      final data = res.data as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception(data['error'] ?? 'Could not create booking');
      }

      if (data['paid'] == true) {
        await AuthService.refreshProfile();
        if (!mounted) return;
        Navigator.of(context).pop();
        _showSuccessDialog(data['booking_id'].toString(), _duration);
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
            title: 'AstroZiva Consultation',
            description: '$_mode with ${widget.astrologer['name']} ($_duration mins)',
            userName: _nameCtrl.text.trim(),
            userPhone: _phoneCtrl.text.trim(),
            userEmail: user?.email ?? '',
          ),
        ),
      );

      if (payRes == null || payRes['status'] != 'success') {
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
          'service_type': 'consultation',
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
        _showSuccessDialog(vData['booking_id'].toString(), _duration);
      } else {
        throw Exception(vData['error'] ?? 'Payment verification failed');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ApiClient.formatError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSuccessDialog(String bookingId, int duration) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AzColors.emerald),
            SizedBox(width: 8),
            Text('Booking Confirmed!', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          ],
        ),
        content: Text(
          'Your $duration-min $_mode with ${widget.astrologer['name']} is confirmed for $_isoDate at $_slot.\n\nBooking ID: $bookingId\nTrack anytime under Wallet & Orders.',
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
    final price = _duration == 45 ? AuthService.config.price45 : AuthService.config.price15;
    final bal = AuthService.currentUser.value?.walletBalance ?? 0.0;
    final canWallet = bal >= price;
    final fullDayBlocked = _bookedSlots.contains('FULL_DAY');

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.94,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            Text('Book with ${widget.astrologer['name']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
            const SizedBox(height: 12),
            const Text('Consultation Mode', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: ['Chat', 'Audio Call', 'Video Call'].map((m) {
                final active = _mode == m;
                return ChoiceChip(
                  label: Text(m, style: TextStyle(fontWeight: FontWeight.w700, color: active ? Colors.white : AzColors.textPrimary)),
                  selected: active,
                  selectedColor: AzColors.saffron,
                  onSelected: (_) => setState(() => _mode = m),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            const Text('Duration & Fee', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Text('15 Mins • ₹${AuthService.config.price15}', style: TextStyle(fontWeight: FontWeight.w700, color: _duration == 15 ? Colors.white : AzColors.textPrimary)),
                    selected: _duration == 15,
                    selectedColor: AzColors.royalPlum,
                    onSelected: (_) => setState(() => _duration = 15),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Text('45 Mins • ₹${AuthService.config.price45}', style: TextStyle(fontWeight: FontWeight.w700, color: _duration == 45 ? Colors.white : AzColors.textPrimary)),
                    selected: _duration == 45,
                    selectedColor: AzColors.royalPlum,
                    onSelected: (_) => setState(() => _duration = 45),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Date & Time Slot', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text('Today', style: TextStyle(color: _dayOffset == 0 ? Colors.white : AzColors.textPrimary)),
                  selected: _dayOffset == 0,
                  selectedColor: AzColors.saffron,
                  onSelected: (_) { setState(() => _dayOffset = 0); _fetchBookedSlots(); },
                ),
                ChoiceChip(
                  label: Text('Tomorrow', style: TextStyle(color: _dayOffset == 1 ? Colors.white : AzColors.textPrimary)),
                  selected: _dayOffset == 1,
                  selectedColor: AzColors.saffron,
                  onSelected: (_) { setState(() => _dayOffset = 1); _fetchBookedSlots(); },
                ),
                ChoiceChip(
                  label: Text('Day After', style: TextStyle(color: _dayOffset == 2 ? Colors.white : AzColors.textPrimary)),
                  selected: _dayOffset == 2,
                  selectedColor: AzColors.saffron,
                  onSelected: (_) { setState(() => _dayOffset = 2); _fetchBookedSlots(); },
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (fullDayBlocked)
              const Text('All slots are booked for this day. Please choose Tomorrow.', style: TextStyle(color: Colors.redAccent, fontSize: 12))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allSlots.map((s) {
                  final taken = _bookedSlots.contains(s);
                  final active = _slot == s && !taken;
                  return GestureDetector(
                    onTap: taken ? null : () => setState(() => _slot = s),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: taken ? const Color(0xFFFFF7ED) : (active ? const Color(0xFFFFF7ED) : Colors.white),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: active ? AzColors.saffron : AzColors.borderLight, width: active ? 1.5 : 1),
                      ),
                      child: Text(
                        s,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          decoration: taken ? TextDecoration.lineThrough : null,
                          color: taken ? AzColors.textMuted : (active ? AzColors.saffron : AzColors.textPrimary),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 14),
            TextField(controller: _nameCtrl, decoration: azInputDecoration('Devotee Name', icon: Icons.person_outline)),
            const SizedBox(height: 10),
            TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: azInputDecoration('Mobile Number', icon: Icons.phone_android_rounded)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: _dobCtrl, decoration: azInputDecoration('DOB (YYYY-MM-DD)', icon: Icons.cake_outlined))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _tobCtrl, decoration: azInputDecoration('Birth Time', icon: Icons.access_time_rounded))),
              ],
            ),
            const SizedBox(height: 10),
            TextField(controller: _pobCtrl, decoration: azInputDecoration('Birth Place (City)', icon: Icons.location_on_outlined)),
            const SizedBox(height: 14),
            const Text('Payment Method', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary)),
            const SizedBox(height: 6),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              value: 'wallet',
              groupValue: _paymentMethod,
              activeColor: AzColors.saffron,
              title: Text('AstroZiva Wallet (Balance: ₹${bal.toStringAsFixed(0)})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              subtitle: canWallet ? const Text('Instant 1-tap confirmation', style: TextStyle(fontSize: 11, color: AzColors.emerald)) : Text('Needs ₹$price (or pay online below)', style: const TextStyle(fontSize: 11, color: AzColors.textMuted)),
              onChanged: canWallet ? (v) => setState(() => _paymentMethod = v!) : null,
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              value: 'razorpay',
              groupValue: _paymentMethod,
              activeColor: AzColors.saffron,
              title: Text('Pay ₹$price Online (UPI / Card / NetBanking)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              subtitle: const Text('In-app Razorpay Secure Checkout', style: TextStyle(fontSize: 11, color: AzColors.textSecondary)),
              onChanged: (v) => setState(() => _paymentMethod = v!),
            ),
            const SizedBox(height: 12),
            SaffronGlowButton(
              icon: Icons.lock_rounded,
              label: _submitting ? 'Processing...' : 'Confirm & Pay ₹$price  →',
              onTap: _submitting ? () {} : _confirmAndPay,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ],
        ),
      ),
    );
  }
}
