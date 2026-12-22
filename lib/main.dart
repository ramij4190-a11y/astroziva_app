import 'dart:ui';
import 'package:flutter/material.dart';
import 'core/app_data.dart';
import 'core/app_updater.dart';
import 'core/auth_service.dart';
import 'core/glass_ui.dart';
import 'core/notification_service.dart';
import 'features/home/home_screen.dart';
import 'features/home/portal_choice_screen.dart';
import 'features/astrologers/astrologers_screen.dart';
import 'features/puja/puja_home_screen.dart';
import 'features/puja/pujas_list_screen.dart';
import 'features/puja/chadhawa_screen.dart';
import 'features/puja/puja_temples_screen.dart';
import 'features/tools/mandirs_blogs_screen.dart';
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
          secondary: AzColors.saffronDeep,
          surface: AzColors.surfaceWhite,
        ),
        scaffoldBackgroundColor: AzColors.bgCanvas,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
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
                    colors: [Color(0xFFFFFFFF), Color(0xFFFFEDD5)],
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
                    border: Border.all(color: const Color(0xFF1E293B), width: 6),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF1E293B).withValues(alpha: 0.14), blurRadius: 36, offset: const Offset(0, 16)),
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

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  AppWorld? _world;
  int _index = 0;
  String _pujaFilter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (SyncRepository.testLoader == null) {
      AuthService.init();
      NotificationService.startMonitoring();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppUpdater.checkForUpdate(context);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && SyncRepository.testLoader == null) {
      NotificationService.checkNow(notifyNew: true);
    }
  }

  void _switchWorld(AppWorld next) {
    if (_world == next) return;
    setState(() {
      _world = next;
      if (_index != 4) _index = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_world == null) {
      return PortalChoiceScreen(
        onSelectWorld: (w) => setState(() {
          _world = w;
          _index = 0;
        }),
      );
    }

    final isPuja = _world == AppWorld.puja;
    final screens = isPuja
        ? [
            PujaHomeScreen(
              onNavigateTab: (i) => setState(() => _index = i),
              onSwitchWorld: _switchWorld,
              onSelectCategory: (cat) => setState(() {
                _pujaFilter = cat;
                _index = 1;
              }),
            ),
            PujasListScreen(activeWorld: _world, onSwitchWorld: _switchWorld, initialFilter: _pujaFilter),
            ChadhawaScreen(activeWorld: _world, onSwitchWorld: _switchWorld),
            PujaTemplesScreen(
              activeWorld: _world,
              onSwitchWorld: _switchWorld,
              onExplorePujas: () => setState(() {
                _pujaFilter = 'All';
                _index = 1;
              }),
            ),
            WalletScreen(activeWorld: _world, onSwitchWorld: _switchWorld),
          ]
        : [
            HomeScreen(onNavigateTab: (i) => setState(() => _index = i), activeWorld: _world, onSwitchWorld: _switchWorld),
            AstrologersScreen(activeWorld: _world, onSwitchWorld: _switchWorld),
            MandirsBlogsScreen(activeWorld: _world, onSwitchWorld: _switchWorld),
            KundliScreen(
              activeWorld: _world,
              onSwitchWorld: _switchWorld,
              onConsultAstrologer: () => setState(() => _index = 1),
            ),
            WalletScreen(activeWorld: _world, onSwitchWorld: _switchWorld),
          ];

    final navItems = isPuja
        ? const [
            {'icon': Icons.home_rounded, 'label': 'Puja'},
            {'icon': Icons.temple_hindu_rounded, 'label': 'All Pujas'},
            {'icon': Icons.local_florist_rounded, 'label': 'Chadhawa'},
            {'icon': Icons.location_city_rounded, 'label': 'Temples'},
            {'icon': Icons.account_balance_wallet_rounded, 'label': 'Wallet'},
          ]
        : const [
            {'icon': Icons.home_rounded, 'label': 'Home'},
            {'icon': Icons.people_alt_rounded, 'label': 'Astros'},
            {'icon': Icons.temple_hindu_rounded, 'label': 'Mandirs'},
            {'icon': Icons.auto_awesome_rounded, 'label': 'Kundli'},
            {'icon': Icons.account_balance_wallet_rounded, 'label': 'Wallet'},
          ];

    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: AzColors.borderLight, width: 1)),
          boxShadow: [
            BoxShadow(
              color: AzColors.saffron.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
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
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      decoration: active
                          ? BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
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
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item['label'] as String,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                                  color: active ? AzColors.saffron : const Color(0xFF64748B),
                                ),
                              ),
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
    );
  }
}
