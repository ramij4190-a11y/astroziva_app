import 'package:flutter/material.dart';

class KundliScreen extends StatefulWidget {
  const KundliScreen({super.key});

  @override
  State<KundliScreen> createState() => _KundliScreenState();
}

class _KundliScreenState extends State<KundliScreen> {
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _placeCtrl = TextEditingController();
  String? _result;
  String _activeTool = 'Free Janam Kundli';

  final List<Map<String, String>> _tools = const [
    {'title': 'Free Janam Kundli', 'icon': '📜', 'desc': 'Lagna, Moon Sign, Nakshatra & Doshas'},
    {'title': 'Kundli Matching', 'icon': '❤️', 'desc': '36-Point Ashta Koota Guna Milan'},
    {'title': 'Moon Sign (Rashi)', 'icon': '🌙', 'desc': 'Instant Chandra Rashi Calculator'},
    {'title': 'Shani Sade Sati', 'icon': '🪐', 'desc': 'Check Saturn 7.5-yr Transit Phase'},
    {'title': 'Baby Names', 'icon': '👶', 'desc': 'Nakshatra & Rashi Akshara Names'},
    {'title': 'Numerology', 'icon': '🔢', 'desc': 'Mulank & Bhagyank by DOB'},
    {'title': 'Lucky Color', 'icon': '🎨', 'desc': 'Best Planetary Colors for You'},
    {'title': 'Love / FLAMES', 'icon': '💘', 'desc': 'Name Compatibility Check'},
  ];

  void _calculate() {
    final name = _nameCtrl.text.trim().isEmpty ? 'Devotee' : _nameCtrl.text.trim();
    final dob = _dobCtrl.text.trim().isEmpty ? '2000-01-01' : _dobCtrl.text.trim();
    final place = _placeCtrl.text.trim().isEmpty ? 'New Delhi, India' : _placeCtrl.text.trim();
    final rashis = ['Mesha (Aries)', 'Vrishabha (Taurus)', 'Mithuna (Gemini)', 'Karka (Cancer)', 'Simha (Leo)', 'Kanya (Virgo)', 'Tula (Libra)', 'Vrishchika (Scorpio)', 'Dhanu (Sagittarius)', 'Makara (Capricorn)', 'Kumbha (Aquarius)', 'Meena (Pisces)'];
    final nakshatras = ['Ashwini', 'Rohini', 'Mrigashira', 'Pushya', 'Magha', 'Hasta', 'Swati', 'Anuradha', 'Shravana', 'Revati'];
    final seed = (name.length + dob.hashCode).abs();
    setState(() {
      _result = '$_activeTool Summary for $name ($place):\n• Moon Sign (Rashi): ${rashis[seed % rashis.length]}\n• Janma Nakshatra: ${nakshatras[seed % nakshatras.length]}\n• Lucky Day: Thursday / Monday\n• For full 36-page Dasha & Remedy analysis, consult our Vedic Astrologers.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Free Kundli & Tools')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const Text('All 8 Free Astrology Tools', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          SizedBox(
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _tools.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final t = _tools[i];
                final active = t['title'] == _activeTool;
                return GestureDetector(
                  onTap: () => setState(() { _activeTool = t['title']!; _result = null; }),
                  child: Container(
                    width: 138,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFFEA580C) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: active ? const Color(0xFFEA580C) : const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(t['icon']!, style: const TextStyle(fontSize: 18)),
                        const SizedBox(height: 4),
                        Text(t['title']!, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5, color: active ? Colors.white : Colors.black87)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_activeTool, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _dobCtrl, decoration: const InputDecoration(labelText: 'Date of Birth (YYYY-MM-DD)', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _placeCtrl, decoration: const InputDecoration(labelText: 'Birth Place (City, India)', border: OutlineInputBorder())),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _calculate,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEA580C), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: Text('Generate $_activeTool'),
                ),
                if (_result != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFED7AA))),
                    child: Text(_result!, style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF1E293B))),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
