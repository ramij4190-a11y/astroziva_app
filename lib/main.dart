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
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AzColors.saffron,
          brightness: Brightness.dark,
          primary: AzColors.saffron,
          secondary: AzColors.gold,
          surface: const Color(0xFF150E26),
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
                    radius: 1.2,
                    colors: [Color(0xFF1E1338), Color(0xFF06040C)],
                  ),
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Container(
                  width: 416,
                  height: constraints.maxHeight - 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(38),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.16), width: 4),
                    boxShadow: [
                      BoxShadow(color: AzColors.saffron.withValues(alpha: 0.18), blurRadius: 48, spreadRadius: 2),
                      const BoxShadow(color: Colors.black87, blurRadius: 40, spreadRadius: 8),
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

    final navItems = const [
      {'icon': Icons.home_rounded, 'label': 'Home'},
      {'icon': Icons.people_alt_rounded, 'label': 'Astros'},
      {'icon': Icons.shopping_bag_rounded, 'label': 'Mall'},
      {'icon': Icons.auto_awesome_rounded, 'label': 'Kundli'},
      {'icon': Icons.account_balance_wallet_rounded, 'label': 'Wallet'},
    ];

    return CosmicBackground(
      child: Scaffold(
        extendBody: true,
        backgroundColor: Colors.transparent,
        body: IndexedStack(index: _index, children: screens),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  height: 66,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1F1638).withValues(alpha: 0.85),
                        const Color(0xFF0E091B).withValues(alpha: 0.90),
                      ],
                    ),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 20, offset: const Offset(0, 8)),
                    ],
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
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: active
                                ? BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    gradient: LinearGradient(
                                      colors: [
                                        AzColors.saffron.withValues(alpha: 0.28),
                                        AzColors.amber.withValues(alpha: 0.12),
                                      ],
                                    ),
                                  )
                                : null,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  item['icon'] as IconData,
                                  size: active ? 23 : 21,
                                  color: active ? AzColors.amber : AzColors.textMuted,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item['label'] as String,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                                    color: active ? AzColors.textPrimary : AzColors.textMuted,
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
    );
  }
}
