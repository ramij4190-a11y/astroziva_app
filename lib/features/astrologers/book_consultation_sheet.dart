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

  List<String> get _allSlots => parseAstrologerSlots(widget.astrologer);

  String get _isoDate {
    final d = DateTime.now().add(Duration(days: _dayOffset));
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    final slots = _allSlots;
    final requestedDayOffset = widget.initialDateLabel == 'Tomorrow' ? 1 : 0;
    final todayFree = slots.where((s) => !isConsultationSlotPast(s, 0)).toList();

    if (widget.initialDateLabel == null && todayFree.isEmpty) {
      _dayOffset = 1;
      _slot = slots.isNotEmpty ? slots.first : null;
    } else {
      _dayOffset = requestedDayOffset;
      final candidate = widget.initialSlot;
      if (candidate != null && !isConsultationSlotPast(candidate, _dayOffset)) {
        _slot = candidate;
      } else {
        final free = slots.where((s) => !isConsultationSlotPast(s, _dayOffset)).toList();
        _slot = free.isNotEmpty ? free.first : null;
      }
    }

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
          if (_bookedSlots.contains('FULL_DAY')) {
            _slot = null;
          } else if (_slot == null || _bookedSlots.contains(_slot) || isConsultationSlotPast(_slot!, _dayOffset)) {
            final free = _allSlots
                .where((s) => !_bookedSlots.contains(s) && !isConsultationSlotPast(s, _dayOffset))
                .toList();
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

  static const List<({String label, IconData icon})> _modes = [
    (label: 'Chat', icon: Icons.chat_bubble_outline_rounded),
    (label: 'Audio Call', icon: Icons.call_outlined),
    (label: 'Video Call', icon: Icons.videocam_outlined),
  ];

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _dayTitle(int offset) => switch (offset) {
        0 => 'Today',
        1 => 'Tomorrow',
        _ => 'Day After',
      };

  String _shortDate(int offset) {
    final d = DateTime.now().add(Duration(days: offset));
    return '${d.day} ${_months[d.month - 1]}';
  }

  void _selectDay(int offset) {
    if (_dayOffset == offset) return;
    setState(() {
      _dayOffset = offset;
      _bookedSlots = [];
      final free = _allSlots.where((s) => !isConsultationSlotPast(s, offset)).toList();
      if (_slot == null || !free.contains(_slot)) {
        _slot = free.isNotEmpty ? free.first : null;
      }
    });
    _fetchBookedSlots();
  }

  void _selectDuration(int mins) {
    setState(() {
      _duration = mins;
      final price = mins == 45 ? AuthService.config.price45 : AuthService.config.price15;
      final bal = AuthService.currentUser.value?.walletBalance ?? 0.0;
      if (bal < price && _paymentMethod == 'wallet') {
        _paymentMethod = 'razorpay';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final price = _duration == 45 ? AuthService.config.price45 : AuthService.config.price15;
    final bal = AuthService.currentUser.value?.walletBalance ?? 0.0;
    final canWallet = bal >= price;
    final fullDayBlocked = _bookedSlots.contains('FULL_DAY');
    final astroName = (widget.astrologer['name'] ?? 'Astrologer').toString();
    final astroSpec = (widget.astrologer['specialty'] ?? widget.astrologer['designation'] ?? 'Vedic Astrology').toString();
    final astroImg = (widget.astrologer['image'] ?? '').toString();
    final rate = widget.astrologer['price_per_min'] ?? 15;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.60,
        maxChildSize: 0.95,
        builder: (_, ctrl) => Column(
          children: [
            // Sticky Header with Astrologer Info & Close Button
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 10, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(bottom: BorderSide(color: AzColors.borderLight)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 38,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AzColors.borderAccent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  Row(
                    children: [
                      ClipOval(
                        child: Image.network(
                          astroImg,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const CircleAvatar(
                            radius: 22,
                            backgroundColor: AzColors.surfaceWarm,
                            child: Icon(Icons.person, color: AzColors.saffron, size: 22),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Book with $astroName',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: AzColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$astroSpec • ₹$rate/min',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AzColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, color: AzColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Scrollable Aligned Form Body
            Expanded(
              child: Container(
                color: AzColors.bgCanvas,
                child: ListView(
                  controller: ctrl,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  children: [
                    // 1. Consultation Mode & Duration
                    _SectionCard(
                      step: '1',
                      title: 'Consultation Mode & Duration',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Choose Mode',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AzColors.textSecondary),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: List.generate(_modes.length, (i) {
                              final item = _modes[i];
                              final active = _mode == item.label;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(right: i < _modes.length - 1 ? 8 : 0),
                                  child: _SelectableTile(
                                    active: active,
                                    onTap: () => setState(() => _mode = item.label),
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          item.icon,
                                          size: 18,
                                          color: active ? Colors.white : AzColors.saffron,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: active ? Colors.white : AzColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Select Duration & Fee',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AzColors.textSecondary),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _DurationCard(
                                  minutes: 15,
                                  price: AuthService.config.price15,
                                  subtitle: 'Quick Clarity',
                                  active: _duration == 15,
                                  onTap: () => _selectDuration(15),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _DurationCard(
                                  minutes: 45,
                                  price: AuthService.config.price45,
                                  subtitle: 'Detailed Kundli',
                                  active: _duration == 45,
                                  onTap: () => _selectDuration(45),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2. Date & Time Slot
                    _SectionCard(
                      step: '2',
                      title: 'Date & Time Slot',
                      trailing: _slot != null && !fullDayBlocked
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: AzColors.surfaceWarm,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AzColors.borderAccent),
                              ),
                              child: Text(
                                '${_dayTitle(_dayOffset)} • $_slot',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AzColors.saffronDeep,
                                ),
                              ),
                            )
                          : null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: List.generate(3, (offset) {
                              final active = _dayOffset == offset;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(right: offset < 2 ? 8 : 0),
                                  child: _SelectableTile(
                                    active: active,
                                    onTap: () => _selectDay(offset),
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _dayTitle(offset),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: active ? Colors.white : AzColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _shortDate(offset),
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: active ? Colors.white70 : AzColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 12),
                          if (fullDayBlocked)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFFECACA)),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.event_busy_rounded, size: 18, color: Colors.redAccent),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'All slots are booked for this day. Please choose Tomorrow.',
                                      style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else ...[
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _allSlots.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                mainAxisExtent: 40,
                              ),
                              itemBuilder: (_, idx) {
                                final s = _allSlots[idx];
                                final taken = _bookedSlots.contains(s);
                                final past = isConsultationSlotPast(s, _dayOffset);
                                final unavailable = taken || past;
                                final active = _slot == s && !unavailable;
                                return GestureDetector(
                                  onTap: unavailable ? null : () => setState(() => _slot = s),
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: unavailable
                                          ? const Color(0xFFF1F5F9)
                                          : (active ? AzColors.surfaceWarm : Colors.white),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: unavailable
                                            ? const Color(0xFFE2E8F0)
                                            : (active ? AzColors.saffron : AzColors.borderLight),
                                        width: active ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Text(
                                      s,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        decoration: unavailable ? TextDecoration.lineThrough : null,
                                        color: unavailable
                                            ? AzColors.textMuted
                                            : (active ? AzColors.saffronDeep : AzColors.textPrimary),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            if (_dayOffset == 0 && _allSlots.every((s) => isConsultationSlotPast(s, 0))) ...[
                              const SizedBox(height: 8),
                              const Text(
                                "Today's slots have already passed. Please select Tomorrow.",
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AzColors.textMuted),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 3. Devotee & Birth Details
                    _SectionCard(
                      step: '3',
                      title: 'Devotee & Birth Details',
                      subtitle: 'Shared with Acharya to prepare your Kundli',
                      child: Column(
                        children: [
                          TextField(
                            controller: _nameCtrl,
                            decoration: azInputDecoration('Devotee Name', icon: Icons.person_outline),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: azInputDecoration('Mobile Number', icon: Icons.phone_android_rounded),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _dobCtrl,
                                  decoration: azInputDecoration(
                                    'Date of Birth',
                                    hint: 'YYYY-MM-DD',
                                    icon: Icons.cake_outlined,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _tobCtrl,
                                  decoration: azInputDecoration(
                                    'Birth Time',
                                    hint: 'e.g. 10:30 AM',
                                    icon: Icons.access_time_rounded,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _pobCtrl,
                            decoration: azInputDecoration('Birth Place (City)', icon: Icons.location_on_outlined),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 4. Payment Method
                    _SectionCard(
                      step: '4',
                      title: 'Payment Method',
                      child: Column(
                        children: [
                          _PaymentOptionTile(
                            selected: _paymentMethod == 'wallet',
                            enabled: canWallet,
                            icon: Icons.account_balance_wallet_outlined,
                            title: 'AstroZiva Wallet (₹${bal.toStringAsFixed(0)})',
                            subtitle: canWallet
                                ? 'Instant 1-tap confirmation'
                                : 'Needs ₹$price (use online payment below)',
                            onTap: canWallet ? () => setState(() => _paymentMethod = 'wallet') : null,
                          ),
                          const SizedBox(height: 8),
                          _PaymentOptionTile(
                            selected: _paymentMethod == 'razorpay',
                            enabled: true,
                            icon: Icons.payments_outlined,
                            title: 'Pay ₹$price Online',
                            subtitle: 'UPI / Card / NetBanking • Razorpay Secure',
                            onTap: () => setState(() => _paymentMethod = 'razorpay'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sticky Summary & Pay CTA Footer
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(top: BorderSide(color: AzColors.borderLight)),
                boxShadow: [
                  BoxShadow(
                    color: AzColors.saffron.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$_mode • $_duration mins',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AzColors.textMuted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '₹$price',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: AzColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${_dayTitle(_dayOffset)} • ${_slot ?? 'Pick a slot'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AzColors.saffron,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 6,
                      child: SaffronGlowButton(
                        icon: Icons.lock_rounded,
                        label: _submitting ? 'Processing...' : 'Confirm & Pay ₹$price →',
                        fontSize: 12.5,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        onTap: _submitting ? () {} : _confirmAndPay,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String step;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  const _SectionCard({
    required this.step,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AzColors.surfaceWarm,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  step,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AzColors.saffronDeep),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.only(left: 30),
              child: Text(
                subtitle!,
                style: const TextStyle(fontSize: 11.5, color: AzColors.textMuted),
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SelectableTile extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _SelectableTile({
    required this.active,
    required this.onTap,
    required this.padding,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Ink(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: active ? AzColors.saffron : Colors.white,
            border: Border.all(
              color: active ? AzColors.saffron : AzColors.borderLight,
              width: active ? 1.5 : 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _DurationCard extends StatelessWidget {
  final int minutes;
  final int price;
  final String subtitle;
  final bool active;
  final VoidCallback onTap;

  const _DurationCard({
    required this.minutes,
    required this.price,
    required this.subtitle,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: active ? AzColors.royalPlum : Colors.white,
            border: Border.all(
              color: active ? AzColors.royalPlum : AzColors.borderLight,
              width: active ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$minutes Mins',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: active ? Colors.white : AzColors.textPrimary,
                    ),
                  ),
                  Text(
                    '₹$price',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: active ? AzColors.amberGold : AzColors.saffronDeep,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white70 : AzColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  final bool selected;
  final bool enabled;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _PaymentOptionTile({
    required this.selected,
    required this.enabled,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.6,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: selected ? AzColors.surfaceWarm : Colors.white,
              border: Border.all(
                color: selected ? AzColors.saffron : AzColors.borderLight,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? AzColors.saffronDeep : AzColors.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AzColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: enabled && selected ? AzColors.emerald : AzColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  size: 20,
                  color: selected ? AzColors.saffron : AzColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
