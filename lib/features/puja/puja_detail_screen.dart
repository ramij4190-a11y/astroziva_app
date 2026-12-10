import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';
import 'book_puja_sheet.dart';

class PujaDetailScreen extends StatefulWidget {
  final int pujaId;
  final Map<String, dynamic>? initialSummary;

  const PujaDetailScreen({super.key, required this.pujaId, this.initialSummary});

  @override
  State<PujaDetailScreen> createState() => _PujaDetailScreenState();
}

class _PujaDetailScreenState extends State<PujaDetailScreen> {
  late Future<Map<String, dynamic>> _future;
  int? _selectedPackageId;
  bool _includePrasad = false;
  bool _expandStory = false;
  int _galleryIndex = 0;

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchPujaDetail(widget.pujaId);
  }

  IconData _benefitIcon(String rawIcon) {
    final lower = rawIcon.toLowerCase();
    if (lower.contains('shield')) return Icons.verified_user_rounded;
    if (lower.contains('fire') || lower.contains('flame')) return Icons.local_fire_department_rounded;
    if (lower.contains('sun')) return Icons.wb_sunny_rounded;
    if (lower.contains('house') || lower.contains('home')) return Icons.home_rounded;
    if (lower.contains('heart')) return Icons.favorite_rounded;
    if (lower.contains('star') || lower.contains('sparkle')) return Icons.auto_awesome_rounded;
    return Icons.spa_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: buildAzHeader(showBack: true, subtitle: '• Sacred Puja'),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snap) {
            final p = (snap.data?['puja'] as Map<String, dynamic>?) ?? widget.initialSummary ?? <String, dynamic>{};
            final pkgs = (snap.data?['packages'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
            final howItWorks = (snap.data?['how_it_works'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
            final faqs = (snap.data?['faqs'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];

            if (_selectedPackageId == null && pkgs.isNotEmpty) {
              _selectedPackageId = (pkgs.first['id'] as num?)?.toInt();
            }
            final selectedPkg = pkgs.cast<Map<String, dynamic>?>().firstWhere(
                  (pk) => (pk?['id'] as num?)?.toInt() == _selectedPackageId,
                  orElse: () => pkgs.isNotEmpty ? pkgs.first : null,
                );

            final prasadAvail = p['is_prasad_available'] == true;
            final prasadFee = ((p['prasad_delivery_fee'] ?? 0) as num).toInt();
            final basePrice = ((selectedPkg?['price'] ?? p['price'] ?? 351) as num).toInt();
            final total = basePrice + (_includePrasad && prasadAvail ? prasadFee : 0);

            final gallery = (p['gallery'] as List?)?.map((e) => e.toString()).where((e) => e.isNotEmpty).toList() ??
                [(p['image'] ?? '').toString()].where((e) => e.isNotEmpty).toList();
            final avatars = (p['devotee_avatars'] as List?)?.map((e) => e.toString()).where((e) => e.isNotEmpty).toList() ?? [];
            final benefitsList = (p['benefits_list'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
            final descText = (p['description'] ?? '').toString().trim();

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                    children: [
                      // 1. Hero Gallery Carousel with Glass Badges
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          children: [
                            SizedBox(
                              height: 224,
                              width: double.infinity,
                              child: PageView.builder(
                                itemCount: gallery.isEmpty ? 1 : gallery.length,
                                onPageChanged: (i) => setState(() => _galleryIndex = i),
                                itemBuilder: (_, i) {
                                  final img = gallery.isEmpty ? '' : gallery[i];
                                  return Image.network(
                                    img,
                                    height: 224,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      height: 224,
                                      width: double.infinity,
                                      color: const Color(0xFFFFF7ED),
                                      child: const Center(child: Icon(Icons.temple_hindu, size: 54, color: AzColors.saffron)),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Positioned(
                              left: 12,
                              bottom: 12,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                                    color: Colors.black.withValues(alpha: 0.62),
                                    child: Text(
                                      '📅 ${p['event_date'] ?? 'Muhurat Open'}',
                                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 12,
                              top: 12,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    color: const Color(0xFF064E3B).withValues(alpha: 0.78),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.circle, size: 7, color: Color(0xFF34D399)),
                                        SizedBox(width: 5),
                                        Text('Limited Slots', style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (gallery.length > 1)
                              Positioned(
                                right: 12,
                                bottom: 14,
                                child: Row(
                                  children: List.generate(
                                    gallery.length,
                                    (idx) => Container(
                                      width: _galleryIndex == idx ? 16 : 6,
                                      height: 6,
                                      margin: const EdgeInsets.only(left: 4),
                                      decoration: BoxDecoration(
                                        color: _galleryIndex == idx ? AzColors.saffron : Colors.white.withValues(alpha: 0.65),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 2. Title + Temple + Social Proof Trust Card
                      GlassCard(
                        borderRadius: 22,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: const Color(0xFFFED7AA)),
                              ),
                              child: Text(
                                (p['deity'] ?? 'Vedic Deity').toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AzColors.saffron),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              (p['name'] ?? '').toString(),
                              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AzColors.textPrimary, height: 1.25),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.location_on_outlined, size: 16, color: AzColors.saffron),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    '${p['temple_name'] ?? ''} • ${p['temple_location'] ?? ''}',
                                    style: const TextStyle(fontSize: 12.5, color: AzColors.textSecondary, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(height: 1, color: AzColors.borderLight),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                if (avatars.isNotEmpty)
                                  SizedBox(
                                    width: 78,
                                    height: 28,
                                    child: Stack(
                                      children: List.generate(
                                        avatars.length.clamp(0, 4),
                                        (i) => Positioned(
                                          left: i * 16.0,
                                          child: Container(
                                            width: 28,
                                            height: 28,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.white, width: 2),
                                            ),
                                            child: ClipOval(
                                              child: Image.network(
                                                avatars[i],
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => Container(color: const Color(0xFFFFEDD5), child: const Icon(Icons.person, size: 14, color: AzColors.saffron)),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (p['devotee_count'] ?? '1,420+ Verified Devotees').toString(),
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                                      ),
                                      Text(
                                        '★★★★★ ${p['rating'] ?? '4.9'}/5 Trust Rating',
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFD97706)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _guaranteeChip(Icons.front_hand_rounded, 'Name & Gotra Sankalp', AzColors.saffron),
                                _guaranteeChip(Icons.videocam_rounded, 'WhatsApp Video', const Color(0xFF0284C7)),
                                _guaranteeChip(
                                  prasadAvail ? Icons.inventory_2_rounded : Icons.workspace_premium_rounded,
                                  prasadAvail ? 'Prasad Delivery' : 'Digital Certificate',
                                  AzColors.emerald,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // 3. Seva Packages with Variation Images (just like website)
                      if (pkgs.isNotEmpty) ...[
                        const SectionHeader(title: 'Select Seva Package', subtitle: 'Choose Individual, Partner or Family Sankalp'),
                        ...pkgs.map((pk) {
                          final id = (pk['id'] as num?)?.toInt();
                          final active = id == _selectedPackageId;
                          final count = (pk['participants'] as num?)?.toInt() ?? 1;
                          final badge = (pk['badge'] ?? '').toString().trim();
                          final pkgImg = (pk['image'] ?? '').toString();
                          final incList = (pk['inclusions_list'] as List?)?.map((e) => e.toString()).toList() ?? [];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GlassCard(
                              borderRadius: 20,
                              tint: active ? const Color(0xFFFFF7ED) : Colors.white.withValues(alpha: 0.92),
                              borderColor: active ? AzColors.saffron : AzColors.borderLight,
                              padding: const EdgeInsets.all(12),
                              onTap: () => setState(() => _selectedPackageId = id),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: Image.network(
                                          pkgImg,
                                          width: 68,
                                          height: 68,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                            width: 68,
                                            height: 68,
                                            color: const Color(0xFFFFEDD5),
                                            child: const Center(child: Icon(Icons.groups_rounded, color: AzColors.saffron, size: 28)),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        left: 4,
                                        bottom: 4,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(alpha: 0.72),
                                            borderRadius: BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            '$count ${count == 1 ? 'Person' : 'People'}',
                                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                (pk['name'] ?? '').toString(),
                                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: AzColors.textPrimary),
                                              ),
                                            ),
                                            if (badge.isNotEmpty)
                                              Container(
                                                margin: const EdgeInsets.only(left: 6),
                                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AzColors.saffron,
                                                  borderRadius: BorderRadius.circular(999),
                                                ),
                                                child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 5),
                                        if (incList.isNotEmpty)
                                          Wrap(
                                            spacing: 5,
                                            runSpacing: 4,
                                            children: incList.take(3).map((item) => Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(color: AzColors.borderLight),
                                                  ),
                                                  child: Text('✓ $item', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AzColors.textSecondary)),
                                                )).toList(),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text('₹${pk['price']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AzColors.saffron)),
                                      const SizedBox(height: 6),
                                      Icon(
                                        active ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                        color: active ? AzColors.saffron : AzColors.textMuted,
                                        size: 22,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],

                      // 4. Optional Prasad Delivery Toggle
                      if (prasadAvail)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: GlassCard(
                            borderRadius: 18,
                            tint: _includePrasad ? const Color(0xFFECFDF5) : Colors.white.withValues(alpha: 0.9),
                            borderColor: _includePrasad ? AzColors.emerald : AzColors.borderLight,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            child: SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              activeThumbColor: AzColors.saffron,
                              title: Text('Include Temple Prasad (+₹$prasadFee)', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                              subtitle: const Text('Blessed Prasad box delivered to your home', style: TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                              value: _includePrasad,
                              onChanged: (v) => setState(() => _includePrasad = v),
                            ),
                          ),
                        ),

                      // 5. Divine Benefits (Parsed cleanly — NO raw JSON)
                      if (benefitsList.isNotEmpty) ...[
                        const SectionHeader(title: 'Divine Blessings & Benefits', subtitle: 'Why devotees perform this sacred Seva'),
                        ...benefitsList.map((b) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GlassCard(
                                borderRadius: 18,
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF7ED),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: const Color(0xFFFED7AA)),
                                      ),
                                      child: Icon(_benefitIcon((b['icon'] ?? '').toString()), color: AzColors.saffron, size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text((b['title'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AzColors.textPrimary)),
                                          if ((b['desc'] ?? '').toString().isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text((b['desc'] ?? '').toString(), style: const TextStyle(fontSize: 12.5, height: 1.45, color: AzColors.textSecondary)),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )),
                        const SizedBox(height: 8),
                      ],

                      // 6. How Sacred Puja Works (with Step Photos)
                      if (howItWorks.isNotEmpty) ...[
                        const SectionHeader(title: 'How Your Sankalp Works', subtitle: 'Transparent 4-step temple ritual'),
                        SizedBox(
                          height: 176,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: howItWorks.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 10),
                            itemBuilder: (_, i) {
                              final st = howItWorks[i];
                              return GlassCard(
                                width: 186,
                                borderRadius: 18,
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Stack(
                                        children: [
                                          Image.network(
                                            (st['image'] ?? '').toString(),
                                            height: 74,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Container(height: 74, width: double.infinity, color: const Color(0xFFFFF7ED), child: const Center(child: Icon(Icons.temple_hindu, color: AzColors.saffron))),
                                          ),
                                          Positioned(
                                            left: 6,
                                            top: 6,
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              alignment: Alignment.center,
                                              decoration: const BoxDecoration(color: AzColors.saffron, shape: BoxShape.circle),
                                              child: Text('${st['step'] ?? (i + 1)}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text((st['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AzColors.textPrimary)),
                                    const SizedBox(height: 3),
                                    Text((st['desc'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, height: 1.3, color: AzColors.textSecondary)),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],

                      // 7. About Puja (Clean Collapsible Card)
                      if (descText.isNotEmpty)
                        GlassCard(
                          borderRadius: 20,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Puja Vidhi & Significance', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                              const SizedBox(height: 8),
                              Text(
                                descText,
                                maxLines: _expandStory ? null : 6,
                                overflow: _expandStory ? TextOverflow.visible : TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, height: 1.55, color: AzColors.textSecondary),
                              ),
                              if (descText.length > 260) ...[
                                const SizedBox(height: 6),
                                GestureDetector(
                                  onTap: () => setState(() => _expandStory = !_expandStory),
                                  child: Text(
                                    _expandStory ? 'Show less ▲' : 'Read full significance ▼',
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AzColors.saffron),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                      // 8. Frequently Asked Questions
                      if (faqs.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        const SectionHeader(title: 'Devotee Questions (FAQs)'),
                        ...faqs.map((f) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: GlassCard(
                                borderRadius: 16,
                                padding: EdgeInsets.zero,
                                child: ExpansionTile(
                                  tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                                  childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                                  shape: const Border(),
                                  title: Text((f['q'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AzColors.textPrimary)),
                                  children: [
                                    Text((f['a'] ?? '').toString(), style: const TextStyle(fontSize: 12.5, height: 1.45, color: AzColors.textSecondary)),
                                  ],
                                ),
                              ),
                            )),
                      ],
                    ],
                  ),
                ),

                // Sticky Conversion Bottom Bar
                ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        border: const Border(top: BorderSide(color: AzColors.borderLight)),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    (selectedPkg?['name'] ?? 'Sacred Seva').toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary),
                                  ),
                                  Text(
                                    '₹$total',
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AzColors.textPrimary),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 6,
                              child: SaffronGlowButton(
                                icon: Icons.temple_hindu_rounded,
                                label: 'Book Sankalp  →',
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                onTap: () => showBookPujaSheet(
                                  context,
                                  puja: p,
                                  selectedPackage: selectedPkg,
                                  includePrasad: _includePrasad && prasadAvail,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _guaranteeChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
