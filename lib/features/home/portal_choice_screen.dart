import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/glass_ui.dart';

class PortalChoiceScreen extends StatelessWidget {
  final ValueChanged<AppWorld> onSelectWorld;

  const PortalChoiceScreen({super.key, required this.onSelectWorld});

  @override
  Widget build(BuildContext context) {
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: AzColors.headerGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AzColors.royalPlum.withValues(alpha: 0.16),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Image.asset('assets/images/logomain.png', height: 24, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Choose Your Sacred Path',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AzColors.textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Switch anytime from the top bar inside the app',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AzColors.textSecondary),
                ),
                const SizedBox(height: 14),

                // Option 1: Astrology Portal
                _PortalCard(
                  badge: 'LIVE VEDIC GUIDANCE',
                  icon: '✨',
                  title: 'Astrology',
                  subtitle: 'Verified Vedic Astrologers, Live Chat & Call, Free Janam Kundli & Ask Pandit Ji.',
                  highlights: const ['Chat & Call', 'Free Kundli', 'Ask Question'],
                  ctaLabel: 'Enter Astrology Home  →',
                  gradient: const [Color(0xFF28183A), Color(0xFF4C1D95)],
                  accentColor: const Color(0xFFFACC15),
                  onTap: () => onSelectWorld(AppWorld.astrology),
                ),
                const SizedBox(height: 12),

                // Option 2: Puja Portal
                _PortalCard(
                  badge: 'TEMPLE SEVA & SANKALP',
                  icon: '🪔',
                  title: 'Puja & Chadhawa',
                  subtitle: 'Book consecrated Temple Pujas in your Gotra, Chadhawa offerings & Prasad.',
                  highlights: const ['19+ Temples', 'Gotra Sankalp', 'Chadhawa'],
                  ctaLabel: 'Enter Puja Home  →',
                  gradient: const [Color(0xFF7C2D12), Color(0xFFEA580C)],
                  accentColor: const Color(0xFFFEF08A),
                  onTap: () => onSelectWorld(AppWorld.puja),
                ),
                const SizedBox(height: 14),

                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AzColors.borderLight),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.verified_user_rounded, size: 16, color: AzColors.emerald),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '50,000+ Devotees • 100% Private & Secure Payments',
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PortalCard extends StatelessWidget {
  final String badge;
  final String icon;
  final String title;
  final String subtitle;
  final List<String> highlights;
  final String ctaLabel;
  final List<Color> gradient;
  final Color accentColor;
  final VoidCallback onTap;

  const _PortalCard({
    required this.badge,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.highlights,
    required this.ctaLabel,
    required this.gradient,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradient),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withValues(alpha: 0.22),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(badge, style: TextStyle(color: accentColor, fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
                ),
                Text(icon, style: const TextStyle(fontSize: 22)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.3),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11.8, color: Colors.white.withValues(alpha: 0.88), height: 1.38),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: highlights
                  .map((h) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: Text(h, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                ctaLabel,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: gradient.first),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
