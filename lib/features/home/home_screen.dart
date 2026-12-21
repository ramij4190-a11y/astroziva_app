import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_data.dart';
import '../../core/auth_service.dart';
import '../../core/glass_ui.dart';
import '../auth/login_screen.dart';
import '../astrologers/astrologer_detail_screen.dart';
import '../tools/mandir_detail_screen.dart';
import '../tools/blog_detail_screen.dart';
import '../wallet/razorpay_checkout_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;
  final AppWorld? activeWorld;
  final ValueChanged<AppWorld>? onSwitchWorld;

  const HomeScreen({
    super.key,
    required this.onNavigateTab,
    this.activeWorld,
    this.onSwitchWorld,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<AstroZivaSyncData> _future;
  final ScrollController _astroScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchHome(forceRefresh: true);
  }

  @override
  void dispose() {
    _astroScroll.dispose();
    super.dispose();
  }

  void _scrollBy(ScrollController ctrl, double offset) {
    if (!ctrl.hasClients) return;
    final target = (ctrl.offset + offset).clamp(0.0, ctrl.position.maxScrollExtent);
    ctrl.animateTo(target, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  void _openAstroPage(Map<String, dynamic> a) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AstrologerDetailScreen(astrologerId: (a['id'] as int?) ?? 0, initialSummary: a),
    ));
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🔔 Live Alerts & Updates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
            SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(backgroundColor: Color(0xFFFFF7ED), child: Icon(Icons.auto_awesome, color: AzColors.saffron)),
              title: Text('Welcome to AstroZiva App', style: TextStyle(fontWeight: FontWeight.w700, color: AzColors.textPrimary)),
              subtitle: Text('Your daily Horoscope, Kundli & Acharyas are ready.', style: TextStyle(color: AzColors.textSecondary)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(backgroundColor: Color(0xFFF0FDF4), child: Icon(Icons.verified, color: AzColors.emerald)),
              title: Text('Verified Acharyas Online', style: TextStyle(fontWeight: FontWeight.w700, color: AzColors.textPrimary)),
              subtitle: Text('Instant Chat & Voice Call starting at ₹12/min.', style: TextStyle(color: AzColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }

  void _openPackageSheet(Map<String, dynamic> pkg) {
    final qs = pkg['questions'] is List ? pkg['questions'] as List : [];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${pkg['icon'] ?? '✨'} ${pkg['title'] ?? ''}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
            const SizedBox(height: 6),
            Text('Select a question to book instantly for ₹${AuthService.config.askQuestionPrice}', style: const TextStyle(fontSize: 12, color: AzColors.textSecondary)),
            const SizedBox(height: 12),
            if (qs.isEmpty)
              SaffronGlowButton(
                label: 'Ask Custom Question (₹${AuthService.config.askQuestionPrice})',
                onTap: () {
                  Navigator.pop(context);
                  _bookQuestionInApp((pkg['title'] ?? 'Vedic Question').toString());
                },
              )
            else
              ...qs.map((q) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      borderRadius: 14,
                      onTap: () {
                        Navigator.pop(context);
                        _bookQuestionInApp((q['text'] ?? '').toString());
                      },
                      child: Row(
                        children: [
                          Expanded(child: Text((q['text'] ?? '').toString(), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AzColors.textPrimary))),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(999)),
                            child: Text('₹${AuthService.config.askQuestionPrice}', style: const TextStyle(color: AzColors.saffron, fontWeight: FontWeight.w800, fontSize: 12.5)),
                          ),
                        ],
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Future<void> _bookQuestionInApp(String questionText) async {
    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;
    final user = AuthService.currentUser.value;
    final price = AuthService.config.askQuestionPrice;
    final canWallet = (user?.walletBalance ?? 0) >= price;
    String method = canWallet ? 'wallet' : 'razorpay';

    final chosen = await showDialog<String>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Confirm Ask Pandit Ji', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(questionText, style: const TextStyle(fontSize: 13, color: AzColors.textSecondary)),
              const SizedBox(height: 12),
              RadioListTile<String>(
                contentPadding: EdgeInsets.zero,
                value: 'wallet',
                groupValue: method,
                title: Text('Wallet (₹${(user?.walletBalance ?? 0).toStringAsFixed(0)})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                onChanged: canWallet ? (v) => setD(() => method = v!) : null,
              ),
              RadioListTile<String>(
                contentPadding: EdgeInsets.zero,
                value: 'razorpay',
                groupValue: method,
                title: Text('Pay ₹$price Online (UPI / Card)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                onChanged: (v) => setD(() => method = v!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AzColors.saffron, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(ctx, method),
              child: Text('Pay ₹$price'),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;

    try {
      final res = await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'booking_create'},
        data: {
          'service_type': 'ask_question',
          'payment_method': chosen,
          'question': questionText,
          'name': user?.name ?? 'Devotee',
          'phone': user?.phone ?? '',
          'dob': user?.dob ?? '',
          'tob': user?.tob ?? '',
          'pob': user?.pob ?? '',
        },
      );
      final data = res.data as Map<String, dynamic>;
      if (data['success'] != true) throw Exception(data['error'] ?? 'Failed');

      if (data['paid'] == true) {
        await AuthService.refreshProfile();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Question booked! ID: ${data['booking_id']}')));
        }
        return;
      }

      if (!mounted) return;
      final payRes = await Navigator.of(context).push<Map<String, dynamic>?>(
        MaterialPageRoute(
          builder: (_) => RazorpayCheckoutScreen(
            keyId: data['key_id'].toString(),
            orderId: data['razorpay_order_id'].toString(),
            amountPaise: (data['amount_paise'] as num).toInt(),
            title: 'AstroZiva Ask Pandit Ji',
            description: questionText,
            userName: user?.name ?? 'Devotee',
            userPhone: user?.phone ?? '',
            userEmail: user?.email ?? '',
          ),
        ),
      );
      if (payRes == null || payRes['status'] != 'success' || !mounted) {
        if (mounted && payRes?['error'] != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(payRes!['error'].toString())));
        }
        return;
      }
      final vRes = await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'booking_verify_payment'},
        data: {
          'service_type': 'ask_question',
          'db_order_id': data['db_order_id'],
          'razorpay_order_id': payRes['razorpay_order_id'],
          'razorpay_payment_id': payRes['razorpay_payment_id'],
          'razorpay_signature': payRes['razorpay_signature'],
        },
      );
      if (vRes.data is Map && vRes.data['success'] == true) {
        await AuthService.refreshProfile();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Question submitted! ID: ${vRes.data['booking_id']}')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ApiClient.formatError(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final concerns = [
      {'emoji': '❤️', 'label': 'Love', 'bg': const Color(0xFFFFF1F2)},
      {'emoji': '💍', 'label': 'Marriage', 'bg': const Color(0xFFFDF2F8)},
      {'emoji': '💼', 'label': 'Career', 'bg': const Color(0xFFEFF6FF)},
      {'emoji': '💰', 'label': 'Wealth', 'bg': const Color(0xFFFEFCE8)},
      {'emoji': '🏠', 'label': 'Vastu', 'bg': const Color(0xFFFFF7ED)},
      {'emoji': '🌿', 'label': 'Health', 'bg': const Color(0xFFF0FDF4)},
      {'emoji': '📚', 'label': 'Education', 'bg': const Color(0xFFFFF7ED)},
      {'emoji': '⚖️', 'label': 'Legal', 'bg': const Color(0xFFFFFAF5)},
    ];
    final tools = [
      {'icon': '📜', 'label': 'Janam Kundli', 'bg': const Color(0xFFFFF7ED)},
      {'icon': '❤️', 'label': 'Kundli Match', 'bg': const Color(0xFFFFF1F2)},
      {'icon': '🌙', 'label': 'Moon Sign', 'bg': const Color(0xFFEFF6FF)},
      {'icon': '🪐', 'label': 'Sade Sati', 'bg': const Color(0xFFFFF7ED)},
      {'icon': '👶', 'label': 'Baby Names', 'bg': const Color(0xFFFEFCE8)},
      {'icon': '🔢', 'label': 'Numerology', 'bg': const Color(0xFFF0FDF4)},
      {'icon': '🎨', 'label': 'Lucky Color', 'bg': const Color(0xFFFDF2F8)},
      {'icon': '💘', 'label': 'Love / FLAMES', 'bg': const Color(0xFFFFF1F2)},
    ];
    const reviews = [
      {'init': 'A', 'name': 'Ananya S., Delhi', 'text': 'Exact marriage timeline prediction! Very compassionate Vedic guidance.'},
      {'init': 'R', 'name': 'Rohit K., Mumbai', 'text': 'Cleared my career confusion within 15 minutes of chat.'},
      {'init': 'P', 'name': 'Priya M., Bengaluru', 'text': 'Free Janam Kundli and Guna Milan report was spot-on.'},
    ];

    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(
        activeWorld: widget.activeWorld,
        onSwitchWorld: widget.onSwitchWorld,
        actions: [
          ValueListenableBuilder<AzUser?>(
            valueListenable: AuthService.currentUser,
            builder: (_, user, __) => GestureDetector(
              onTap: () => widget.onNavigateTab(4),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 11),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_rounded, size: 14, color: Color(0xFFFACC15)),
                    const SizedBox(width: 4),
                    Text(
                      user != null ? '₹${user.walletBalance.toStringAsFixed(0)}' : 'Wallet',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_none_rounded, color: Colors.white),
                Positioned(right: 1, top: 1, child: Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFFFACC15), shape: BoxShape.circle))),
              ],
            ),
            onPressed: _showNotifications,
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, color: Colors.white),
            onPressed: () {
              if (AuthService.currentUser.value == null) {
                ensureLoggedIn(context);
              } else {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<AstroZivaSyncData>(
        future: _future,
        builder: (context, snap) {
          final data = snap.data ?? const AstroZivaSyncData();

          return RefreshIndicator(
            color: AzColors.saffron,
            onRefresh: () async {
              setState(() { _future = SyncRepository.fetchHome(forceRefresh: true); });
            },
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
              children: [
                const QuickLoginBanner(),
                // 1. Clean Editorial Search Pill
                GlassCard(
                  borderRadius: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  onTap: () => widget.onNavigateTab(1),
                  child: const Row(
                    children: [
                      Icon(Icons.search_rounded, color: AzColors.saffron, size: 20),
                      SizedBox(width: 10),
                      Expanded(child: Text('Search Astrologers, Love, Kundli, Mandirs...', style: TextStyle(color: AzColors.textMuted, fontSize: 13, fontWeight: FontWeight.w500))),
                      Icon(Icons.tune_rounded, color: AzColors.textSecondary, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Instagram-Style Stories Rail (Live Acharyas -> Opens Single Astrologer Page)
                if (data.astrologers.isNotEmpty) ...[
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.astrologers.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final a = data.astrologers[i];
                        final online = a['is_online'] == true;
                        final firstName = (a['name'] ?? '').toString().split(' ').take(2).join(' ');
                        return GestureDetector(
                          onTap: () => _openAstroPage(a),
                          child: SizedBox(
                            width: 68,
                            child: Column(
                              children: [
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(2.5),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: online
                                            ? const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFEA580C), Color(0xFFEC4899)])
                                            : const LinearGradient(colors: [Color(0xFFFED7AA), Color(0xFFF6EEE0)]),
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                        child: ClipOval(
                                          child: Image.network(
                                            (a['image'] ?? '').toString(),
                                            width: 54,
                                            height: 54,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => const CircleAvatar(radius: 27, backgroundColor: Color(0xFFFFF7ED), child: Icon(Icons.person, color: AzColors.saffron)),
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (online)
                                      Positioned(
                                        bottom: 0,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                          decoration: BoxDecoration(color: AzColors.emerald, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.white, width: 1.5)),
                                          child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 7.5, fontWeight: FontWeight.w900)),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(firstName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AzColors.textPrimary)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // 3. Signature Editorial Hero Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: AzColors.headerGradient,
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF28183A).withValues(alpha: 0.22), blurRadius: 22, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(999)),
                        child: const Text('✨ INDIA’S TRUSTED VEDIC PLATFORM', style: TextStyle(color: Color(0xFFFACC15), fontWeight: FontWeight.w800, fontSize: 10)),
                      ),
                      const SizedBox(height: 12),
                      const Text("Talk to India's Best\nVedic Astrologers", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.18, letterSpacing: -0.4)),
                      const SizedBox(height: 8),
                      const Text('Live Chat, Voice Call, Janam Kundli & Remedies — 100% Private.', style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4)),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SaffronGlowButton(
                            label: 'Consult Now  →',
                            onTap: () => widget.onNavigateTab(1),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                            child: const Text('50K+ • 4.9★', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Guidance by Concern (Tight Pastel Squircle Grid)
                const SectionHeader(title: 'Guidance by Concern', subtitle: 'Choose what matters most today'),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.06,
                  children: concerns.map((c) => GestureDetector(
                    onTap: () => widget.onNavigateTab(1),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c['bg'] as Color,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: const Color(0xFFF6EEE0)),
                          ),
                          child: Text(c['emoji'] as String, style: const TextStyle(fontSize: 21)),
                        ),
                        const SizedBox(height: 5),
                        Text(c['label'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AzColors.textPrimary)),
                      ],
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 14),

                // 5. Find the Right Astrologer (Opens Full Single Astrologer Page!)
                Row(
                  children: [
                    const Expanded(child: SectionHeader(title: 'Top Vedic Astrologers', subtitle: 'Tap any Acharya for full profile & slots')),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_left_rounded, color: AzColors.textSecondary),
                      onPressed: () => _scrollBy(_astroScroll, -220),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_right_rounded, color: AzColors.saffron),
                      onPressed: () => _scrollBy(_astroScroll, 220),
                    ),
                  ],
                ),
                if (snap.connectionState == ConnectionState.waiting && data.astrologers.isEmpty)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                else
                  SizedBox(
                    height: 234,
                    child: ListView.separated(
                      controller: _astroScroll,
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.astrologers.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final a = data.astrologers[i];
                        final online = a['is_online'] == true;
                        return GlassCard(
                          width: 174,
                          borderRadius: 22,
                          padding: const EdgeInsets.all(12),
                          onTap: () => _openAstroPage(a),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: online ? const Color(0xFFDCFCE7) : const Color(0xFFFFF7ED),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(online ? '● Online' : 'Booking', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: online ? AzColors.emerald : AzColors.textSecondary)),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(999)),
                                    child: Text('★ ${a['rating']}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFB45309))),
                                  ),
                                ],
                              ),
                              Stack(
                                children: [
                                  ClipOval(
                                    child: Image.network(
                                      (a['image'] ?? '').toString(),
                                      width: 66,
                                      height: 66,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const CircleAvatar(radius: 33, backgroundColor: Color(0xFFFFF7ED), child: Icon(Icons.person, color: AzColors.saffron)),
                                    ),
                                  ),
                                  const Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Icon(Icons.verified, color: Color(0xFF0284C7), size: 18),
                                  ),
                                ],
                              ),
                              Text((a['name'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                              Text((a['designation'] ?? a['specialty'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AzColors.textSecondary)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('₹${a['price_per_min']}/min', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(colors: [Color(0xFFEA580C), Color(0xFFF97316)]),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Text('Profile', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 20),

                // 6. Got a Question? Let the Stars Answer
                if (data.questionPackages.isNotEmpty) ...[
                  const SectionHeader(title: 'Got a Question?', subtitle: 'Written clarity by Vedic Acharyas'),
                  SizedBox(
                    height: 110,
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.questionPackages.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final p = data.questionPackages[i];
                        return GlassCard(
                          width: 235,
                          borderRadius: 18,
                          padding: const EdgeInsets.all(14),
                          onTap: () => _openPackageSheet(p),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(14)),
                                child: Text((p['icon'] ?? '✨').toString(), style: const TextStyle(fontSize: 22)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text((p['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AzColors.textPrimary)),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text('Ask Now ›', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AzColors.saffron)),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(999)),
                                          child: Text('₹${p['price'] ?? 89}', style: const TextStyle(color: AzColors.saffron, fontSize: 11.5, fontWeight: FontWeight.w800)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // 7. Free Astrology Tools (Pastel Bento Grid)
                SectionHeader(title: 'Free Astrology Tools', subtitle: 'Instant Vedic reports & calculators', actionLabel: 'Open', onAction: () => widget.onNavigateTab(3)),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.5,
                  children: tools.map((t) => GlassCard(
                    borderRadius: 16,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    onTap: () => widget.onNavigateTab(3),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: t['bg'] as Color, borderRadius: BorderRadius.circular(10)),
                          child: Text(t['icon'] as String, style: const TextStyle(fontSize: 16)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(t['label'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AzColors.textPrimary))),
                        const Icon(Icons.chevron_right_rounded, size: 16, color: AzColors.textMuted),
                      ],
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 20),

                // 8. Explore Sacred Mandirs (Opens Single Mandir Page!)
                if (data.mandirs.isNotEmpty) ...[
                  SectionHeader(title: 'Explore Sacred Mandirs', subtitle: 'History, timings & divine darshan', actionLabel: 'All', onAction: () => widget.onNavigateTab(2)),
                  SizedBox(
                    height: 175,
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.mandirs.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final m = data.mandirs[i];
                        return GestureDetector(
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => MandirDetailScreen(mandirId: (m['id'] as int?) ?? 0, initialSummary: m),
                          )),
                          child: Container(
                            width: 218,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [BoxShadow(color: const Color(0xFF1E293B).withValues(alpha: 0.10), blurRadius: 14, offset: const Offset(0, 6))],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.network((m['image'] ?? '').toString(), fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFFFFF7ED), child: const Icon(Icons.temple_hindu, color: AzColors.saffron, size: 36))),
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withValues(alpha: 0.78)]),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text((m['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Colors.white)),
                                        const SizedBox(height: 3),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(999),
                                          child: BackdropFilter(
                                            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              color: Colors.white.withValues(alpha: 0.22),
                                              child: Text('📍 ${(m['location'] ?? '').toString()}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: Colors.white, fontWeight: FontWeight.w600)),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // 9. Spiritual Wisdom & Blogs (Opens Single Blog Page!)
                if (data.blogs.isNotEmpty) ...[
                  SectionHeader(title: 'Spiritual Wisdom & Blogs', subtitle: 'Insights on Doshas, planets & rituals', actionLabel: 'All', onAction: () => widget.onNavigateTab(2)),
                  ...data.blogs.take(4).map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(10),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => BlogDetailScreen(blogId: (b['id'] as int?) ?? 0, initialSummary: b),
                      )),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network((b['image'] ?? '').toString(), width: 64, height: 64, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.article_outlined, color: AzColors.saffron, size: 28)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(6)),
                                  child: Text((b['category'] ?? 'ASTROLOGY').toString().toUpperCase(), style: const TextStyle(fontSize: 9.5, color: AzColors.saffron, fontWeight: FontWeight.w800)),
                                ),
                                const SizedBox(height: 4),
                                Text((b['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AzColors.textPrimary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
                  const SizedBox(height: 14),
                ],

                // 10. Real People. Real Reviews.
                const SectionHeader(title: 'Real People. Real Reviews.'),
                SizedBox(
                  height: 122,
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    itemCount: reviews.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final r = reviews[i];
                      return GlassCard(
                        width: 268,
                        borderRadius: 18,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(radius: 14, backgroundColor: const Color(0xFFFFF7ED), child: Text(r['init']!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AzColors.saffron))),
                                const SizedBox(width: 8),
                                Expanded(child: Text(r['name']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AzColors.textPrimary))),
                                const Text('★★★★★', style: TextStyle(fontSize: 11, color: AzColors.gold)),
                              ],
                            ),
                            Text('"${r['text']}"', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AzColors.textSecondary, height: 1.4)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // 11. Expandable FAQs Accordion
                const SectionHeader(title: 'Frequently Asked Questions'),
                ...data.faqs.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GlassCard(
                    borderRadius: 16,
                    padding: EdgeInsets.zero,
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        iconColor: AzColors.saffron,
                        collapsedIconColor: AzColors.textSecondary,
                        title: Text((f['q'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AzColors.textPrimary)),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                            child: Text((f['a'] ?? '').toString(), style: const TextStyle(fontSize: 12.5, color: AzColors.textSecondary, height: 1.5)),
                          ),
                        ],
                      ),
                    ),
                  ),
                )),
              ],
            ),
          );
        },
      ),
    );
  }
}
