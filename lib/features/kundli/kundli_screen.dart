import 'package:flutter/material.dart';
import '../../core/glass_ui.dart';

class KundliScreen extends StatefulWidget {
  final AppWorld? activeWorld;
  final ValueChanged<AppWorld>? onSwitchWorld;

  const KundliScreen({super.key, this.activeWorld, this.onSwitchWorld});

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
    {'title': 'Free Janam Kundli', 'icon': '📜'},
    {'title': 'Kundli Matching', 'icon': '❤️'},
    {'title': 'Moon Sign (Rashi)', 'icon': '🌙'},
    {'title': 'Shani Sade Sati', 'icon': '🪐'},
    {'title': 'Baby Names', 'icon': '👶'},
    {'title': 'Numerology', 'icon': '🔢'},
    {'title': 'Lucky Color', 'icon': '🎨'},
    {'title': 'Love / FLAMES', 'icon': '💘'},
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
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(
        subtitle: '• Free Tools',
        activeWorld: widget.activeWorld,
        onSwitchWorld: widget.onSwitchWorld,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
        children: [
          const SectionHeader(title: 'All 8 Free Astrology Tools'),
          SizedBox(
            height: 86,
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              itemCount: _tools.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final t = _tools[i];
                final active = t['title'] == _activeTool;
                return GlassCard(
                  width: 138,
                  borderRadius: 16,
                  tint: active ? const Color(0xFFFFF7ED) : Colors.white,
                  borderColor: active ? AzColors.saffron : const Color(0xFFE2E8F0),
                  padding: const EdgeInsets.all(10),
                  onTap: () => setState(() { _activeTool = t['title']!; _result = null; }),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(t['icon']!, style: const TextStyle(fontSize: 19)),
                      const SizedBox(height: 5),
                      Text(t['title']!, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5, color: active ? AzColors.saffron : AzColors.textPrimary)),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          GlassCard(
            borderRadius: 20,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_activeTool, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                const SizedBox(height: 12),
                TextField(controller: _nameCtrl, decoration: azInputDecoration('Full Name', icon: Icons.person_outline)),
                const SizedBox(height: 10),
                TextField(controller: _dobCtrl, decoration: azInputDecoration('Date of Birth (YYYY-MM-DD)', icon: Icons.calendar_today_outlined)),
                const SizedBox(height: 10),
                TextField(controller: _placeCtrl, decoration: azInputDecoration('Birth Place (City, India)', icon: Icons.location_on_outlined)),
                const SizedBox(height: 14),
                SaffronGlowButton(
                  label: 'Generate $_activeTool  →',
                  onTap: _calculate,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                if (_result != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFFED7AA))),
                    child: Text(_result!, style: const TextStyle(fontSize: 13, height: 1.55, color: AzColors.textPrimary)),
                  ),
                ],
                const SizedBox(height: 14),
                const Text(
                  'Disclaimer: Vedic astrology tools provide spiritual and traditional guidance only and are not a substitute for licensed medical, legal, or financial advice.',
                  style: TextStyle(fontSize: 11, height: 1.4, color: AzColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
