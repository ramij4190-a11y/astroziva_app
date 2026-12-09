import 'package:flutter/material.dart';
import '../../core/app_data.dart';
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
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🔔 Live Alerts & Updates', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.auto_awesome, color: Color(0xFFEA580C)),
              title: Text('Welcome to AstroZiva App', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Your first Kundli & Vedic guidance awaits!'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.verified, color: Color(0xFF16A34A)),
              title: Text('Verified Astrologers Online', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Instant Chat & Voice Call starting at ₹15/min.'),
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
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipOval(
                  child: Image.network(
                    (a['image'] ?? '').toString(),
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const CircleAvatar(radius: 34, backgroundColor: Color(0xFFFFF7ED), child: Icon(Icons.person, color: Color(0xFFEA580C), size: 32)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((a['name'] ?? '').toString(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      Text((a['designation'] ?? a['specialty'] ?? '').toString(), style: const TextStyle(fontSize: 13, color: Color(0xFF475569))),
                      const SizedBox(height: 4),
                      Text('★ ${a['rating']} (${a['reviews_count']} reviews) • ${a['experience']} yrs exp', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFEA580C))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Languages: ${a['languages'] ?? 'Hindi, English'}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
            const SizedBox(height: 6),
            Text('Slots: ${a['available_slots'] ?? '11 AM - 6 PM'}', style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
            const SizedBox(height: 10),
            Text((a['bio'] ?? '').toString(), maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, height: 1.5, color: Color(0xFF475569))),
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
                    style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFEA580C), side: const BorderSide(color: Color(0xFFEA580C)), padding: const EdgeInsets.symmetric(vertical: 12)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booking Session with ${a['name']} (${online ? 'Online' : 'Slot Booking'})...')));
                    },
                    icon: const Icon(Icons.calendar_month, size: 18),
                    label: const Text('Book Session'),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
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
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${pkg['icon'] ?? '✨'} ${pkg['title'] ?? ''}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            if (qs.isEmpty)
              const Text('Select a question and get a personalized Vedic answer from our Acharyas.', style: TextStyle(color: Color(0xFF475569)))
            else
              ...qs.map((q) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text((q['text'] ?? '').toString(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    trailing: Text('₹${q['price'] ?? pkg['price'] ?? 99}', style: const TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.w800, fontSize: 13)),
                    onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Selected question for ₹${q['price'] ?? pkg['price'] ?? 99}')));
                    },
                  )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final concerns = ['❤️ Love', '💍 Marriage', '💼 Career', '💰 Wealth', '🏠 Vastu', '🌿 Health', '📚 Education', '⚖️ Legal'];
    final tools = ['📜 Janam Kundli', '❤️ Kundli Matching', '🌙 Moon Sign', '🪐 Sade Sati', '👶 Baby Names', '🔢 Numerology', '🎨 Lucky Color', '💘 Love / FLAMES'];
    final reviews = [
      {'name': 'Ananya S., Delhi', 'text': 'Exact marriage timeline prediction! Very compassionate Vedic guidance.'},
      {'name': 'Rohit K., Mumbai', 'text': 'Cleared my career confusion within 15 minutes of chat.'},
      {'name': 'Priya M., Bengaluru', 'text': 'Free Janam Kundli and Guna Milan report was spot-on.'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('AstroZiva', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: _showNotifications),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen())),
          ),
        ],
      ),
      body: FutureBuilder<AstroZivaSyncData>(
        future: _future,
        builder: (context, snap) {
          final data = snap.data ?? const AstroZivaSyncData();

          return RefreshIndicator(
            onRefresh: () async {
              setState(() { _future = SyncRepository.fetchHome(forceRefresh: true); });
            },
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                // 1. Hero Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF28183A), Color(0xFF4C1D95)]),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('✨ YOUR STARS. YOUR STORY.', style: TextStyle(color: Color(0xFFFACC15), fontWeight: FontWeight.w800, fontSize: 11.5)),
                      const SizedBox(height: 8),
                      const Text("Talk to India's Best Vedic Astrologers", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.2)),
                      const SizedBox(height: 6),
                      const Text('Live Chat, Voice Call, Free Janam Kundli, Mall Remedies & Mandirs', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: () => widget.onNavigateTab(1),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEA580C), foregroundColor: Colors.white, shape: const StadiumBorder()),
                        child: const Text('Consult Now →', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 2. Trust Stats
                const Row(
                  children: [
                    Expanded(child: _StatBox(value: '50K+', label: 'Users')),
                    SizedBox(width: 8),
                    Expanded(child: _StatBox(value: '100%', label: 'Private')),
                    SizedBox(width: 8),
                    Expanded(child: _StatBox(value: '4.9★', label: 'Rating')),
                  ],
                ),
                const SizedBox(height: 20),

                // 3. Talk by Concern
                const _SectionHead(title: 'Talk by Concern'),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: concerns.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => ActionChip(
                      label: Text(concerns[i], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      onPressed: () => widget.onNavigateTab(1),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Find the Right Astrologer (Live MySQL + Real Images + Exact ₹/min)
                _SectionHead(title: 'Find the Right Astrologer', actionLabel: 'View All', onAction: () => widget.onNavigateTab(1)),
                if (snap.connectionState == ConnectionState.waiting && data.astrologers.isEmpty)
                  const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()))
                else
                  SizedBox(
                    height: 205,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: data.astrologers.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final a = data.astrologers[i];
                        final online = a['is_online'] == true;
                        return GestureDetector(
                          onTap: () => _openAstroDetail(a),
                          child: Container(
                            width: 168,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Stack(
                                  children: [
                                    ClipOval(
                                      child: Image.network(
                                        (a['image'] ?? '').toString(),
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const CircleAvatar(radius: 28, backgroundColor: Color(0xFFFFF7ED), child: Icon(Icons.person, color: Color(0xFFEA580C))),
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: online ? const Color(0xFF16A34A) : Colors.grey,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 2),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text((a['name'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                                Text((a['designation'] ?? a['specialty'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('★ ${a['rating']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF475569))),
                                    Text('₹${a['price_per_min']}/min', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFFEA580C))),
                                  ],
                                ),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () => _openAstroDetail(a),
                                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEA580C), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 4), minimumSize: const Size(0, 30)),
                                    child: const Text('Chat / View', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 20),

                // 5. Got a Question? (Clean Emoji + Right-Aligned Price)
                if (data.questionPackages.isNotEmpty) ...[
                  const _SectionHead(title: 'Got a Question? Let the Stars Answer.'),
                  SizedBox(
                    height: 108,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: data.questionPackages.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final p = data.questionPackages[i];
                        return GestureDetector(
                          onTap: () => _openPackageSheet(p),
                          child: Container(
                            width: 195,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFFFFF7ED), Color(0xFFFFEDD5)]),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFFED7AA)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text((p['icon'] ?? '✨').toString(), style: const TextStyle(fontSize: 20)),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(color: const Color(0xFFEA580C), borderRadius: BorderRadius.circular(999)),
                                      child: Text('₹${p['price'] ?? 99}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                                    ),
                                  ],
                                ),
                                Text((p['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Color(0xFF9A3412))),
                                const Text('Ask Pandit Ji →', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFEA580C))),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // 6. AstroZiva Mall (Right-Aligned Price + Proxy Images)
                if (data.mallProducts.isNotEmpty) ...[
                  _SectionHead(title: 'AstroZiva Mall', actionLabel: 'Shop All', onAction: () => widget.onNavigateTab(2)),
                  SizedBox(
                    height: 185,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: data.mallProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final mp = data.mallProducts[i];
                        final imgs = mp['images'] is List ? mp['images'] as List : [];
                        final imgUrl = imgs.isNotEmpty ? (imgs.first['src'] ?? '').toString() : '';
                        final vars = mp['variants'] is List ? mp['variants'] as List : [];
                        final price = vars.isNotEmpty ? (vars.first['price'] ?? '499').toString() : '499';
                        return GestureDetector(
                          onTap: () => widget.onNavigateTab(2),
                          child: Container(
                            width: 150,
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                                    child: imgUrl.isNotEmpty
                                        ? Image.network(imgUrl, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.diamond, color: Color(0xFFEA580C), size: 32)))
                                        : const Center(child: Icon(Icons.diamond, color: Color(0xFFEA580C), size: 32)),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text((mp['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5)),
                                      const SizedBox(height: 4),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Text('₹$price', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFFEA580C))),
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
                  const SizedBox(height: 20),
                ],

                // 7. Free Astrology Tools (All 8)
                _SectionHead(title: 'Free Astrology Tools', actionLabel: 'Open', onAction: () => widget.onNavigateTab(3)),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.5,
                  children: tools.map((t) => GestureDetector(
                    onTap: () => widget.onNavigateTab(3),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
                      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 20),

                // 8. Explore Mandirs (Live MySQL)
                if (data.mandirs.isNotEmpty) ...[
                  const _SectionHead(title: 'Explore Sacred Mandirs'),
                  SizedBox(
                    height: 155,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: data.mandirs.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final m = data.mandirs[i];
                        return Container(
                          width: 185,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                                  child: Image.network((m['image'] ?? '').toString(), width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.temple_hindu, color: Color(0xFFEA580C), size: 32))),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text((m['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                                    Text((m['location'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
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

                // 9. Spiritual Blogs (Live MySQL)
                if (data.blogs.isNotEmpty) ...[
                  const _SectionHead(title: 'Spiritual Wisdom & Blogs'),
                  ...data.blogs.take(4).map((b) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network((b['image'] ?? '').toString(), width: 48, height: 48, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.article_outlined, color: Color(0xFFEA580C), size: 28)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text((b['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                              Text((b['category'] ?? 'Astrology').toString(), style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
                  const SizedBox(height: 16),
                ],

                // 10. Real People. Real Reviews.
                const _SectionHead(title: 'Real People. Real Reviews.'),
                ...reviews.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFED7AA))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('★★★★★  ${r['name']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF9A3412))),
                      const SizedBox(height: 4),
                      Text(r['text']!, style: const TextStyle(fontSize: 12, color: Color(0xFF334155))),
                    ],
                  ),
                )),
                const SizedBox(height: 16),

                // 11. FAQs
                const _SectionHead(title: 'Frequently Asked Questions'),
                ...data.faqs.map((f) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((f['q'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
                      const SizedBox(height: 4),
                      Text((f['a'] ?? '').toString(), style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569))),
                    ],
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

class _SectionHead extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const _SectionHead({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)))),
          if (actionLabel != null && onAction != null)
            GestureDetector(onTap: onAction, child: Text(actionLabel!, style: const TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.w700, fontSize: 12.5))),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFFEA580C))),
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}
