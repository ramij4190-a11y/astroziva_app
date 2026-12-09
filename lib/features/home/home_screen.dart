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

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchHome(forceRefresh: true);
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF171029),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🔔 Live Alerts & Updates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
            const SizedBox(height: 14),
            GlassCard(
              padding: const EdgeInsets.all(12),
              child: const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.auto_awesome, color: AzColors.amber),
                title: Text('Welcome to AstroZiva App', style: TextStyle(fontWeight: FontWeight.w700, color: AzColors.textPrimary)),
                subtitle: Text('Your daily Horoscope, Kundli & Acharyas are ready.', style: TextStyle(color: AzColors.textMuted)),
              ),
            ),
            const SizedBox(height: 10),
            GlassCard(
              padding: const EdgeInsets.all(12),
              child: const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.verified, color: AzColors.emerald),
                title: Text('Verified Acharyas Online', style: TextStyle(fontWeight: FontWeight.w700, color: AzColors.textPrimary)),
                subtitle: Text('Instant Chat & Voice Call starting at ₹12/min.', style: TextStyle(color: AzColors.textMuted)),
              ),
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
      backgroundColor: const Color(0xFF171029),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFEA580C), Color(0xFFEC4899)]),
                  ),
                  child: ClipOval(
                    child: Image.network(
                      (a['image'] ?? '').toString(),
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const CircleAvatar(radius: 34, backgroundColor: Color(0xFF28183A), child: Icon(Icons.person, color: AzColors.amber, size: 32)),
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
                          const SizedBox(width: 6),
                          const Icon(Icons.verified, color: Color(0xFF38BDF8), size: 17),
                        ],
                      ),
                      Text((a['designation'] ?? a['specialty'] ?? '').toString(), style: const TextStyle(fontSize: 13, color: AzColors.textMuted)),
                      const SizedBox(height: 4),
                      Text('★ ${a['rating']} (${a['reviews_count']} reviews) • ${a['experience']} yrs exp', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AzColors.amber)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GlassCard(
              padding: const EdgeInsets.all(12),
              borderRadius: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Languages: ${a['languages'] ?? 'Hindi, English'}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AzColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text('Available Slots: ${a['available_slots'] ?? '11 AM - 6 PM'}', style: const TextStyle(fontSize: 12, color: AzColors.textMuted)),
                  const SizedBox(height: 8),
                  Text((a['bio'] ?? '').toString(), maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, height: 1.5, color: Color(0xFFCBD5E1))),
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
                      foregroundColor: AzColors.amber,
                      side: const BorderSide(color: AzColors.amber),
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
      backgroundColor: const Color(0xFF171029),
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
              const Text('Select a question and get a personalized Vedic answer from our Acharyas.', style: TextStyle(color: AzColors.textMuted))
            else
              ...qs.map((q) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      borderRadius: 14,
                      onTap: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Selected question for ₹${q['price'] ?? pkg['price'] ?? 89}')));
                      },
                      child: Row(
                        children: [
                          Expanded(child: Text((q['text'] ?? '').toString(), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AzColors.textPrimary))),
                          const SizedBox(width: 10),
                          Text('₹${q['price'] ?? pkg['price'] ?? 89}', style: const TextStyle(color: AzColors.amber, fontWeight: FontWeight.w800, fontSize: 13)),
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
    final concerns = ['❤️ Love', '💍 Marriage', '💼 Career', '💰 Wealth', '🏠 Vastu', '🌿 Health', '📚 Education', '⚖️ Legal'];
    final tools = [
      {'icon': '📜', 'label': 'Janam Kundli'},
      {'icon': '❤️', 'label': 'Kundli Match'},
      {'icon': '🌙', 'label': 'Moon Sign'},
      {'icon': '🪐', 'label': 'Sade Sati'},
      {'icon': '👶', 'label': 'Baby Names'},
      {'icon': '🔢', 'label': 'Numerology'},
      {'icon': '🎨', 'label': 'Lucky Color'},
      {'icon': '💘', 'label': 'Love / FLAMES'},
    ];
    final reviews = [
      {'name': 'Ananya S., Delhi', 'text': 'Exact marriage timeline prediction! Very compassionate Vedic guidance.'},
      {'name': 'Rohit K., Mumbai', 'text': 'Cleared my career confusion within 15 minutes of chat.'},
      {'name': 'Priya M., Bengaluru', 'text': 'Free Janam Kundli and Guna Milan report was spot-on.'},
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [Color(0xFFFF6B1A), Color(0xFFFACC15)]),
                boxShadow: [BoxShadow(color: AzColors.saffron.withValues(alpha: 0.45), blurRadius: 10)],
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 9),
            const Text('AstroZiva', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.4, color: AzColors.textPrimary)),
          ],
        ),
        actions: [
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
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 105),
              children: [
                // 1. Instagram-Style Stories Row (Live Acharyas)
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
                                            ? const LinearGradient(colors: [Color(0xFFFACC15), Color(0xFFFF6B1A), Color(0xFFEC4899)])
                                            : LinearGradient(colors: [Colors.white24, Colors.white10]),
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(color: AzColors.bgTop, shape: BoxShape.circle),
                                        child: ClipOval(
                                          child: Image.network(
                                            (a['image'] ?? '').toString(),
                                            width: 54,
                                            height: 54,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => const CircleAvatar(radius: 27, backgroundColor: Color(0xFF28183A), child: Icon(Icons.person, color: AzColors.amber)),
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (online)
                                      Positioned(
                                        bottom: 0,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                          decoration: BoxDecoration(color: AzColors.emerald, borderRadius: BorderRadius.circular(6), border: Border.all(color: AzColors.bgTop, width: 1.5)),
                                          child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 7.5, fontWeight: FontWeight.w900)),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(firstName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: AzColors.textPrimary)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // 2. Cosmic Glass Hero Banner
                GlassCard(
                  borderRadius: 24,
                  tint: const Color(0xFF8B5CF6),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AzColors.gold.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AzColors.gold.withValues(alpha: 0.35)),
                        ),
                        child: const Text('✨ YOUR STARS. YOUR STORY.', style: TextStyle(color: AzColors.gold, fontWeight: FontWeight.w800, fontSize: 10.5)),
                      ),
                      const SizedBox(height: 12),
                      const Text("Talk to India's Best\nVedic Astrologers", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.18, letterSpacing: -0.4)),
                      const SizedBox(height: 8),
                      const Text('Live Chat, Voice Call, Janam Kundli, Mall Remedies & Mandirs in one seamless cosmic app.', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5, height: 1.45)),
                      const SizedBox(height: 16),
                      SaffronGlowButton(
                        label: 'Consult Acharya Now  →',
                        onTap: () => widget.onNavigateTab(1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 3. Trust Glass Pills
                const Row(
                  children: [
                    Expanded(child: _GlassStatBox(value: '50K+', label: 'Devotees')),
                    SizedBox(width: 8),
                    Expanded(child: _GlassStatBox(value: '100%', label: 'Private')),
                    SizedBox(width: 8),
                    Expanded(child: _GlassStatBox(value: '4.9★', label: 'Rated')),
                  ],
                ),
                const SizedBox(height: 22),

                // 4. Talk by Concern
                const SectionHeader(title: 'Talk by Concern'),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    itemCount: concerns.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => GlassCard(
                      borderRadius: 999,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      onTap: () => widget.onNavigateTab(1),
                      child: Text(concerns[i], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AzColors.textPrimary)),
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // 5. Find the Right Astrologer (Swipeable Glass Creator Cards)
                SectionHeader(title: 'Find the Right Astrologer', actionLabel: 'View All', onAction: () => widget.onNavigateTab(1)),
                if (snap.connectionState == ConnectionState.waiting && data.astrologers.isEmpty)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                else
                  SizedBox(
                    height: 222,
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.astrologers.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final a = data.astrologers[i];
                        final online = a['is_online'] == true;
                        return GlassCard(
                          width: 168,
                          borderRadius: 20,
                          padding: const EdgeInsets.all(12),
                          onTap: () => _openAstroDetail(a),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Stack(
                                children: [
                                  ClipOval(
                                    child: Image.network(
                                      (a['image'] ?? '').toString(),
                                      width: 62,
                                      height: 62,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const CircleAvatar(radius: 31, backgroundColor: Color(0xFF28183A), child: Icon(Icons.person, color: AzColors.amber)),
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: const Icon(Icons.verified, color: Color(0xFF38BDF8), size: 17),
                                  ),
                                  Positioned(
                                    right: 2,
                                    bottom: 2,
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: online ? AzColors.emerald : Colors.grey,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: const Color(0xFF171029), width: 2),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text((a['name'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                              Text((a['designation'] ?? a['specialty'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AzColors.textMuted)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('★ ${a['rating']}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.gold)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(color: AzColors.saffron.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(8)),
                                    child: Text('₹${a['price_per_min']}/m', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AzColors.amber)),
                                  ),
                                ],
                              ),
                              SizedBox(
                                width: double.infinity,
                                child: SaffronGlowButton(
                                  label: 'Chat / View',
                                  fontSize: 11.5,
                                  padding: const EdgeInsets.symmetric(vertical: 7),
                                  onTap: () => _openAstroDetail(a),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 22),

                // 6. Got a Question? (Clean Amber Glass Cards)
                if (data.questionPackages.isNotEmpty) ...[
                  const SectionHeader(title: 'Got a Question? Let the Stars Answer.'),
                  SizedBox(
                    height: 116,
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.questionPackages.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final p = data.questionPackages[i];
                        return GlassCard(
                          width: 205,
                          tint: AzColors.saffron,
                          borderRadius: 18,
                          padding: const EdgeInsets.all(14),
                          onTap: () => _openPackageSheet(p),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text((p['icon'] ?? '✨').toString(), style: const TextStyle(fontSize: 22)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(colors: [Color(0xFFFF6B1A), Color(0xFFF59E0B)]),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text('₹${p['price'] ?? 89}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                                  ),
                                ],
                              ),
                              Text((p['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AzColors.textPrimary)),
                              const Text('Ask Pandit Ji  ›', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AzColors.amber)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 22),
                ],

                // 7. AstroZiva Mall (Real Shopify Photos + Strikethrough + Right Price)
                if (data.mallProducts.isNotEmpty) ...[
                  SectionHeader(title: 'AstroZiva Mall', actionLabel: 'Shop All', onAction: () => widget.onNavigateTab(2)),
                  SizedBox(
                    height: 215,
                    child: ListView.separated(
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
                          width: 158,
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
                                      ? Image.network(imgUrl, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.diamond, color: AzColors.amber, size: 34)))
                                      : const Center(child: Icon(Icons.diamond, color: AzColors.amber, size: 34)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text((mp['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5, color: AzColors.textPrimary)),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        if (comparePrice.isNotEmpty) ...[
                                          Text(comparePrice, style: const TextStyle(fontSize: 11, color: AzColors.textMuted, decoration: TextDecoration.lineThrough)),
                                          const SizedBox(width: 6),
                                        ],
                                        Text(price, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.amber)),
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
                  const SizedBox(height: 22),
                ],

                // 8. Free Astrology Tools (Glass Grid)
                SectionHeader(title: 'Free Astrology Tools', actionLabel: 'Open', onAction: () => widget.onNavigateTab(3)),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.55,
                  children: tools.map((t) => GlassCard(
                    borderRadius: 14,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    onTap: () => widget.onNavigateTab(3),
                    child: Row(
                      children: [
                        Text(t['icon']!, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Expanded(child: Text(t['label']!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AzColors.textPrimary))),
                      ],
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 22),

                // 9. Explore Sacred Mandirs (Full-Bleed Editorial Photo Cards)
                if (data.mandirs.isNotEmpty) ...[
                  const SectionHeader(title: 'Explore Sacred Mandirs'),
                  SizedBox(
                    height: 172,
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.mandirs.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final m = data.mandirs[i];
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: SizedBox(
                            width: 215,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network((m['image'] ?? '').toString(), fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFF28183A), child: const Icon(Icons.temple_hindu, color: AzColors.amber, size: 36))),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.85)],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text((m['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Colors.white)),
                                      const SizedBox(height: 2),
                                      Text('📍 ${(m['location'] ?? '').toString()}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFFE2E8F0))),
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
                  const SizedBox(height: 22),
                ],

                // 10. Spiritual Blogs (Glass List Cards)
                if (data.blogs.isNotEmpty) ...[
                  const SectionHeader(title: 'Spiritual Wisdom & Blogs'),
                  ...data.blogs.take(4).map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network((b['image'] ?? '').toString(), width: 54, height: 54, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.article_outlined, color: AzColors.amber, size: 28)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text((b['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AzColors.textPrimary)),
                                const SizedBox(height: 3),
                                Text((b['category'] ?? 'Astrology').toString(), style: const TextStyle(fontSize: 11, color: AzColors.amber, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
                  const SizedBox(height: 14),
                ],

                // 11. Real People. Real Reviews. (Sliding Glass Reviews)
                const SectionHeader(title: 'Real People. Real Reviews.'),
                SizedBox(
                  height: 116,
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    itemCount: reviews.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final r = reviews[i];
                      return GlassCard(
                        width: 260,
                        tint: AzColors.gold,
                        borderRadius: 16,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('★★★★★  ${r['name']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AzColors.gold)),
                            Text('"${r['text']}"', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Color(0xFFE2E8F0), height: 1.4)),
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
                    borderRadius: 14,
                    padding: EdgeInsets.zero,
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        iconColor: AzColors.amber,
                        collapsedIconColor: AzColors.textMuted,
                        title: Text((f['q'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AzColors.textPrimary)),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                            child: Text((f['a'] ?? '').toString(), style: const TextStyle(fontSize: 12, color: AzColors.textMuted, height: 1.5)),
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

class _GlassStatBox extends StatelessWidget {
  final String value;
  final String label;
  const _GlassStatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: AzColors.gold)),
          Text(label, style: const TextStyle(fontSize: 11, color: AzColors.textMuted)),
        ],
      ),
    );
  }
}
