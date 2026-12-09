import 'package:flutter/material.dart';
import '../../core/glass_ui.dart';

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
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Free Kundli & Tools', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 105),
        children: [
          const SectionHeader(title: 'All 8 Free Astrology Tools'),
          SizedBox(
            height: 92,
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              itemCount: _tools.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final t = _tools[i];
                final active = t['title'] == _activeTool;
                return GlassCard(
                  width: 142,
                  borderRadius: 16,
                  tint: active ? AzColors.saffron : Colors.white,
                  padding: const EdgeInsets.all(12),
                  onTap: () => setState(() { _activeTool = t['title']!; _result = null; }),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(t['icon']!, style: const TextStyle(fontSize: 20)),
                      const SizedBox(height: 6),
                      Text(t['title']!, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: active ? AzColors.gold : AzColors.textPrimary)),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          GlassCard(
            borderRadius: 20,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_activeTool, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                const SizedBox(height: 14),
                TextField(controller: _nameCtrl, style: const TextStyle(color: AzColors.textPrimary), decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: _dobCtrl, style: const TextStyle(color: AzColors.textPrimary), decoration: const InputDecoration(labelText: 'Date of Birth (YYYY-MM-DD)', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: _placeCtrl, style: const TextStyle(color: AzColors.textPrimary), decoration: const InputDecoration(labelText: 'Birth Place (City, India)', border: OutlineInputBorder())),
                const SizedBox(height: 16),
                SaffronGlowButton(
                  label: 'Generate $_activeTool  →',
                  onTap: _calculate,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                if (_result != null) ...[
                  const SizedBox(height: 16),
                  GlassCard(
                    borderRadius: 14,
                    tint: AzColors.gold,
                    padding: const EdgeInsets.all(14),
                    child: Text(_result!, style: const TextStyle(fontSize: 13, height: 1.55, color: AzColors.textPrimary)),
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
