import 'package:flutter/material.dart';
import 'features/home/home_screen.dart';
import 'features/astrologers/astrologers_screen.dart';
import 'features/mall/mall_screen.dart';
import 'features/kundli/kundli_screen.dart';
import 'features/wallet/wallet_screen.dart';

void main() {
  runApp(const AstroZivaApp());
}

class AstroZivaApp extends StatelessWidget {
  const AstroZivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AstroZiva',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFEA580C),
          primary: const Color(0xFFEA580C),
          secondary: const Color(0xFF28183A),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAF8F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF28183A),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      // Responsive Mobile Viewport Media Query:
      // Shows authentic 412px phone frame on desktop browsers, full edge-to-edge on real phones!
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 500) {
              return Container(
                color: const Color(0xFF0F172A),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Container(
                  width: 412,
                  height: constraints.maxHeight - 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: const Color(0xFF334155), width: 6),
                    boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 30, spreadRadius: 4)],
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

    return Scaffold(
      body: screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Astrologers'),
          NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), selectedIcon: Icon(Icons.shopping_bag), label: 'Mall'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'Kundli'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'Wallet'),
        ],
      ),
    );
  }
}
