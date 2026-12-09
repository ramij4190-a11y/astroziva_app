import 'dart:ui';
import 'package:flutter/material.dart';
import 'core/glass_ui.dart';
import 'features/home/home_screen.dart';
import 'features/astrologers/astrologers_screen.dart';
import 'features/mall/mall_screen.dart';
import 'features/kundli/kundli_screen.dart';
import 'features/wallet/wallet_screen.dart';

void main() {
  runApp(const AstroZivaApp());
}

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}

class AstroZivaApp extends StatelessWidget {
  const AstroZivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AstroZiva',
      debugShowCheckedModeBanner: false,
      scrollBehavior: AppScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AzColors.saffron,
          brightness: Brightness.light,
          primary: AzColors.saffron,
          secondary: AzColors.royalPlum,
          surface: AzColors.surfaceWhite,
        ),
        scaffoldBackgroundColor: Colors.transparent,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: AzColors.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 500) {
              return Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.15,
                    colors: [Color(0xFFFFFFFF), Color(0xFFE2E8F0)],
                  ),
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Container(
                  width: 414,
                  height: constraints.maxHeight - 32,
                  decoration: BoxDecoration(
                    color: AzColors.bgCanvas,
                    borderRadius: BorderRadius.circular(38),
                    border: Border.all(color: const Color(0xFF0F172A), width: 6),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.16), blurRadius: 42, offset: const Offset(0, 18)),
                      BoxShadow(color: AzColors.saffron.withValues(alpha: 0.08), blurRadius: 28, spreadRadius: 2),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: child,
                ),
              );
            }
            return child ?? const SizedBox.shrink();
          },
        );
      },
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onNavigateTab: (i) => setState(() => _index = i)),
      const AstrologersScreen(),
      const MallScreen(),
      const KundliScreen(),
      const WalletScreen(),
    ];

    const navItems = [
      {'icon': Icons.home_rounded, 'label': 'Home'},
      {'icon': Icons.people_alt_rounded, 'label': 'Astros'},
      {'icon': Icons.shopping_bag_rounded, 'label': 'Mall'},
      {'icon': Icons.auto_awesome_rounded, 'label': 'Kundli'},
      {'icon': Icons.account_balance_wallet_rounded, 'label': 'Wallet'},
    ];

    return LightAmbientBackground(
      child: Scaffold(
        extendBody: true,
        backgroundColor: Colors.transparent,
        body: IndexedStack(index: _index, children: screens),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.10),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      color: Colors.white.withValues(alpha: 0.92),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(navItems.length, (i) {
                        final active = _index == i;
                        final item = navItems[i];
                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _index = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              decoration: active
                                  ? BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),
                                      color: const Color(0xFFFFF7ED),
                                    )
                                  : null,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    item['icon'] as IconData,
                                    size: active ? 22 : 20,
                                    color: active ? AzColors.saffron : const Color(0xFF64748B),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item['label'] as String,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                                      color: active ? AzColors.saffron : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
