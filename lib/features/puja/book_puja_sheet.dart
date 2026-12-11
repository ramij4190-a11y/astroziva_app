import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_data.dart';
import '../../core/auth_service.dart';
import '../../core/glass_ui.dart';
import '../auth/login_screen.dart';
import '../wallet/razorpay_checkout_screen.dart';

Future<void> showBookPujaSheet(
  BuildContext context, {
  required Map<String, dynamic> puja,
  Map<String, dynamic>? selectedPackage,
  List<Map<String, dynamic>>? initialChadhawas,
  List<Map<String, dynamic>>? availableChadhawas,
}) async {
  final ok = await ensureLoggedIn(context);
  if (!ok || !context.mounted) return;
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _SankalpCheckoutSheet(
      hasPuja: true,
      puja: puja,
      selectedPackage: selectedPackage,
      initialChadhawas: initialChadhawas ?? const [],
      availableChadhawas: availableChadhawas,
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
      hasPuja: false,
      puja: {
        'id': 0,
        'name': (chadhawa['title'] ?? 'Sacred Chadhawa').toString(),
        'temple_name': (chadhawa['temple_name'] ?? 'Consecrated Temple').toString(),
      },
      initialChadhawas: [chadhawa],
      availableChadhawas: [chadhawa],
    ),
  );
}

Future<void> showBookChadhawaCartSheet(
  BuildContext context, {
  required Map<String, dynamic> puja,
  required List<Map<String, dynamic>> items,
  List<Map<String, dynamic>>? availableChadhawas,
  Map<String, dynamic>? addedPujaPackage,
  bool includePuja = false,
}) async {
  if (items.isEmpty && !includePuja) return;
  final ok = await ensureLoggedIn(context);
  if (!ok || !context.mounted) return;
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => _SankalpCheckoutSheet(
      hasPuja: includePuja,
      puja: puja,
      selectedPackage: addedPujaPackage,
      initialChadhawas: items,
      availableChadhawas: availableChadhawas,
    ),
  );
}

class _SankalpCheckoutSheet extends StatefulWidget {
  final bool hasPuja;
  final Map<String, dynamic> puja;
  final Map<String, dynamic>? selectedPackage;
  final List<Map<String, dynamic>> initialChadhawas;
  final List<Map<String, dynamic>>? availableChadhawas;

  const _SankalpCheckoutSheet({
    required this.hasPuja,
    required this.puja,
    this.selectedPackage,
    this.initialChadhawas = const [],
    this.availableChadhawas,
  });

  @override
  State<_SankalpCheckoutSheet> createState() => _SankalpCheckoutSheetState();
}

class _SankalpCheckoutSheetState extends State<_SankalpCheckoutSheet> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _gotraCtrl = TextEditingController(text: 'Kashyap');
  final _familyCtrl = TextEditingController();
  final _houseCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();

  int _step = 1; // 1: Devotee Details, 2: Sacred Offerings & Payment
  bool? _needPrasad; // null = nothing pre-selected (mandatory Yes/No)
  bool _prasadError = false;
  bool _dontKnowGotra = false;

  late List<Map<String, dynamic>> _chadhawas;
  late Set<int> _selectedChadhawaIds;
  bool _loadingChadhawas = false;

  String _paymentMethod = 'razorpay';
  bool _submitting = false;

  int get _pujaId => (widget.puja['id'] as num?)?.toInt() ?? 0;
  bool get _prasadAvailable => widget.hasPuja && widget.puja['is_prasad_available'] == true;
  int get _prasadFee => _prasadAvailable ? ((widget.puja['prasad_delivery_fee'] ?? 0) as num).toInt() : 0;

  int get _pujaBasePrice {
    if (!widget.hasPuja) return 0;
    return ((widget.selectedPackage?['price'] ?? widget.puja['price'] ?? 351) as num).toInt();
  }

  List<Map<String, dynamic>> get _selectedChadhawas =>
      _chadhawas.where((c) => _selectedChadhawaIds.contains((c['id'] as num?)?.toInt() ?? 0)).toList();

  int get _chadhawasTotal =>
      _selectedChadhawas.fold<int>(0, (sum, c) => sum + ((c['price'] ?? 0) as num).toInt());

  int get _prasadCharge => (_prasadAvailable && _needPrasad == true) ? _prasadFee : 0;

  int get _grandTotal => _pujaBasePrice + _chadhawasTotal + _prasadCharge;

  @override
  void initState() {
    super.initState();
    _chadhawas = List<Map<String, dynamic>>.from(widget.availableChadhawas ?? widget.initialChadhawas);
    _selectedChadhawaIds = widget.initialChadhawas
        .map((c) => (c['id'] as num?)?.toInt() ?? 0)
        .where((id) => id > 0)
        .toSet();

    final u = AuthService.currentUser.value;
    if (u != null) {
      _nameCtrl.text = u.name;
      _phoneCtrl.text = u.phone;
      if (u.walletBalance >= _grandTotal && _grandTotal > 0) _paymentMethod = 'wallet';
    }

    if (widget.availableChadhawas == null && _pujaId > 0) {
      _fetchOfferings();
    }
  }

  Future<void> _fetchOfferings() async {
    setState(() => _loadingChadhawas = true);
    try {
      final list = await SyncRepository.fetchPujaChadhawas(_pujaId);
      if (mounted && list.isNotEmpty) {
        setState(() {
          _chadhawas = list;
        });
      }
    } catch (_) {
      // keep initial list
    } finally {
      if (mounted) setState(() => _loadingChadhawas = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _gotraCtrl.dispose();
    _familyCtrl.dispose();
    _houseCtrl.dispose();
    _cityCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  bool _validateStep1() {
    final cleanPhone = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 10-digit WhatsApp mobile number.')),
      );
      return false;
    }
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter Primary Devotee Full Name for Sankalp.')),
      );
      return false;
    }
    if (_prasadAvailable && _needPrasad == null) {
      setState(() => _prasadError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Yes or No for "Prasad Delivery?".')),
      );
      return false;
    }
    return true;
  }

  void _goToStep(int step) {
    if (step == 2 && !_validateStep1()) return;
    setState(() {
      _step = step;
      final bal = AuthService.currentUser.value?.walletBalance ?? 0.0;
      _paymentMethod = bal >= _grandTotal && _grandTotal > 0 ? 'wallet' : 'razorpay';
    });
  }

  Future<void> _submit() async {
    if (!_validateStep1()) {
      setState(() => _step = 1);
      return;
    }
    if (!widget.hasPuja && _selectedChadhawaIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one Puja or Chadhawa offering.')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final cleanPhone = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
      final gotra = _gotraCtrl.text.trim().isEmpty ? 'Kashyap' : _gotraCtrl.text.trim();
      final parts = [
        _houseCtrl.text.trim(),
        _cityCtrl.text.trim(),
        _pinCtrl.text.trim().isNotEmpty ? 'PIN: ${_pinCtrl.text.trim()}' : '',
      ].where((e) => e.isNotEmpty).toList();
      final shippingAddress = (_needPrasad == true)
          ? parts.join(', ')
          : 'Digital Seva (No Physical Prasad Shipment)';

      final serviceType = widget.hasPuja ? 'puja' : 'chadhawa';
      final payload = <String, dynamic>{
        'service_type': serviceType,
        'payment_method': _paymentMethod,
        'name': _nameCtrl.text.trim(),
        'phone': cleanPhone.length > 10 ? cleanPhone.substring(cleanPhone.length - 10) : cleanPhone,
        'gotra': gotra,
        'chadhawa_ids': _selectedChadhawaIds.toList(),
      };

      if (widget.hasPuja) {
        payload['puja_id'] = _pujaId;
        if (widget.selectedPackage?['id'] != null) {
          payload['package_id'] = (widget.selectedPackage!['id'] as num).toInt();
        }
        payload['family_members'] = _familyCtrl.text.trim();
        payload['include_prasad'] = _needPrasad == true;
        payload['shipping_address'] = shippingAddress;
      } else {
        payload['chadhawa_id'] = _selectedChadhawaIds.first;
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
            title: widget.hasPuja ? 'AstroZiva Puja' : 'AstroZiva Chadhawa',
            description: (widget.puja['name'] ?? 'Sacred Seva').toString(),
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
          'service_type': serviceType,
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
          'Your ${widget.puja['name'] ?? 'Sacred Seva'} booking is confirmed.\n\nOrder ID: $orderId\nGotra: ${_gotraCtrl.text.trim().isEmpty ? 'Kashyap' : _gotraCtrl.text.trim()}\nTrack anytime in Wallet & Orders.',
          style: const TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done', style: TextStyle(color: AzColors.saffron, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pkgName = (widget.selectedPackage?['name'] ?? 'Standard Sankalp Seva').toString();
    final selectedCount = _selectedChadhawaIds.length;
    final headerSummary = widget.hasPuja
        ? (selectedCount > 0 ? '$pkgName + $selectedCount Chadhawa' : pkgName)
        : '$selectedCount Chadhawa ${selectedCount == 1 ? 'Offering' : 'Offerings'}';

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.60,
        maxChildSize: 0.95,
        builder: (_, ctrl) => Column(
          children: [
            // Modal Top Header + Step Indicator (matching website 1. Devotee Details > 2. Sacred Offerings)
            Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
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
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AzColors.borderAccent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              _step == 1 ? 'Devotee & Location Details' : 'Sacred Offerings & Payment',
                              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () => _goToStep(1),
                                  child: Text(
                                    '1. Devotee Details',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: _step == 1 ? FontWeight.w800 : FontWeight.w600,
                                      color: _step == 1 ? AzColors.saffron : AzColors.textMuted,
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Text('›', style: TextStyle(color: AzColors.textMuted, fontWeight: FontWeight.w700)),
                                ),
                                GestureDetector(
                                  onTap: () => _goToStep(2),
                                  child: Text(
                                    '2. Sacred Offerings',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: _step == 2 ? FontWeight.w800 : FontWeight.w600,
                                      color: _step == 2 ? AzColors.saffron : AzColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, color: AzColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Scrollable Body
            Expanded(
              child: Container(
                color: AzColors.bgCanvas,
                child: ListView(
                  controller: ctrl,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  children: _step == 1
                      ? _buildStep1(headerSummary)
                      : _buildStep2(headerSummary),
                ),
              ),
            ),

            // Sticky Modal Footer
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(top: BorderSide(color: AzColors.borderLight)),
                boxShadow: [
                  BoxShadow(color: AzColors.saffron.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, -4)),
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
                          const Text('Total Offering (Incl. GST)', style: TextStyle(fontSize: 10.5, color: AzColors.textMuted, fontWeight: FontWeight.w600)),
                          Text('₹$_grandTotal', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AzColors.textPrimary)),
                          Text(
                            headerSummary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AzColors.saffron),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (_step == 2) ...[
                      OutlinedButton(
                        onPressed: () => setState(() => _step = 1),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AzColors.textPrimary,
                          side: const BorderSide(color: AzColors.borderAccent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        ),
                        child: const Text('← Back', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      flex: 6,
                      child: SaffronGlowButton(
                        label: _step == 1
                            ? 'Continue to Sacred Offerings →'
                            : (_submitting ? 'Processing...' : 'Confirm & Pay ₹$_grandTotal →'),
                        fontSize: 12.5,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        onTap: _step == 1
                            ? () => _goToStep(2)
                            : (_submitting ? () {} : _submit),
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

  List<Widget> _buildStep1(String headerSummary) {
    return [
      // Selected Seva Banner
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: AzColors.surfaceWarm,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AzColors.borderAccent),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: AzColors.brandGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.temple_hindu_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (widget.puja['name'] ?? 'Sacred Seva').toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AzColors.textPrimary),
                  ),
                  Text(
                    headerSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.saffron),
                  ),
                ],
              ),
            ),
            Text('₹$_grandTotal', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AzColors.saffron)),
          ],
        ),
      ),
      const SizedBox(height: 14),

      TextField(
        controller: _phoneCtrl,
        keyboardType: TextInputType.phone,
        decoration: azInputDecoration('10-Digit WhatsApp Mobile Number *', prefixText: '+91 ', icon: Icons.phone_android_rounded),
      ),
      const SizedBox(height: 12),

      TextField(
        controller: _nameCtrl,
        decoration: azInputDecoration('Your Full Name (Primary Devotee) *', hint: 'e.g. Ramesh Chandra Sharma', icon: Icons.person_outline),
      ),
      const SizedBox(height: 12),

      TextField(
        controller: _gotraCtrl,
        onChanged: (v) {
          if (_dontKnowGotra && v.trim().toLowerCase() != 'kashyap') {
            setState(() => _dontKnowGotra = false);
          }
        },
        decoration: azInputDecoration('Ancestral Gotra (Optional)', icon: Icons.auto_awesome),
      ),
      const SizedBox(height: 8),

      // Quick Gotra Chips matching website
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          ...['Kashyap', 'Bharadwaj', 'Vashistha'].map((g) {
            final selected = _gotraCtrl.text.trim().toLowerCase() == g.toLowerCase();
            return GestureDetector(
              onTap: () => setState(() {
                _gotraCtrl.text = g;
                _dontKnowGotra = false;
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: selected ? AzColors.saffron : Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: selected ? AzColors.saffron : AzColors.borderAccent),
                ),
                child: Text(
                  g == 'Kashyap' ? (selected ? '✓ Kashyap (Universal)' : 'Kashyap (Universal)') : g,
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: selected ? Colors.white : AzColors.textPrimary),
                ),
              ),
            );
          }),
          GestureDetector(
            onTap: () => setState(() {
              _gotraCtrl.text = 'Kashyap';
              _dontKnowGotra = true;
            }),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: _dontKnowGotra ? AzColors.surfaceWarm : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AzColors.saffron),
              ),
              child: const Text(
                "Don't know Gotra?",
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.saffron),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      const Row(
        children: [
          Icon(Icons.check_circle_rounded, size: 13, color: AzColors.emerald),
          SizedBox(width: 5),
          Expanded(
            child: Text(
              'Maharishi Kashyap (Universal Gotra) is invoked if Gotra is unknown.',
              style: TextStyle(fontSize: 11, color: AzColors.textMuted),
            ),
          ),
        ],
      ),

      // Mandatory Need Prasad? * (No Pre-Selection)
      if (_prasadAvailable) ...[
        const SizedBox(height: 16),
        Row(
          children: [
            const Text('Prasad Delivery?', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
            const Text(' *', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFFDC2626))),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _prasadFee > 0 ? AzColors.surfaceWarm : const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _prasadFee > 0 ? AzColors.borderAccent : const Color(0xFFBBF7D0)),
              ),
              child: Text(
                _prasadFee > 0 ? '+₹$_prasadFee (Prasad + Delivery Charge)' : 'FREE Delivery',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: _prasadFee > 0 ? AzColors.saffronDeep : AzColors.emerald,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: 200,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _prasadError ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB), width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _needPrasad = true;
                    _prasadError = false;
                  }),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _needPrasad == true ? AzColors.emerald : Colors.white,
                      borderRadius: const BorderRadius.horizontal(left: Radius.circular(8)),
                    ),
                    child: Text(
                      'Yes',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: _needPrasad == true ? Colors.white : AzColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              Container(width: 1.5, color: const Color(0xFFD1D5DB)),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    _needPrasad = false;
                    _prasadError = false;
                  }),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _needPrasad == false ? const Color(0xFFEF4444) : Colors.white,
                      borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
                    ),
                    child: Text(
                      'No',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: _needPrasad == false ? Colors.white : AzColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_prasadError)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Please select Yes or No for Prasad Delivery.',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFFDC2626)),
            ),
          ),
        if (_needPrasad == false)
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AzColors.borderLight),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 16, color: AzColors.textMuted),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Digital Seva Selected: Sacred Sankalp recitation & personalized video proof on WhatsApp only.',
                    style: TextStyle(fontSize: 11.5, color: AzColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        if (_needPrasad == true) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _houseCtrl,
            decoration: azInputDecoration('Delivery Address (Optional - House/Street/Area)', hint: 'House/Flat No., Road/Street, Landmark', icon: Icons.home_outlined),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _cityCtrl,
                  decoration: azInputDecoration('City / Town', hint: 'e.g. Varanasi', icon: Icons.location_city_outlined),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _pinCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: azInputDecoration('PIN Code', hint: '6-digit').copyWith(counterText: ''),
                ),
              ),
            ],
          ),
        ],
      ],
    ];
  }

  List<Widget> _buildStep2(String headerSummary) {
    final bal = AuthService.currentUser.value?.walletBalance ?? 0.0;
    final canWallet = bal >= _grandTotal && _grandTotal > 0;

    return [
      if (_loadingChadhawas)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (_chadhawas.isNotEmpty) ...[
        const SectionHeader(
          title: 'Add Sacred Chadhawa Offerings',
          subtitle: 'Optional offerings performed alongside your Sankalp',
        ),
        ..._chadhawas.map((c) {
          final cid = (c['id'] as num?)?.toInt() ?? 0;
          final price = ((c['price'] ?? 0) as num).toInt();
          final added = _selectedChadhawaIds.contains(cid);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              borderRadius: 16,
              tint: added ? AzColors.surfaceWarm : Colors.white,
              borderColor: added ? AzColors.saffron : AzColors.borderLight,
              padding: const EdgeInsets.all(10),
              onTap: () => setState(() {
                if (added) {
                  _selectedChadhawaIds.remove(cid);
                } else {
                  _selectedChadhawaIds.add(cid);
                }
              }),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      (c['image'] ?? '').toString(),
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 48,
                        height: 48,
                        color: AzColors.surfaceWarm,
                        child: const Icon(Icons.local_florist, color: AzColors.saffron, size: 22),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (c['title'] ?? 'Sacred Chadhawa').toString(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AzColors.textPrimary),
                        ),
                        Text('₹$price', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AzColors.saffron)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: added ? AzColors.saffron : AzColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AzColors.saffron),
                    ),
                    child: Text(
                      added ? 'Added ✓' : '+ Add',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: added ? Colors.white : AzColors.saffron),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
      ],

      TextField(
        controller: _familyCtrl,
        decoration: azInputDecoration(
          widget.hasPuja ? 'Additional Family Members (Optional)' : 'Sankalp Wish / Prayer (Optional)',
          icon: Icons.groups_outlined,
        ),
      ),
      const SizedBox(height: 14),

      // Offering Breakdown Summary
      GlassCard(
        borderRadius: 16,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sankalp & Offering Summary', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
            const SizedBox(height: 8),
            if (widget.hasPuja)
              _summaryRow(
                '${widget.puja['name'] ?? 'Puja'} (${widget.selectedPackage?['name'] ?? 'Seva'})',
                '₹$_pujaBasePrice',
              ),
            if (_selectedChadhawas.isNotEmpty)
              _summaryRow(
                'Chadhawa Offerings (${_selectedChadhawas.length})',
                '+₹$_chadhawasTotal',
              ),
            if (_prasadCharge > 0)
              _summaryRow('Prasad + Delivery Charge', '+₹$_prasadCharge'),
            const Divider(height: 16, color: AzColors.borderLight),
            _summaryRow('Total Offering (Incl. GST)', '₹$_grandTotal', bold: true),
          ],
        ),
      ),
      const SizedBox(height: 14),

      const Text('Payment Method', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AzColors.textSecondary)),
      RadioListTile<String>(
        contentPadding: EdgeInsets.zero,
        value: 'wallet',
        groupValue: _paymentMethod,
        activeColor: AzColors.saffron,
        title: Text('AstroZiva Wallet (₹${bal.toStringAsFixed(0)})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        subtitle: canWallet
            ? const Text('Instant 1-tap Sankalp', style: TextStyle(fontSize: 11, color: AzColors.emerald))
            : Text('Needs ₹$_grandTotal', style: const TextStyle(fontSize: 11, color: AzColors.textMuted)),
        onChanged: canWallet ? (v) => setState(() => _paymentMethod = v!) : null,
      ),
      RadioListTile<String>(
        contentPadding: EdgeInsets.zero,
        value: 'razorpay',
        groupValue: _paymentMethod,
        activeColor: AzColors.saffron,
        title: Text('Pay ₹$_grandTotal Online (UPI / Card / NetBanking)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        onChanged: (v) => setState(() => _paymentMethod = v!),
      ),
    ];
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: bold ? 13.5 : 12,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: bold ? AzColors.textPrimary : AzColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 15 : 12.5,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
              color: bold ? AzColors.saffron : AzColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
