import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = ['❤️ Love & Relationships', '💍 Marriage', '💼 Career & Job', '💰 Wealth & Money', '🏠 Vastu', '🌿 Health'];
    final calculators = [
      '📜 Janam Kundli',
      '❤️ Matchmaking',
      '🪐 Sade Sati',
      '🌙 Moon Sign',
      '⭐ Nakshatra',
      '🔢 Numerology',
      '👶 Baby Name',
      '💘 Love / FLAMES',
    ];
    final astrologers = [
      {'name': 'Acharya Radhika', 'skills': 'Vedic, Kundli, Marriage', 'exp': '9 yrs', 'rate': '₹21/min'},
      {'name': 'Pt. Raghav Sharma', 'skills': 'Career, Vastu, Numerology', 'exp': '12 yrs', 'rate': '₹25/min'},
      {'name': 'Jyotish Meera Joshi', 'skills': 'Love, Tarot, Prashna', 'exp': '8 yrs', 'rate': '₹19/min'},
    ];
    final mandirs = ['Kashi Vishwanath', 'Mahakaleshwar Ujjain', 'Trimbakeshwar', 'Kamakhya Devi'];
    final blogs = [
      'How to Read Your Janam Kundli in 5 Minutes',
      'Shani Sade Sati 2026-2027: Signs & Remedies',
      'Manglik Dosh: Myths vs Vedic Reality',
    ];
    final faqs = [
      {'q': 'How do I chat or call an Astrologer?', 'a': 'Recharge your Wallet via UPI/Card and tap Chat or Call on any online astrologer.'},
      {'q': 'Is my consultation 100% private?', 'a': 'Yes, all chats, calls, and Kundli details are encrypted and confidential.'},
      {'q': 'Are Free Kundli & Calculators accurate?', 'a': 'Yes, all charts use authentic Vedic Lahiri Ayanamsa calculations.'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('AstroZiva')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Hero Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF28183A), Color(0xFF3F1A52)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('✨ YOUR STARS. YOUR STORY.', style: TextStyle(color: Color(0xFFFACC15), fontWeight: FontWeight.bold, fontSize: 12)),
                SizedBox(height: 8),
                Text("Talk to India's Best Vedic Astrologers", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                SizedBox(height: 6),
                Text('Instant Chat, Call, Free Janam Kundli & Accurate Predictions', style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 2. Trust Stats Strip
          Row(
            children: const [
              Expanded(child: _StatBox(value: '10K+', label: 'Consultations')),
              SizedBox(width: 8),
              Expanded(child: _StatBox(value: '100%', label: 'Verified')),
              SizedBox(width: 8),
              Expanded(child: _StatBox(value: '4.9★', label: 'User Rating')),
            ],
          ),
          const SizedBox(height: 20),

          // 3. Quick Services
          const _SectionTitle('Quick Services'),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.55,
            children: const [
              _ToolCard(icon: Icons.chat_bubble_outline, title: 'Chat with Astrologer'),
              _ToolCard(icon: Icons.call_outlined, title: 'Call Astrologer'),
              _ToolCard(icon: Icons.auto_awesome, title: 'Free Janam Kundli'),
              _ToolCard(icon: Icons.favorite_outline, title: 'Kundli Matching'),
            ],
          ),
          const SizedBox(height: 20),

          // 4. Life Guidance Categories
          const _SectionTitle('Life Guidance Categories'),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Chip(
                label: Text(categories[i], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 5. Top Online Astrologers
          const _SectionTitle('Top Online Astrologers'),
          ...astrologers.map((a) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a['name']!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 3),
                      Text('${a['skills']} • ${a['exp']} • ${a['rate']}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEA580C), foregroundColor: Colors.white),
                  child: const Text('Chat'),
                ),
              ],
            ),
          )),
          const SizedBox(height: 12),

          // 6. Free Astrology Calculators
          const _SectionTitle('Free Astrology Calculators'),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.3,
            children: calculators.map((c) => Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(c, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            )).toList(),
          ),
          const SizedBox(height: 20),

          // 7. Sacred Mandirs & Temples
          const _SectionTitle('Sacred Mandirs & Temples'),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: mandirs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Chip(
                label: Text('🛕 ${mandirs[i]}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                backgroundColor: const Color(0xFFFFF7ED),
                side: const BorderSide(color: Color(0xFFFED7AA)),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 8. Spiritual Blogs
          const _SectionTitle('Spiritual Blogs & Wisdom'),
          ...blogs.map((b) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text('📖 $b', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          )),
          const SizedBox(height: 20),

          // 9. FAQs
          const _SectionTitle('Frequently Asked Questions'),
          ...faqs.map((f) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f['q']!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(height: 4),
                Text(f['a']!, style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFFEA580C))),
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final IconData icon;
  final String title;
  const _ToolCard({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFEA580C), size: 28),
          const SizedBox(height: 8),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        ],
      ),
    );
  }
}
