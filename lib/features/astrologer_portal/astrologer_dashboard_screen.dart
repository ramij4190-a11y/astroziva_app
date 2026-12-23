import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/astrologer_service.dart';
import '../../core/glass_ui.dart';
import 'astrologer_chat_screen.dart';
import 'astrologer_client_history_screen.dart';
import 'astrologer_earnings_screen.dart';
import 'astrologer_kundli_screen.dart';
import 'astrologer_login_screen.dart';

class AstrologerDashboardScreen extends StatefulWidget {
  const AstrologerDashboardScreen({super.key});

  @override
  State<AstrologerDashboardScreen> createState() => _AstrologerDashboardScreenState();
}

class _AstrologerDashboardScreenState extends State<AstrologerDashboardScreen> {
  late Future<Map<String, dynamic>> _future;
  int _tab = 0; // 0: Bookings, 1: Questions, 2: Chats, 3: Payouts & Slots
  String _dateFilter = 'today'; // 'today' | 'upcoming' | 'completed' | 'all'
  String _orderSearch = '';
  String _chatDateFilter = 'all'; // 'all' | 'today' | '7d' | 'YYYY-MM-DD'
  String _chatSearch = '';
  bool _togglingOnline = false;
  String? _selectedOnlineDate;
  Map<String, dynamic>? _customOnlineData;
  bool _loadingOnlineDate = false;

  @override
  void initState() {
    super.initState();
    _future = AstrologerService.fetchDashboard();
  }

  void _reload() {
    setState(() {
      _future = AstrologerService.fetchDashboard();
    });
  }

  Future<void> _pickOnlineDate() async {
    final now = DateTime.now();
    final initial = _selectedOnlineDate != null ? (DateTime.tryParse(_selectedOnlineDate!) ?? now) : now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(2025, 1, 1),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    final dateStr = '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    setState(() {
      _selectedOnlineDate = dateStr;
      _loadingOnlineDate = true;
    });
    try {
      final res = await AstrologerService.fetchOnlineTime(dateStr);
      if (!mounted) return;
      setState(() {
        _customOnlineData = res;
        _loadingOnlineDate = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingOnlineDate = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ApiClient.formatError(e))),
      );
    }
  }

  Future<void> _toggleOnline(bool val) async {
    setState(() => _togglingOnline = true);
    try {
      await AstrologerService.toggleOnline(val);
      _reload();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ApiClient.formatError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _togglingOnline = false);
    }
  }

  Future<void> _openConsultationSheet(Map<String, dynamic> ord) async {
    String status = (ord['consultation_status'] ?? 'SCHEDULED').toString().toUpperCase();
    if (status != 'COMPLETED') status = 'COMPLETED';
    final notesCtrl = TextEditingController(text: (ord['astrologer_notes'] ?? '').toString());
    bool saving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Consultation #${ord['order_id']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  'Client: ${ord['first_name'] ?? ''} (${ord['whatsapp'] ?? ''})\nDOB: ${ord['dob'] ?? '-'} • TOB: ${ord['tob'] ?? '-'} • POB: ${ord['pob'] ?? '-'}',
                  style: const TextStyle(fontSize: 12.5, color: AzColors.textSecondary, height: 1.45),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: InputDecoration(
                    labelText: 'Consultation Status',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'SCHEDULED', child: Text('Scheduled')),
                    DropdownMenuItem(value: 'COMPLETED', child: Text('Completed (Credit Commission)')),
                  ],
                  onChanged: (v) => setModal(() => status = v ?? 'COMPLETED'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Astrologer Notes / Remedies',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 16),
                SaffronGlowButton(
                  label: saving ? 'Saving...' : 'Save Consultation Update',
                  onTap: saving
                      ? () {}
                      : () async {
                          setModal(() => saving = true);
                          try {
                            final res = await AstrologerService.updateConsultation(
                              orderId: (ord['order_id'] ?? ord['id']).toString(),
                              status: status,
                              notes: notesCtrl.text.trim(),
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text((res['message'] ?? 'Updated!').toString())),
                              );
                              _reload();
                            }
                          } catch (e) {
                            setModal(() => saving = false);
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text(ApiClient.formatError(e))),
                              );
                            }
                          }
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    notesCtrl.dispose();
  }

  Future<void> _openAnswerQuestionSheet(Map<String, dynamic> q) async {
    final ansCtrl = TextEditingController();
    bool saving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Answer Question #${q['id']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                const SizedBox(height: 6),
                Text(
                  'Client: ${q['name'] ?? ''} • DOB: ${q['dob_date'] ?? '-'} ${q['dob_time'] ?? ''} • ${q['place_of_birth'] ?? ''}',
                  style: const TextStyle(fontSize: 12, color: AzColors.textSecondary),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(12)),
                  child: Text((q['question_text'] ?? '').toString(), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AzColors.textPrimary)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ansCtrl,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: 'Write your detailed Vedic answer & remedies',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 14),
                SaffronGlowButton(
                  label: saving ? 'Submitting...' : 'Submit Answer & Credit Commission',
                  onTap: saving
                      ? () {}
                      : () async {
                          if (ansCtrl.text.trim().isEmpty) return;
                          setModal(() => saving = true);
                          try {
                            final res = await AstrologerService.answerQuestion(
                              questionId: (q['id'] as num).toInt(),
                              answerText: ansCtrl.text.trim(),
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text((res['message'] ?? 'Answer submitted!').toString())),
                              );
                              _reload();
                            }
                          } catch (e) {
                            setModal(() => saving = false);
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text(ApiClient.formatError(e))),
                              );
                            }
                          }
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    ansCtrl.dispose();
  }

  Future<void> _openPayoutSheet(Map<String, dynamic> astro, Map<String, dynamic> stats) async {
    final amtCtrl = TextEditingController();
    final panCtrl = TextEditingController(text: (astro['pan_number'] ?? '').toString());
    final upiCtrl = TextEditingController(text: (astro['upi_id'] ?? '').toString());
    final bankCtrl = TextEditingController(text: (astro['bank_name'] ?? '').toString());
    final accCtrl = TextEditingController(text: (astro['account_number'] ?? '').toString());
    final ifscCtrl = TextEditingController(text: (astro['ifsc_code'] ?? '').toString());
    bool submitting = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Request Payout (Avail: ₹${stats['wallet_balance'] ?? 0})', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Min: ₹${stats['min_payout_amount'] ?? 500} • TDS: ${stats['tds_percentage'] ?? 10}%', style: const TextStyle(fontSize: 12, color: AzColors.textSecondary)),
                const SizedBox(height: 12),
                TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (₹)', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: panCtrl, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'PAN Number (Mandatory)', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: upiCtrl, decoration: const InputDecoration(labelText: 'UPI ID (or fill Bank below)', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: bankCtrl, decoration: const InputDecoration(labelText: 'Bank Name (Optional if UPI)', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: accCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Account Number', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: ifscCtrl, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'IFSC Code', border: OutlineInputBorder())),
                const SizedBox(height: 14),
                SaffronGlowButton(
                  label: submitting ? 'Submitting...' : 'Submit Payout Request',
                  onTap: submitting
                      ? () {}
                      : () async {
                          final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                          setModal(() => submitting = true);
                          try {
                            final res = await AstrologerService.requestPayout(
                              amount: amt,
                              panNumber: panCtrl.text.trim(),
                              upiId: upiCtrl.text.trim(),
                              bankName: bankCtrl.text.trim(),
                              accountNumber: accCtrl.text.trim(),
                              ifscCode: ifscCtrl.text.trim(),
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text((res['message'] ?? 'Payout submitted!').toString())),
                              );
                              _reload();
                            }
                          } catch (e) {
                            setModal(() => submitting = false);
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text(ApiClient.formatError(e))),
                              );
                            }
                          }
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSlotsSheet(String currentSlots) async {
    final ctrl = TextEditingController(text: currentSlots);
    bool saving = false;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Preferred Time Slots', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text('Comma-separated slots (e.g. 11 AM, 12 PM, 3 PM, 5 PM)', style: TextStyle(fontSize: 12, color: AzColors.textSecondary)),
              const SizedBox(height: 12),
              TextField(controller: ctrl, maxLines: 2, decoration: const InputDecoration(border: OutlineInputBorder())),
              const SizedBox(height: 14),
              SaffronGlowButton(
                label: saving ? 'Saving...' : 'Save Time Slots',
                onTap: saving
                    ? () {}
                    : () async {
                        setModal(() => saving = true);
                        try {
                          await AstrologerService.saveSlots(ctrl.text.trim());
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          if (mounted) _reload();
                        } catch (e) {
                          setModal(() => saving = false);
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
    ctrl.dispose();
  }

  Future<void> _openCustomKundliSheet() async {
    final nameCtrl = TextEditingController();
    final dobCtrl = TextEditingController();
    final tobCtrl = TextEditingController();
    final pobCtrl = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Generate Custom Kundli', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text('Full D1, D9, Bhava Chalit, D10, D24, Dasha & Gochar', style: TextStyle(fontSize: 12, color: AzColors.textSecondary)),
              const SizedBox(height: 12),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Client Name', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: dobCtrl, decoration: const InputDecoration(labelText: 'Date of Birth (YYYY-MM-DD or DD/MM/YYYY)', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: tobCtrl, decoration: const InputDecoration(labelText: 'Time of Birth (e.g. 09:30 AM)', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: pobCtrl, decoration: const InputDecoration(labelText: 'Place of Birth (e.g. Kolkata, India)', border: OutlineInputBorder())),
              const SizedBox(height: 14),
              SaffronGlowButton(
                label: 'Open Full Website Kundli  →',
                onTap: () {
                  final dob = dobCtrl.text.trim();
                  final tob = tobCtrl.text.trim();
                  final pob = pobCtrl.text.trim();
                  if (dob.isEmpty || tob.isEmpty || pob.isEmpty) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('Please enter DOB, Time, and Place of birth.')),
                    );
                    return;
                  }
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AstrologerKundliScreen(
                        clientName: nameCtrl.text.trim().isNotEmpty ? nameCtrl.text.trim() : 'Custom Client',
                        customDob: dob,
                        customTob: tob,
                        customPob: pob,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    dobCtrl.dispose();
    tobCtrl.dispose();
    pobCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LightAmbientBackground(
      child: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Scaffold(
              backgroundColor: Colors.transparent,
              appBar: buildAzHeader(showBack: true, subtitle: '• Astrologer Panel'),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(ApiClient.formatError(snap.error!), textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      SaffronGlowButton(
                        label: 'Sign In Again',
                        onTap: () async {
                          await AstrologerService.logout();
                          if (context.mounted) {
                            Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AstrologerLoginScreen()));
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final data = snap.data ?? {};
          final astro = (data['astrologer'] as Map<String, dynamic>?) ?? AstrologerService.currentAstro.value ?? {};
          final stats = (data['stats'] as Map<String, dynamic>?) ?? {};
          final onlineTracking = (data['online_tracking'] as Map<String, dynamic>?) ?? {};
          final orders = (data['orders'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
          final questions = (data['questions'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
          final chats = (data['chats'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
          final payouts = (data['payouts'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
          final txs = (data['wallet_transactions'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
          final dailyEarnings = (data['daily_earnings'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];

          final isOnline = astro['is_online'] == true;
          final filteredOrders = orders.where((o) {
            final matchSearch = _orderSearch.isEmpty ||
                '${o['first_name'] ?? ''} ${o['order_id'] ?? ''} ${o['consultation_mode'] ?? ''} ${o['whatsapp'] ?? ''}'
                    .toLowerCase()
                    .contains(_orderSearch);
            if (!matchSearch) return false;
            if (_dateFilter == 'today') return o['is_today'] == true;
            if (_dateFilter == 'upcoming') return o['is_upcoming'] == true;
            if (_dateFilter == 'completed') {
              return (o['consultation_status'] ?? '').toString().toUpperCase() == 'COMPLETED';
            }
            return true;
          }).toList();
          final now = DateTime.now();
          final sevenDaysAgo = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
          final filteredChats = chats.where((c) {
            final matchSearch = _chatSearch.isEmpty ||
                '${c['user_name'] ?? ''} ${c['status'] ?? ''} ${c['date_label'] ?? ''}'
                    .toLowerCase()
                    .contains(_chatSearch);
            if (!matchSearch) return false;
            if (_chatDateFilter == 'today') return c['is_today'] == true;
            if (_chatDateFilter == '7d') {
              final dt = DateTime.tryParse((c['date_norm'] ?? '').toString());
              return dt != null && !dt.isBefore(sevenDaysAgo);
            }
            if (_chatDateFilter != 'all') {
              return (c['date_norm'] ?? '').toString() == _chatDateFilter;
            }
            return true;
          }).toList();
          final pendingQ = (stats['pending_questions'] as num?)?.toInt() ?? 0;
          final activeC = (stats['active_chats'] as num?)?.toInt() ?? 0;

          return Scaffold(
            backgroundColor: Colors.transparent,
            appBar: buildAzHeader(
              showBack: true,
              subtitle: '• Astrologer Portal',
              actions: [
                IconButton(
                  tooltip: 'Free Kundli',
                  icon: const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFDE047)),
                  onPressed: _openCustomKundliSheet,
                ),
                IconButton(tooltip: 'Refresh', icon: const Icon(Icons.refresh_rounded, color: Colors.white), onPressed: _reload),
                IconButton(
                  tooltip: 'Sign Out',
                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                  onPressed: () async {
                    await AstrologerService.logout();
                    if (context.mounted) {
                      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AstrologerLoginScreen()));
                    }
                  },
                ),
              ],
            ),
            body: snap.connectionState == ConnectionState.waiting && snap.data == null
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      // Clean Unified Status & Earnings Header Card
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                        child: GlassCard(
                          borderRadius: 20,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: AzColors.surfaceWarm,
                                    backgroundImage: (astro['image'] ?? '').toString().isNotEmpty
                                        ? NetworkImage(astro['image'].toString())
                                        : null,
                                    child: (astro['image'] ?? '').toString().isEmpty
                                        ? const Icon(Icons.person_rounded, color: AzColors.saffron, size: 26)
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (astro['name'] ?? 'Astrologer').toString(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                                        ),
                                        const SizedBox(height: 3),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.circle,
                                              size: 9,
                                              color: isOnline ? AzColors.emerald : AzColors.textMuted,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              isOnline ? 'Online for Clients' : 'Offline • Tap to go Live',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: isOnline ? AzColors.emerald : AzColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch(
                                    value: isOnline,
                                    activeThumbColor: AzColors.emerald,
                                    onChanged: _togglingOnline ? null : _toggleOnline,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Divider(height: 1, color: AzColors.borderLight),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  _kpiBox(
                                    'Today',
                                    '₹${stats['today_total'] ?? 0}',
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => AstrologerEarningsScreen(
                                          stats: stats,
                                          dailyEarnings: dailyEarnings,
                                          transactions: txs,
                                          payouts: payouts,
                                          onRequestPayout: () => _openPayoutSheet(astro, stats),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _kpiDivider(),
                                  _kpiBox(
                                    'Wallet',
                                    '₹${stats['wallet_balance'] ?? 0}',
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => AstrologerEarningsScreen(
                                          stats: stats,
                                          dailyEarnings: dailyEarnings,
                                          transactions: txs,
                                          payouts: payouts,
                                          onRequestPayout: () => _openPayoutSheet(astro, stats),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _kpiDivider(),
                                  _kpiBox(
                                    'Lifetime',
                                    '₹${stats['lifetime_earnings'] ?? 0}',
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => AstrologerEarningsScreen(
                                          stats: stats,
                                          dailyEarnings: dailyEarnings,
                                          transactions: txs,
                                          payouts: payouts,
                                          onRequestPayout: () => _openPayoutSheet(astro, stats),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Divider(height: 1, color: AzColors.borderLight),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Today: ${onlineTracking['today_formatted'] ?? '0m'}',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AzColors.textPrimary),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Yesterday: ${onlineTracking['yesterday_formatted'] ?? '0m'}',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AzColors.textSecondary),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: _loadingOnlineDate ? null : _pickOnlineDate,
                                    borderRadius: BorderRadius.circular(999),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: AzColors.surfaceWarm,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(color: AzColors.borderAccent),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.calendar_today_rounded, size: 12, color: AzColors.saffronDeep),
                                          const SizedBox(width: 5),
                                          Text(
                                            _loadingOnlineDate
                                                ? '...'
                                                : (_customOnlineData != null
                                                    ? '${_customOnlineData!['date'].toString().substring(5)}: ${_customOnlineData!['online_formatted'] ?? '0m'}'
                                                    : 'Any Date'),
                                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AzColors.saffronDeep),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Tab Content
                      Expanded(
                        child: IndexedStack(
                          index: _tab,
                          children: [
                            // Tab 0: Consultations
                            ListView(
                              padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
                              children: [
                                GlassCard(
                                  borderRadius: 14,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                                  child: TextField(
                                    onChanged: (v) => setState(() => _orderSearch = v.toLowerCase().trim()),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      prefixIcon: Icon(Icons.search_rounded, color: AzColors.saffron, size: 20),
                                      hintText: 'Search client name, order ID or phone...',
                                      hintStyle: TextStyle(fontSize: 13.5, color: AzColors.textMuted),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: const [
                                      ('today', 'Today'),
                                      ('upcoming', 'Upcoming'),
                                      ('completed', 'Completed'),
                                      ('all', 'All'),
                                    ].map((item) {
                                      final f = item.$1;
                                      final label = item.$2;
                                      final act = _dateFilter == f;
                                      return Padding(
                                        padding: const EdgeInsets.only(right: 8),
                                        child: ChoiceChip(
                                          label: Text(
                                            label,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                              color: act ? Colors.white : AzColors.textPrimary,
                                            ),
                                          ),
                                          selected: act,
                                          selectedColor: AzColors.saffron,
                                          onSelected: (_) => setState(() => _dateFilter = f),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (filteredOrders.isEmpty)
                                  const GlassCard(
                                    borderRadius: 18,
                                    padding: EdgeInsets.all(24),
                                    child: Center(
                                      child: Text(
                                        'No consultations in this filter.',
                                        style: TextStyle(fontSize: 14, color: AzColors.textSecondary, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  )
                                else
                                  ...filteredOrders.map((o) {
                                    final done = (o['consultation_status'] ?? '').toString().toUpperCase() == 'COMPLETED';
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: GlassCard(
                                        borderRadius: 18,
                                        padding: const EdgeInsets.all(14),
                                        onTap: () => _openConsultationSheet(o),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    '${o['first_name'] ?? 'Client'} (#${o['order_id'] ?? ''})',
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: AzColors.textPrimary),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: done ? const Color(0xFFDCFCE7) : AzColors.surfaceWarm,
                                                    borderRadius: BorderRadius.circular(999),
                                                  ),
                                                  child: Text(
                                                    done ? 'Completed' : 'Scheduled',
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight: FontWeight.w800,
                                                      color: done ? AzColors.emerald : AzColors.saffronDeep,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              '${o['consultation_mode'] ?? 'Chat'} (${o['duration_minutes'] ?? 15} min) • ${o['preferred_date'] ?? ''} ${o['preferred_slot'] ?? ''}',
                                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AzColors.textPrimary),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              'DOB: ${o['dob'] ?? '-'} • TOB: ${o['tob'] ?? '-'} • POB: ${o['pob'] ?? '-'}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 12.5, color: AzColors.textSecondary),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Phone: ${o['whatsapp'] ?? ''} • Paid: ₹${o['amount_paid'] ?? 0}',
                                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AzColors.textSecondary),
                                            ),
                                            const SizedBox(height: 10),
                                            Row(
                                              children: [
                                                OutlinedButton.icon(
                                                  icon: const Icon(Icons.auto_awesome_rounded, size: 14, color: AzColors.saffron),
                                                  label: const Text('Kundli', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AzColors.saffron)),
                                                  style: OutlinedButton.styleFrom(
                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                    side: const BorderSide(color: AzColors.saffron),
                                                    visualDensity: VisualDensity.compact,
                                                  ),
                                                  onPressed: () => Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (_) => AstrologerKundliScreen(
                                                        clientName: (o['first_name'] ?? 'Client').toString(),
                                                        orderId: (o['order_id'] ?? o['id']).toString(),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                OutlinedButton.icon(
                                                  icon: const Icon(Icons.history_rounded, size: 14, color: AzColors.royalPlum),
                                                  label: const Text('History', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AzColors.royalPlum)),
                                                  style: OutlinedButton.styleFrom(
                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                    side: const BorderSide(color: AzColors.royalPlum),
                                                    visualDensity: VisualDensity.compact,
                                                  ),
                                                  onPressed: () => Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (_) => AstrologerClientHistoryScreen(
                                                        clientName: (o['first_name'] ?? 'Client').toString(),
                                                        orderId: (o['order_id'] ?? o['id']).toString(),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const Spacer(),
                                                const Text('Update ›', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AzColors.saffron)),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                              ],
                            ),

                            // Tab 1: Ask Pandit Ji Questions
                            ListView(
                              padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                              children: questions.isEmpty
                                  ? [const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No assigned questions yet.')))]
                                  : questions.map((q) {
                                      final isPaid = (q['status'] ?? '') == 'paid';
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 10),
                                        child: GlassCard(
                                          borderRadius: 18,
                                          padding: const EdgeInsets.all(14),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text('#${q['id']} • ${q['name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                                                  Text(isPaid ? 'PENDING' : 'ANSWERED', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: isPaid ? AzColors.saffron : AzColors.emerald)),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text((q['question_text'] ?? '').toString(), style: const TextStyle(fontSize: 13, color: AzColors.textPrimary)),
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  OutlinedButton.icon(
                                                    icon: const Icon(Icons.auto_awesome_rounded, size: 14, color: AzColors.saffron),
                                                    label: const Text('View Kundli', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AzColors.saffron)),
                                                    style: OutlinedButton.styleFrom(
                                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                      side: const BorderSide(color: AzColors.saffron),
                                                      visualDensity: VisualDensity.compact,
                                                    ),
                                                    onPressed: () => Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (_) => AstrologerKundliScreen(
                                                          clientName: (q['name'] ?? 'Client').toString(),
                                                          questionId: (q['id'] as num?)?.toInt(),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  if (isPaid)
                                                    Expanded(
                                                      child: SaffronGlowButton(
                                                        label: 'Write Answer →',
                                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                                        onTap: () => _openAnswerQuestionSheet(q),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              if (!isPaid) ...[
                                                const SizedBox(height: 6),
                                                Text('Answer: ${q['answer_text'] ?? ''}', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AzColors.textSecondary)),
                                              ],
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                            ),

                            // Tab 2: Live Chats
                            ListView(
                              padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                              children: [
                                GlassCard(
                                  borderRadius: 14,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                                  child: TextField(
                                    onChanged: (v) => setState(() => _chatSearch = v.toLowerCase().trim()),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      prefixIcon: Icon(Icons.search, color: AzColors.saffron, size: 20),
                                      hintText: 'Search client name, status or date...',
                                      hintStyle: TextStyle(fontSize: 13, color: AzColors.textMuted),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      ...[
                                        {'k': 'all', 'l': 'ALL'},
                                        {'k': 'today', 'l': 'TODAY'},
                                        {'k': '7d', 'l': 'LAST 7 DAYS'},
                                      ].map((item) {
                                        final key = item['k']!;
                                        final act = _chatDateFilter == key;
                                        return Padding(
                                          padding: const EdgeInsets.only(right: 8),
                                          child: ChoiceChip(
                                            label: Text(item['l']!, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: act ? Colors.white : AzColors.textPrimary)),
                                            selected: act,
                                            selectedColor: AzColors.saffron,
                                            onSelected: (_) => setState(() => _chatDateFilter = key),
                                          ),
                                        );
                                      }),
                                      ChoiceChip(
                                        avatar: Icon(
                                          Icons.calendar_today_rounded,
                                          size: 14,
                                          color: (_chatDateFilter != 'all' && _chatDateFilter != 'today' && _chatDateFilter != '7d')
                                              ? Colors.white
                                              : AzColors.saffron,
                                        ),
                                        label: Text(
                                          (_chatDateFilter != 'all' && _chatDateFilter != 'today' && _chatDateFilter != '7d')
                                              ? _chatDateFilter
                                              : 'PICK DATE',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: (_chatDateFilter != 'all' && _chatDateFilter != 'today' && _chatDateFilter != '7d')
                                                ? Colors.white
                                                : AzColors.textPrimary,
                                          ),
                                        ),
                                        selected: _chatDateFilter != 'all' && _chatDateFilter != 'today' && _chatDateFilter != '7d',
                                        selectedColor: AzColors.saffron,
                                        onSelected: (_) async {
                                          final picked = await showDatePicker(
                                            context: context,
                                            initialDate: DateTime.tryParse(_chatDateFilter) ?? DateTime.now(),
                                            firstDate: DateTime(2024),
                                            lastDate: DateTime.now().add(const Duration(days: 1)),
                                          );
                                          if (picked != null && mounted) {
                                            final y = picked.year.toString().padLeft(4, '0');
                                            final m = picked.month.toString().padLeft(2, '0');
                                            final d = picked.day.toString().padLeft(2, '0');
                                            setState(() => _chatDateFilter = '$y-$m-$d');
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  child: Text(
                                    '${filteredChats.length} chat session(s)${_chatDateFilter == 'all' ? '' : ' • Filter: $_chatDateFilter'}',
                                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                if (filteredChats.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Center(child: Text('No chat sessions in this filter.')),
                                  )
                                else
                                  ...filteredChats.map((c) {
                                    final st = (c['status'] ?? 'ended').toString().toLowerCase();
                                    final active = st == 'active' || st == 'pending' || st == 'accepted';
                                    final earning = (c['astrologer_earning'] as num?)?.toDouble() ?? 0;
                                    final dateLabel = (c['date_label'] ?? '').toString();
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: GlassCard(
                                        borderRadius: 18,
                                        padding: const EdgeInsets.all(14),
                                        onTap: () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => AstrologerChatScreen(
                                              sessionId: (c['id'] as num).toInt(),
                                              userName: (c['user_name'] ?? 'Client').toString(),
                                            ),
                                          ),
                                        ).then((_) => _reload()),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              backgroundColor: active ? const Color(0xFFDCFCE7) : const Color(0xFFFFF7ED),
                                              child: Icon(Icons.chat_bubble_rounded, color: active ? AzColors.emerald : AzColors.textSecondary, size: 18),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          (c['user_name'] ?? 'Client').toString(),
                                                          maxLines: 1,
                                                          overflow: TextOverflow.ellipsis,
                                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                                                        ),
                                                      ),
                                                      Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                        decoration: BoxDecoration(
                                                          color: active ? const Color(0xFFDCFCE7) : const Color(0xFFFFF7ED),
                                                          borderRadius: BorderRadius.circular(999),
                                                        ),
                                                        child: Text(
                                                          st.toUpperCase(),
                                                          style: TextStyle(
                                                            fontSize: 9.5,
                                                            fontWeight: FontWeight.w800,
                                                            color: active ? AzColors.emerald : AzColors.textSecondary,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    '${dateLabel.isNotEmpty ? '$dateLabel • ' : ''}${c['total_duration_minutes'] ?? 0} mins • Earned ₹${earning.toStringAsFixed(0)}',
                                                    style: const TextStyle(fontSize: 12, color: AzColors.textSecondary, fontWeight: FontWeight.w600),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              st == 'pending' ? 'Accept ›' : 'Open ›',
                                              style: const TextStyle(fontWeight: FontWeight.w800, color: AzColors.saffron),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                              ],
                            ),

                            // Tab 3: Payouts & Slots
                            ListView(
                              padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                              children: [
                                GlassCard(
                                  borderRadius: 18,
                                  tint: const Color(0xFFFFF7ED),
                                  borderColor: const Color(0xFFFED7AA),
                                  padding: const EdgeInsets.all(14),
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => AstrologerEarningsScreen(
                                        stats: stats,
                                        dailyEarnings: dailyEarnings,
                                        transactions: txs,
                                        payouts: payouts,
                                        onRequestPayout: () => _openPayoutSheet(astro, stats),
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const CircleAvatar(
                                        backgroundColor: AzColors.saffron,
                                        child: Icon(Icons.payments_rounded, color: Colors.white, size: 20),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text("Today's Earnings: ₹${stats['today_total'] ?? 0}", style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: AzColors.textPrimary)),
                                            Text('Lifetime: ₹${stats['lifetime_earnings'] ?? 0} • Tap for full breakdown ›', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AzColors.saffron)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: SaffronGlowButton(
                                        label: 'Request Payout',
                                        onTap: () => _openPayoutSheet(astro, stats),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        icon: const Icon(Icons.schedule_rounded, size: 18),
                                        label: const Text('Time Slots'),
                                        onPressed: () => _openSlotsSheet((astro['available_slots'] ?? '').toString()),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                GlassCard(
                                  borderRadius: 16,
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Saved Payout & Bank Profile', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                                      const SizedBox(height: 6),
                                      Text('UPI: ${(astro['upi_id'] ?? '').toString().isNotEmpty ? astro['upi_id'] : 'Not set'} • PAN: ${(astro['pan_number'] ?? '').toString().isNotEmpty ? astro['pan_number'] : 'Not set'}', style: const TextStyle(fontSize: 12, color: AzColors.textSecondary)),
                                      if ((astro['bank_name'] ?? '').toString().isNotEmpty)
                                        Text('Bank: ${astro['bank_name']} (${astro['ifsc_code'] ?? ''})', style: const TextStyle(fontSize: 12, color: AzColors.textSecondary)),
                                      const SizedBox(height: 8),
                                      Text('Active Slots: ${astro['available_slots'] ?? ''}', style: const TextStyle(fontSize: 11.5, color: AzColors.saffron, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const SectionHeader(title: 'Payout Requests'),
                                ...payouts.map((p) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: GlassCard(
                                        borderRadius: 14,
                                        padding: const EdgeInsets.all(12),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text((p['invoice_number'] ?? '#${p['id']}').toString(), style: const TextStyle(fontWeight: FontWeight.w800)),
                                                Text('Net: ₹${p['net_payable']} (TDS: ₹${p['tds_amount']})', style: const TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                                              ],
                                            ),
                                            Text((p['status'] ?? 'pending').toString().toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, color: AzColors.saffron)),
                                          ],
                                        ),
                                      ),
                                    )),
                                const SizedBox(height: 12),
                                const SectionHeader(title: 'Recent Wallet Transactions'),
                                ...txs.map((t) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: GlassCard(
                                        borderRadius: 14,
                                        padding: const EdgeInsets.all(12),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(child: Text((t['description'] ?? '').toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                                            Text('${t['type'] == 'credit' ? '+' : '-'}₹${t['amount']}', style: TextStyle(fontWeight: FontWeight.w800, color: t['type'] == 'credit' ? AzColors.emerald : AzColors.textPrimary)),
                                          ],
                                        ),
                                      ),
                                    )),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _tab,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AzColors.saffron,
              onTap: (i) => setState(() => _tab = i),
              items: [
                const BottomNavigationBarItem(icon: Icon(Icons.event_note_rounded), label: 'Bookings'),
                BottomNavigationBarItem(
                  icon: _badgedNavIcon(Icons.help_outline_rounded, pendingQ, AzColors.saffron),
                  label: 'Questions',
                ),
                BottomNavigationBarItem(
                  icon: _badgedNavIcon(Icons.chat_rounded, activeC, AzColors.emerald),
                  label: 'Live Chat',
                ),
                const BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_rounded), label: 'Payouts'),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _badgedNavIcon(IconData icon, int count, Color color) {
    if (count <= 0) return Icon(icon);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        Positioned(
          right: -8,
          top: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
            child: Text(
              '$count',
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }

  Widget _kpiDivider() {
    return Container(width: 1, height: 28, color: AzColors.borderLight);
  }

  Widget _kpiBox(String label, String val, {VoidCallback? onTap}) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          child: Column(
            children: [
              Text(val, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16.5, color: AzColors.textPrimary)),
              const SizedBox(height: 2),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
