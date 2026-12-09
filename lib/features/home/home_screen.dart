import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';
import '../auth/login_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;
  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<AstroZivaSyncData> _future;
  final ScrollController _astroScroll = ScrollController();
  final ScrollController _mallScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchHome(forceRefresh: true);
  }

  @override
  void dispose() {
    _astroScroll.dispose();
    _mallScroll.dispose();
    super.dispose();
  }

  void _scrollBy(ScrollController ctrl, double offset) {
    if (!ctrl.hasClients) return;
    final target = (ctrl.offset + offset).clamp(0.0, ctrl.position.maxScrollExtent);
    ctrl.animateTo(target, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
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

  void _openAstroDetail(Map<String, dynamic> a) {
    final online = a['is_online'] == true;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [Color(0xFFF97316), Color(0xFFEC4899), Color(0xFF8B5CF6)]),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: ClipOval(
                      child: Image.network(
                        (a['image'] ?? '').toString(),
                        width: 66,
                        height: 66,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const CircleAvatar(radius: 33, backgroundColor: Color(0xFFFFF7ED), child: Icon(Icons.person, color: AzColors.saffron, size: 30)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(child: Text((a['name'] ?? '').toString(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary))),
                          const SizedBox(width: 5),
                          const Icon(Icons.verified, color: Color(0xFF0284C7), size: 17),
                        ],
                      ),
                      Text((a['designation'] ?? a['specialty'] ?? '').toString(), style: const TextStyle(fontSize: 13, color: AzColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text('★ ${a['rating']} (${a['reviews_count']} reviews) • ${a['experience']} yrs exp', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AzColors.saffron)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE2E8F0))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Languages: ${a['languages'] ?? 'Hindi, English'}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text('Slots: ${a['available_slots'] ?? '11 AM - 6 PM'}', style: const TextStyle(fontSize: 12, color: AzColors.textSecondary)),
                  const SizedBox(height: 8),
                  Text((a['bio'] ?? '').toString(), maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, height: 1.5, color: AzColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Starting Chat with ${a['name']} (₹${a['price_per_min']}/min)...')));
                    },
                    icon: const Icon(Icons.chat_bubble_outline, size: 18),
                    label: Text('Chat ₹${a['price_per_min']}/m'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AzColors.saffron,
                      side: const BorderSide(color: AzColors.saffron, width: 1.4),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SaffronGlowButton(
                    icon: Icons.calendar_month,
                    label: online ? 'Call Now' : 'Book Slot',
                    onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Connecting session with ${a['name']}...')));
                    },
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ],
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
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${pkg['icon'] ?? '✨'} ${pkg['title'] ?? ''}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
            const SizedBox(height: 12),
            if (qs.isEmpty)
              const Text('Select a question and get a personalized Vedic answer from our Acharyas.', style: TextStyle(color: AzColors.textSecondary))
            else
              ...qs.map((q) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      borderRadius: 14,
                      onTap: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Selected question for ₹${q['price'] ?? pkg['price'] ?? 89}')));
                      },
                      child: Row(
                        children: [
                          Expanded(child: Text((q['text'] ?? '').toString(), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AzColors.textPrimary))),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(999)),
                            child: Text('₹${q['price'] ?? pkg['price'] ?? 89}', style: const TextStyle(color: AzColors.saffron, fontWeight: FontWeight.w800, fontSize: 12.5)),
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

  @override
  Widget build(BuildContext context) {
    final concerns = [
      {'emoji': '❤️', 'label': 'Love', 'bg': const Color(0xFFFFF1F2)},
      {'emoji': '💍', 'label': 'Marriage', 'bg': const Color(0xFFFDF2F8)},
      {'emoji': '💼', 'label': 'Career', 'bg': const Color(0xFFEFF6FF)},
      {'emoji': '💰', 'label': 'Wealth', 'bg': const Color(0xFFFEFCE8)},
      {'emoji': '🏠', 'label': 'Vastu', 'bg': const Color(0xFFFFF7ED)},
      {'emoji': '🌿', 'label': 'Health', 'bg': const Color(0xFFF0FDF4)},
      {'emoji': '📚', 'label': 'Education', 'bg': const Color(0xFFF5F3FF)},
      {'emoji': '⚖️', 'label': 'Legal', 'bg': const Color(0xFFF8FAFC)},
    ];
    final tools = [
      {'icon': '📜', 'label': 'Janam Kundli', 'bg': const Color(0xFFFFF7ED)},
      {'icon': '❤️', 'label': 'Kundli Match', 'bg': const Color(0xFFFFF1F2)},
      {'icon': '🌙', 'label': 'Moon Sign', 'bg': const Color(0xFFEFF6FF)},
      {'icon': '🪐', 'label': 'Sade Sati', 'bg': const Color(0xFFF5F3FF)},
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
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.white.withValues(alpha: 0.90),
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Color(0xFFEA580C), Color(0xFFF97316)]),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 15),
            ),
            const SizedBox(width: 8),
            const Text('AstroZiva', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19.5, letterSpacing: -0.5, color: AzColors.textPrimary)),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: () => widget.onNavigateTab(4),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 11),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFFED7AA)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.account_balance_wallet_rounded, size: 14, color: AzColors.saffron),
                  SizedBox(width: 4),
                  Text('₹250', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AzColors.saffron)),
                ],
              ),
            ),
          ),
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_none_rounded, color: AzColors.textPrimary),
                Positioned(right: 1, top: 1, child: Container(width: 7, height: 7, decoration: const BoxDecoration(color: AzColors.saffron, shape: BoxShape.circle))),
              ],
            ),
            onPressed: _showNotifications,
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, color: AzColors.textPrimary),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen())),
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
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 105),
              children: [
                // 1. Clean Editorial Search Pill
                GlassCard(
                  borderRadius: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  onTap: () => widget.onNavigateTab(1),
                  child: const Row(
                    children: [
                      Icon(Icons.search_rounded, color: AzColors.saffron, size: 20),
                      SizedBox(width: 10),
                      Expanded(child: Text('Search Astrologers, Love, Kundli, Mall...', style: TextStyle(color: AzColors.textMuted, fontSize: 13, fontWeight: FontWeight.w500))),
                      Icon(Icons.tune_rounded, color: AzColors.textSecondary, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Instagram-Style Stories Rail (Live Acharyas)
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
                          onTap: () => _openAstroDetail(a),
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
                                            : const LinearGradient(colors: [Color(0xFFCBD5E1), Color(0xFFE2E8F0)]),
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

                // 3. Signature Editorial Hero Banner (Royal Plum contrast centerpiece on Pure White)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF28183A), Color(0xFF4C1D95), Color(0xFF7C2D12)],
                    ),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF28183A).withValues(alpha: 0.22), blurRadius: 22, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text('✨ INDIA’S TRUSTED VEDIC PLATFORM', style: TextStyle(color: Color(0xFFFACC15), fontWeight: FontWeight.w800, fontSize: 10)),
                      ),
                      const SizedBox(height: 12),
                      const Text("Talk to India's Best\nVedic Astrologers", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.18, letterSpacing: -0.4)),
                      const SizedBox(height: 8),
                      const Text('Live Chat, Voice Call, Janam Kundli & Remedies — 100% Private.', style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          SaffronGlowButton(
                            label: 'Consult Now  →',
                            onTap: () => widget.onNavigateTab(1),
                          ),
                          const Spacer(),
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
                const SizedBox(height: 22),

                // 4. Talk by Concern (Apple-Style Squircle Icon Grid)
                const SectionHeader(title: 'Guidance by Concern', subtitle: 'Choose what matters most today'),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.92,
                  children: concerns.map((c) => GestureDetector(
                    onTap: () => widget.onNavigateTab(1),
                    child: Column(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c['bg'] as Color,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                            ],
                          ),
                          child: Text(c['emoji'] as String, style: const TextStyle(fontSize: 22)),
                        ),
                        const SizedBox(height: 5),
                        Text(c['label'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AzColors.textPrimary)),
                      ],
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 20),

                // 5. Find the Right Astrologer (Swipeable + Quick Slide Arrows)
                Row(
                  children: [
                    const Expanded(child: SectionHeader(title: 'Top Vedic Astrologers', subtitle: 'Swipe or tap arrows to browse')),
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
                          onTap: () => _openAstroDetail(a),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: online ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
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
                                  GestureDetector(
                                    onTap: () => _openAstroDetail(a),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(colors: [Color(0xFFEA580C), Color(0xFFF97316)]),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: const Text('Chat', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 24),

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
                  const SizedBox(height: 24),
                ],

                // 7. AstroZiva Mall (Crisp E-Commerce Carousel + Arrows)
                if (data.mallProducts.isNotEmpty) ...[
                  Row(
                    children: [
                      Expanded(child: SectionHeader(title: 'AstroZiva Mall', subtitle: 'Energized Rudraksha & Vastu Remedies', actionLabel: 'Shop All', onAction: () => widget.onNavigateTab(2))),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.chevron_left_rounded, color: AzColors.textSecondary),
                        onPressed: () => _scrollBy(_mallScroll, -220),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.chevron_right_rounded, color: AzColors.saffron),
                        onPressed: () => _scrollBy(_mallScroll, 220),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 222,
                    child: ListView.separated(
                      controller: _mallScroll,
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.mallProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final mp = data.mallProducts[i];
                        final imgUrl = (mp['image'] ?? '').toString();
                        final price = (mp['price'] ?? '₹499').toString();
                        final comparePrice = (mp['compare_price'] ?? '').toString();
                        return GlassCard(
                          width: 160,
                          borderRadius: 18,
                          padding: EdgeInsets.zero,
                          onTap: () => widget.onNavigateTab(2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                                  child: imgUrl.isNotEmpty
                                      ? Image.network(imgUrl, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.diamond, color: AzColors.saffron, size: 32)))
                                      : const Center(child: Icon(Icons.diamond, color: AzColors.saffron, size: 32)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text((mp['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AzColors.textPrimary)),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        if (comparePrice.isNotEmpty) ...[
                                          Text(comparePrice, style: const TextStyle(fontSize: 11, color: AzColors.textMuted, decoration: TextDecoration.lineThrough)),
                                          const SizedBox(width: 6),
                                        ],
                                        Text(price, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AzColors.saffron)),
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
                  const SizedBox(height: 24),
                ],

                // 8. Free Astrology Tools (Pastel Bento Grid)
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
                const SizedBox(height: 24),

                // 9. Explore Sacred Mandirs
                if (data.mandirs.isNotEmpty) ...[
                  const SectionHeader(title: 'Explore Sacred Mandirs', subtitle: 'History, timings & divine darshan'),
                  SizedBox(
                    height: 175,
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.mandirs.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final m = data.mandirs[i];
                        return Container(
                          width: 218,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.10), blurRadius: 14, offset: const Offset(0, 6))],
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
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // 10. Spiritual Wisdom & Blogs
                if (data.blogs.isNotEmpty) ...[
                  const SectionHeader(title: 'Spiritual Wisdom & Blogs', subtitle: 'Insights on Doshas, planets & rituals'),
                  ...data.blogs.take(4).map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(10),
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
                  const SizedBox(height: 16),
                ],

                // 11. Real People. Real Reviews.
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
                const SizedBox(height: 22),

                // 12. Expandable FAQs Accordion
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
