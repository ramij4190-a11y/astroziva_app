import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/auth_service.dart';
import '../../core/glass_ui.dart';
import '../astrologer_portal/astrologer_login_screen.dart';
import '../auth/login_screen.dart';

class PortalChoiceScreen extends StatefulWidget {
  final ValueChanged<AppWorld> onSelectWorld;

  const PortalChoiceScreen({super.key, required this.onSelectWorld});

  @override
  State<PortalChoiceScreen> createState() => _PortalChoiceScreenState();
}

class _PortalChoiceScreenState extends State<PortalChoiceScreen> with TickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final AnimationController _ambientCtrl;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 850))..forward();
    _ambientCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _ambientCtrl.dispose();
    super.dispose();
  }

  Widget _stagger(double start, double end, Widget child) {
    final anim = CurvedAnimation(parent: _entryCtrl, curve: Interval(start, end, curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(anim),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF28183A),
              Color(0xFF2D1A42),
              Color(0xFF1F112E),
            ],
          ),
        ),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _ambientCtrl,
              builder: (_, __) => CustomPaint(
                size: MediaQuery.of(context).size,
                painter: _CosmicBackdropPainter(progress: _ambientCtrl.value),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _stagger(
                        0.0,
                        0.38,
                        Center(
                          child: Image.asset(
                            'assets/images/logobanner.png',
                            height: 40,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Cute Animated Sacred Diya & Lotus Character
                      _stagger(
                        0.10,
                        0.55,
                        Center(
                          child: AnimatedBuilder(
                            animation: _ambientCtrl,
                            builder: (_, __) {
                              final t = _ambientCtrl.value;
                              final floatY = math.sin(t * 2 * math.pi) * 5.0;
                              final isBlinking = t > 0.72 && t < 0.78;
                              return Transform.translate(
                                offset: Offset(0, floatY),
                                child: SizedBox(
                                  width: 136,
                                  height: 118,
                                  child: CustomPaint(
                                    painter: _CuteSpiritualDiyaPainter(
                                      progress: t,
                                      isBlinking: isBlinking,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      _stagger(
                        0.24,
                        0.66,
                        Column(
                          children: [
                            const Text(
                              'Namaste 🙏',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Choose your sacred path',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.82),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 1. Astrology Card
                      _stagger(
                        0.36,
                        0.80,
                        _CutePortalCard(
                          emoji: '✨',
                          title: 'Astrology',
                          subtitle: 'Vedic astrologers & free Kundli',
                          iconBg: const Color(0xFFFFF7ED),
                          onTap: () => widget.onSelectWorld(AppWorld.astrology),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 2. Puja & Chadhawa Card
                      _stagger(
                        0.50,
                        0.92,
                        _CutePortalCard(
                          emoji: '🪔',
                          title: 'Puja & Chadhawa',
                          subtitle: 'Temple puja, sankalp & prasad',
                          iconBg: const Color(0xFFFFEDD5),
                          onTap: () => widget.onSelectWorld(AppWorld.puja),
                        ),
                      ),
                      const SizedBox(height: 22),

                      _stagger(
                        0.66,
                        1.0,
                        ValueListenableBuilder<AzUser?>(
                          valueListenable: AuthService.currentUser,
                          builder: (context, user, _) {
                            return Column(
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      if (user == null) {
                                        ensureLoggedIn(context);
                                      } else {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                                        );
                                      }
                                    },
                                    icon: Icon(
                                      user == null ? Icons.phone_android_rounded : Icons.verified_user_rounded,
                                      size: 20,
                                    ),
                                    label: Text(
                                      user == null
                                          ? 'Login with Phone Number'
                                          : 'Hi ${user.name.isNotEmpty ? user.name : user.phone} • Account',
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: user == null
                                          ? AzColors.saffron
                                          : Colors.white.withValues(alpha: 0.16),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Center(
                                  child: TextButton(
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const AstrologerLoginScreen()),
                                    ),
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.white.withValues(alpha: 0.10),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                                    ),
                                    child: const Text(
                                      'Astrologer Partner Login  ›',
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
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
    );
  }
}

class _CosmicBackdropPainter extends CustomPainter {
  final double progress;
  _CosmicBackdropPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final haloPaint1 = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFFEA580C).withValues(alpha: 0.20), Colors.transparent],
      ).createShader(Rect.fromCircle(center: Offset(size.width * 0.85, size.height * 0.14), radius: 150));
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.14), 150, haloPaint1);

    final haloPaint2 = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFFF9AE10).withValues(alpha: 0.14), Colors.transparent],
      ).createShader(Rect.fromCircle(center: Offset(size.width * 0.15, size.height * 0.86), radius: 155));
    canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.86), 155, haloPaint2);

    final stars = [
      Offset(size.width * 0.16, size.height * 0.18),
      Offset(size.width * 0.82, size.height * 0.23),
      Offset(size.width * 0.18, size.height * 0.74),
      Offset(size.width * 0.85, size.height * 0.78),
    ];
    for (int i = 0; i < stars.length; i++) {
      final twinkle = 0.25 + 0.55 * (0.5 + 0.5 * math.sin(progress * 2 * math.pi + i * 1.3));
      canvas.drawCircle(stars[i], 2.0, Paint()..color = const Color(0xFFF9AE10).withValues(alpha: twinkle));
    }
  }

  @override
  bool shouldRepaint(covariant _CosmicBackdropPainter oldDelegate) => oldDelegate.progress != progress;
}

class _CuteSpiritualDiyaPainter extends CustomPainter {
  final double progress;
  final bool isBlinking;

  _CuteSpiritualDiyaPainter({required this.progress, required this.isBlinking});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 12;

    // 1. Warm sacred diya aura
    final aura = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFACC15).withValues(alpha: 0.34),
          const Color(0xFFEA580C).withValues(alpha: 0.14),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy - 8), radius: 58));
    canvas.drawCircle(Offset(cx, cy - 8), 58, aura);

    // 2. Gentle swaying sacred flame above the diya
    final sway = math.sin(progress * 2 * math.pi) * 2.2;
    final outerFlame = Path()
      ..moveTo(cx, cy - 16)
      ..quadraticBezierTo(cx - 14, cy - 30, cx + sway, cy - 50)
      ..quadraticBezierTo(cx + 14, cy - 30, cx, cy - 16)
      ..close();
    canvas.drawPath(
      outerFlame,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xFFEA580C), Color(0xFFF9AE10), Color(0xFFFDE047)],
        ).createShader(Rect.fromLTWH(cx - 14, cy - 50, 28, 34)),
    );

    final innerFlame = Path()
      ..moveTo(cx, cy - 18)
      ..quadraticBezierTo(cx - 6, cy - 27, cx + sway * 0.6, cy - 38)
      ..quadraticBezierTo(cx + 6, cy - 27, cx, cy - 18)
      ..close();
    canvas.drawPath(innerFlame, Paint()..color = const Color(0xFFFFFBEB));

    // 3. Cute lotus petal cradle behind/under diya
    final petalPaint = Paint()..color = const Color(0xFFFED7AA).withValues(alpha: 0.92);
    for (final angle in [-0.52, 0.52]) {
      canvas.save();
      canvas.translate(cx, cy + 16);
      canvas.rotate(angle);
      canvas.drawOval(Rect.fromCenter(center: Offset(angle < 0 ? -18 : 18, -6), width: 28, height: 15), petalPaint);
      canvas.restore();
    }

    // 4. Cute chubby terracotta-gold Diya bowl
    final bowlPath = Path()
      ..moveTo(cx - 42, cy - 10)
      ..quadraticBezierTo(cx, cy - 2, cx + 42, cy - 10)
      ..quadraticBezierTo(cx + 38, cy + 28, cx, cy + 30)
      ..quadraticBezierTo(cx - 38, cy + 28, cx - 42, cy - 10)
      ..close();
    canvas.drawPath(
      bowlPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF9AE10), Color(0xFFEA580C), Color(0xFFC2410C)],
        ).createShader(Rect.fromLTWH(cx - 42, cy - 10, 84, 40)),
    );

    // Decorative golden rim on diya
    canvas.drawPath(
      Path()
        ..moveTo(cx - 42, cy - 10)
        ..quadraticBezierTo(cx, cy - 2, cx + 42, cy - 10),
      Paint()
        ..color = const Color(0xFFFDE047)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // 5. Cute little saffron-red Tilak between eyes
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 2), width: 3.4, height: 6.2),
      Paint()..color = const Color(0xFFFFFBEB),
    );

    // 6. Rosy cheeks
    final cheekPaint = Paint()..color = const Color(0xFFFDA4AF).withValues(alpha: 0.55);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - 20, cy + 13), width: 9, height: 5.5), cheekPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + 20, cy + 13), width: 9, height: 5.5), cheekPaint);

    // 7. Blinking cute eyes
    if (isBlinking) {
      final blinkPaint = Paint()
        ..color = const Color(0xFF28183A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(Rect.fromCenter(center: Offset(cx - 12, cy + 7), width: 9, height: 5), 0, math.pi, false, blinkPaint);
      canvas.drawArc(Rect.fromCenter(center: Offset(cx + 12, cy + 7), width: 9, height: 5), 0, math.pi, false, blinkPaint);
    } else {
      final eyeFill = Paint()..color = const Color(0xFF28183A);
      canvas.drawCircle(Offset(cx - 12, cy + 7), 4.0, eyeFill);
      canvas.drawCircle(Offset(cx + 12, cy + 7), 4.0, eyeFill);
      canvas.drawCircle(Offset(cx - 10.7, cy + 5.7), 1.4, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(cx + 13.3, cy + 5.7), 1.4, Paint()..color = Colors.white);
    }

    // 8. Cute happy smile
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy + 13), width: 12, height: 8),
      0.15 * math.pi,
      0.70 * math.pi,
      false,
      Paint()
        ..color = const Color(0xFF28183A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CuteSpiritualDiyaPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isBlinking != isBlinking;
}

class _CutePortalCard extends StatefulWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color iconBg;
  final VoidCallback onTap;

  const _CutePortalCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.iconBg,
    required this.onTap,
  });

  @override
  State<_CutePortalCard> createState() => _CutePortalCardState();
}

class _CutePortalCardState extends State<_CutePortalCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFFED7AA), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.20),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: widget.iconBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(widget.emoji, style: const TextStyle(fontSize: 26)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AzColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        fontSize: 12.8,
                        fontWeight: FontWeight.w600,
                        color: AzColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  gradient: AzColors.brandGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
