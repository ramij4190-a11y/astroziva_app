import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/auth_service.dart';
import '../../core/glass_ui.dart';
import '../auth/login_screen.dart';
import 'book_puja_sheet.dart';
import 'puja_detail_screen.dart';

class PujaHomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;
  final ValueChanged<AppWorld> onSwitchWorld;
  final ValueChanged<String>? onSelectCategory;

  const PujaHomeScreen({
    super.key,
    required this.onNavigateTab,
    required this.onSwitchWorld,
    this.onSelectCategory,
  });

  @override
  State<PujaHomeScreen> createState() => _PujaHomeScreenState();
}

class _PujaHomeScreenState extends State<PujaHomeScreen> {
  late Future<PujaSyncData> _future;
  final ScrollController _pujaScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchPujaHome(forceRefresh: true);
  }

  @override
  void dispose() {
    _pujaScroll.dispose();
    super.dispose();
  }

  void _scrollBy(ScrollController ctrl, double offset) {
    if (!ctrl.hasClients) return;
    final target = (ctrl.offset + offset).clamp(0.0, ctrl.position.maxScrollExtent);
    ctrl.animateTo(target, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final intentions = [
      {'emoji': '🔱', 'label': 'Shiva', 'bg': const Color(0xFFFFF7ED)},
      {'emoji': '🌺', 'label': 'Devi', 'bg': const Color(0xFFFFF1F2)},
      {'emoji': '💰', 'label': 'Wealth', 'bg': const Color(0xFFFEFCE8)},
      {'emoji': '🌿', 'label': 'Health', 'bg': const Color(0xFFF0FDF4)},
      {'emoji': '💍', 'label': 'Marriage', 'bg': const Color(0xFFFDF2F8)},
      {'emoji': '🪐', 'label': 'Navagraha', 'bg': const Color(0xFFEFF6FF)},
      {'emoji': '🙏', 'label': 'Pitra Dosh', 'bg': const Color(0xFFFFF7ED)},
      {'emoji': '🪔', 'label': 'Chadhawa', 'bg': const Color(0xFFFFF7ED)},
    ];

    const steps = [
      {'n': '1', 't': 'Choose Puja & Sankalp', 'd': 'Pick a consecrated temple puja and enter your Name & Gotra.'},
      {'n': '2', 't': 'Live Sanctum Ritual', 'd': 'Verified temple Acharyas chant your Sankalp at the Muhurat.'},
      {'n': '3', 't': 'Video Proof & Prasad', 'd': 'Receive puja proof updates and blessed Prasad delivery.'},
    ];

    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(
        activeWorld: AppWorld.puja,
        onSwitchWorld: widget.onSwitchWorld,
        actions: [
          ValueListenableBuilder<AzUser?>(
            valueListenable: AuthService.currentUser,
            builder: (_, user, __) => GestureDetector(
              onTap: () => widget.onNavigateTab(4),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 11),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_rounded, size: 14, color: Color(0xFFFACC15)),
                    const SizedBox(width: 4),
                    Text(
                      user != null ? '₹${user.walletBalance.toStringAsFixed(0)}' : 'Wallet',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, color: Colors.white),
            onPressed: () {
              if (AuthService.currentUser.value == null) {
                ensureLoggedIn(context);
              } else {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
              }
            },
          ),
        ],
      ),
      body: FutureBuilder<PujaSyncData>(
        future: _future,
        builder: (context, snap) {
          final data = snap.data ?? const PujaSyncData();

          return RefreshIndicator(
            color: AzColors.saffron,
            onRefresh: () async {
              setState(() { _future = SyncRepository.fetchPujaHome(forceRefresh: true); });
            },
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
              children: [
                const QuickLoginBanner(),
                // 1. Glassmorphism Search Pill
                GlassCard(
                  borderRadius: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  onTap: () => widget.onNavigateTab(1),
                  child: const Row(
                    children: [
                      Icon(Icons.search_rounded, color: AzColors.saffron, size: 20),
                      SizedBox(width: 10),
                      Expanded(child: Text('Search Temple Pujas, Chadhawa, Temples...', style: TextStyle(color: AzColors.textMuted, fontSize: 13, fontWeight: FontWeight.w500))),
                      Icon(Icons.tune_rounded, color: AzColors.textSecondary, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Sacred Temples Stories Rail
                if (data.temples.isNotEmpty) ...[
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.temples.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final t = data.temples[i];
                        return GestureDetector(
                          onTap: () => widget.onNavigateTab(1),
                          child: SizedBox(
                            width: 68,
                            child: Column(
                              children: [
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(2.5),
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFEA580C), Color(0xFF7C2D12)]),
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                        child: ClipOval(
                                          child: Image.network(
                                            (t['image'] ?? '').toString(),
                                            width: 54,
                                            height: 54,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => const CircleAvatar(radius: 27, backgroundColor: Color(0xFFFFF7ED), child: Icon(Icons.temple_hindu, color: AzColors.saffron)),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                        decoration: BoxDecoration(color: AzColors.saffron, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.white, width: 1.5)),
                                        child: const Text('DHAM', style: TextStyle(color: Colors.white, fontSize: 7.5, fontWeight: FontWeight.w900)),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text((t['name'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AzColors.textPrimary)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // 3. Signature Editorial Hero Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF28183A), Color(0xFF7C2D12), Color(0xFFEA580C)],
                    ),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF7C2D12).withValues(alpha: 0.24), blurRadius: 22, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)),
                        child: const Text('🪔 SACRED TEMPLE SEVA & SANKALP', style: TextStyle(color: Color(0xFFFEF08A), fontWeight: FontWeight.w800, fontSize: 10)),
                      ),
                      const SizedBox(height: 12),
                      const Text("Book Sacred Temple\nPujas in Your Gotra", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.18, letterSpacing: -0.4)),
                      const SizedBox(height: 8),
                      const Text('Consecrated rituals across Kashi, Ujjain, Baglamukhi & 19+ Dhams with video & Prasad.', style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4)),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SaffronGlowButton(
                            label: 'Explore Pujas  →',
                            onTap: () => widget.onNavigateTab(1),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
                            child: const Text('19+ Temples • 4.9★', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Sacred Intentions Squircle Grid
                const SectionHeader(title: 'Puja by Intention', subtitle: 'Choose your spiritual Sankalp'),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.04,
                  children: intentions.map((c) => GestureDetector(
                    onTap: () {
                      final label = c['label'] as String;
                      if (label == 'Chadhawa') {
                        widget.onNavigateTab(2);
                      } else if (widget.onSelectCategory != null) {
                        widget.onSelectCategory!(label);
                      } else {
                        widget.onNavigateTab(1);
                      }
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c['bg'] as Color,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: const Color(0xFFF6EEE0)),
                          ),
                          child: Text(c['emoji'] as String, style: const TextStyle(fontSize: 21)),
                        ),
                        const SizedBox(height: 5),
                        Text(c['label'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AzColors.textPrimary)),
                      ],
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 16),

                // 5. Upcoming Sacred Pujas Carousel
                Row(
                  children: [
                    const Expanded(child: SectionHeader(title: 'Upcoming Sacred Pujas', subtitle: 'Tap any Puja to book Sankalp inside app')),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_left_rounded, color: AzColors.textSecondary),
                      onPressed: () => _scrollBy(_pujaScroll, -240),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_right_rounded, color: AzColors.saffron),
                      onPressed: () => _scrollBy(_pujaScroll, 240),
                    ),
                  ],
                ),
                if (snap.connectionState == ConnectionState.waiting && data.pujas.isEmpty)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                else
                  SizedBox(
                    height: 256,
                    child: ListView.separated(
                      controller: _pujaScroll,
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.pujas.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final p = data.pujas[i];
                        return GlassCard(
                          width: 236,
                          borderRadius: 22,
                          padding: EdgeInsets.zero,
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => PujaDetailScreen(pujaId: (p['id'] as num?)?.toInt() ?? 0, initialSummary: p),
                          )),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                                child: Stack(
                                  children: [
                                    Image.network(
                                      (p['image'] ?? '').toString(),
                                      height: 118,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(height: 118, width: double.infinity, color: const Color(0xFFFFF7ED), child: const Center(child: Icon(Icons.temple_hindu, color: AzColors.saffron, size: 36))),
                                    ),
                                    Positioned(
                                      left: 8,
                                      top: 8,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(999),
                                        child: BackdropFilter(
                                          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            color: Colors.black.withValues(alpha: 0.55),
                                            child: Text('📅 ${p['event_date'] ?? ''}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text((p['name'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AzColors.textPrimary, height: 1.25)),
                                      Text('📍 ${p['temple_name'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AzColors.textSecondary)),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('From ₹${p['price']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.saffron)),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(colors: [Color(0xFFEA580C), Color(0xFFF97316)]),
                                              borderRadius: BorderRadius.circular(999),
                                            ),
                                            child: const Text('Book Seva', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 20),

                // 6. Sacred Chadhawa Offerings Carousel
                if (data.chadhawas.isNotEmpty) ...[
                  SectionHeader(title: 'Sacred Chadhawa Seva', subtitle: 'Offer flowers, deep & prasad at holy shrines', actionLabel: 'All', onAction: () => widget.onNavigateTab(2)),
                  SizedBox(
                    height: 190,
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: data.chadhawas.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final c = data.chadhawas[i];
                        return GlassCard(
                          width: 170,
                          borderRadius: 18,
                          padding: const EdgeInsets.all(10),
                          onTap: () => showBookChadhawaSheet(context, chadhawa: c),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  (c['image'] ?? '').toString(),
                                  height: 82,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(height: 82, width: double.infinity, color: const Color(0xFFFFF7ED), child: const Center(child: Icon(Icons.local_florist, color: AzColors.saffron))),
                                ),
                              ),
                              Text((c['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AzColors.textPrimary)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('₹${c['price']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AzColors.saffron)),
                                  const Text('Offer ›', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5, color: AzColors.royalPlum)),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // 7. How Sacred Puja Works (Glassmorphism Steps)
                const SectionHeader(title: 'How Sacred Puja Works'),
                ...steps.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    borderRadius: 16,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFFEA580C), Color(0xFFF97316)]),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(s['n']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s['t']!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                              const SizedBox(height: 2),
                              Text(s['d']!, style: const TextStyle(fontSize: 12, color: AzColors.textSecondary, height: 1.35)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
                const SizedBox(height: 10),

                // 8. Puja FAQs
                if (data.faqs.isNotEmpty) ...[
                  const SectionHeader(title: 'Puja FAQs'),
                  ...data.faqs.map((f) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      borderRadius: 16,
                      padding: EdgeInsets.zero,
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          iconColor: AzColors.saffron,
                          collapsedIconColor: AzColors.textSecondary,
                          title: Text((f['q'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AzColors.textPrimary)),
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                              child: Text((f['a'] ?? '').toString(), style: const TextStyle(fontSize: 12.5, color: AzColors.textSecondary, height: 1.5)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
