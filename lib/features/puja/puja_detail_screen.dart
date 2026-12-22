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

  void _openBooking(BuildContext context, Map<String, dynamic> p, Map<String, dynamic>? selectedPkg) {
    showBookPujaSheet(
      context,
      puja: p,
      selectedPackage: selectedPkg,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: buildAzHeader(showBack: true, subtitle: '• Puja Details'),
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
            final slotsFull = p['is_slots_full'] == true || p['slots_full'] == true;
            final basePrice = ((selectedPkg?['price'] ?? p['price'] ?? 351) as num).toInt();
            final total = basePrice;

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
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
                    children: [
                      // 1. Hero Gallery Carousel with Clean Scrim & Readable Badges
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          children: [
                            SizedBox(
                              height: 232,
                              width: double.infinity,
                              child: PageView.builder(
                                itemCount: gallery.isEmpty ? 1 : gallery.length,
                                onPageChanged: (i) => setState(() => _galleryIndex = i),
                                itemBuilder: (_, i) {
                                  final img = gallery.isEmpty ? '' : gallery[i];
                                  return Image.network(
                                    img,
                                    height: 232,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      height: 232,
                                      width: double.infinity,
                                      color: AzColors.surfaceWarm,
                                      child: const Center(child: Icon(Icons.temple_hindu, size: 56, color: AzColors.saffron)),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Positioned.fill(
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.black.withValues(alpha: 0.12),
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.58),
                                      ],
                                      stops: const [0.0, 0.45, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 12,
                              bottom: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.72),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.calendar_month_rounded, size: 14, color: AzColors.amberGold),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${p['event_date'] ?? 'Puja Date Open'}',
                                      style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              right: 12,
                              top: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                decoration: BoxDecoration(
                                  color: slotsFull
                                      ? Colors.red.shade800.withValues(alpha: 0.88)
                                      : const Color(0xFF065F46).withValues(alpha: 0.88),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      size: 8,
                                      color: slotsFull ? const Color(0xFFFCA5A5) : const Color(0xFF34D399),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      slotsFull ? 'All Slots Booked' : 'Bookings Open',
                                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (gallery.length > 1)
                              Positioned(
                                right: 12,
                                bottom: 16,
                                child: Row(
                                  children: List.generate(
                                    gallery.length,
                                    (idx) => Container(
                                      width: _galleryIndex == idx ? 18 : 7,
                                      height: 7,
                                      margin: const EdgeInsets.only(left: 4),
                                      decoration: BoxDecoration(
                                        color: _galleryIndex == idx ? AzColors.saffron : Colors.white.withValues(alpha: 0.72),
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

                      // 2. Clear Title, Temple & Trust Overview Card
                      GlassCard(
                        borderRadius: 22,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                              decoration: BoxDecoration(
                                color: AzColors.surfaceWarm,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AzColors.borderAccent),
                              ),
                              child: Text(
                                (p['deity'] ?? 'Sacred Vedic Puja').toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AzColors.saffronDeep),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              (p['name'] ?? '').toString(),
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: AzColors.textPrimary,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(Icons.location_on_rounded, size: 18, color: AzColors.saffron),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${p['temple_name'] ?? 'Sacred Temple'} • ${p['temple_location'] ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AzColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Divider(height: 1, color: AzColors.borderLight),
                            const SizedBox(height: 14),
                            // Devotee Trust Row
                            Row(
                              children: [
                                if (avatars.isNotEmpty)
                                  SizedBox(
                                    width: 82,
                                    height: 30,
                                    child: Stack(
                                      children: List.generate(
                                        avatars.length.clamp(0, 4),
                                        (i) => Positioned(
                                          left: i * 17.0,
                                          child: Container(
                                            width: 30,
                                            height: 30,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.white, width: 2),
                                            ),
                                            child: ClipOval(
                                              child: Image.network(
                                                avatars[i],
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => Container(
                                                  color: AzColors.peachWash,
                                                  child: const Icon(Icons.person, size: 15, color: AzColors.saffron),
                                                ),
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
                                        (p['devotee_count'] ?? '1,420+ Devotees Participated').toString(),
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '★ ${p['rating'] ?? '4.9'}/5 Rated by Devotees',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFD97706)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            // 3 Clear Promises in Simple Language
                            _promiseRow(
                              Icons.record_voice_over_rounded,
                              'Pandit ji will chant your Name & Gotra during Puja',
                              AzColors.saffronDeep,
                            ),
                            const SizedBox(height: 8),
                            _promiseRow(
                              Icons.videocam_rounded,
                              'Puja video proof will be sent directly on your WhatsApp',
                              const Color(0xFF0369A1),
                            ),
                            const SizedBox(height: 8),
                            _promiseRow(
                              prasadAvail ? Icons.inventory_2_rounded : Icons.verified_rounded,
                              prasadAvail
                                  ? 'Optional Temple Prasad Box delivery to your home'
                                  : 'Official Sankalp confirmation on WhatsApp',
                              AzColors.emerald,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 3. Simple 3-Step Booking Guide (Reassuring for 30+ / first-time users)
                      GlassCard(
                        borderRadius: 18,
                        tint: AzColors.surfaceWarm,
                        borderColor: AzColors.borderAccent,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'How to Book in 3 Easy Steps',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AzColors.royalPlum),
                            ),
                            SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(child: _MiniStepBadge(num: '1', label: 'Pick Package')),
                                Icon(Icons.chevron_right_rounded, size: 18, color: AzColors.saffron),
                                Expanded(child: _MiniStepBadge(num: '2', label: 'Enter Name')),
                                Icon(Icons.chevron_right_rounded, size: 18, color: AzColors.saffron),
                                Expanded(child: _MiniStepBadge(num: '3', label: 'Pay Safely')),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // 4. Step 1: Choose Puja Package (Spacious, high-contrast cards)
                      if (pkgs.isNotEmpty) ...[
                        const Text(
                          'Step 1: Choose Who This Puja Is For',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Tap any option below, then press Book Puja Now.',
                          style: TextStyle(fontSize: 13, color: AzColors.textSecondary, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 12),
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
                              tint: active ? AzColors.surfaceWarm : Colors.white.withValues(alpha: 0.96),
                              borderColor: active ? AzColors.saffron : AzColors.borderLight,
                              padding: const EdgeInsets.all(14),
                              onTap: () => setState(() => _selectedPackageId = id),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: Image.network(
                                          pkgImg,
                                          width: 58,
                                          height: 58,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                            width: 58,
                                            height: 58,
                                            color: AzColors.peachWash,
                                            child: const Center(child: Icon(Icons.groups_rounded, color: AzColors.saffron, size: 28)),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    (pk['name'] ?? '').toString(),
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.w800,
                                                      fontSize: 16,
                                                      color: AzColors.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                                if (badge.isNotEmpty) ...[
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: AzColors.saffron,
                                                      borderRadius: BorderRadius.circular(999),
                                                    ),
                                                    child: Text(
                                                      badge,
                                                      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'For $count ${count == 1 ? 'Person' : 'Family Members'}',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: AzColors.saffronDeep,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '₹${pk['price']}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 19,
                                              color: AzColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Icon(
                                            active ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                            color: active ? AzColors.saffron : AzColors.textMuted,
                                            size: 24,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  if (incList.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    const Divider(height: 1, color: AzColors.borderLight),
                                    const SizedBox(height: 10),
                                    ...incList.take(4).map(
                                          (item) => Padding(
                                            padding: const EdgeInsets.only(bottom: 5),
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Padding(
                                                  padding: EdgeInsets.only(top: 2),
                                                  child: Icon(Icons.check_circle_outline_rounded, size: 15, color: AzColors.emerald),
                                                ),
                                                const SizedBox(width: 7),
                                                Expanded(
                                                  child: Text(
                                                    item,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w600,
                                                      color: AzColors.textSecondary,
                                                      height: 1.35,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 6),
                      ],

                      // 5. Benefits of This Puja (Readable, conversational cards)
                      if (benefitsList.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          () {
                            final raw = (p['deity'] ?? '').toString().trim();
                            final short = raw.split(RegExp(r'[,(|–—]')).first.trim();
                            return 'Benefits of ${short.isNotEmpty ? short : 'This'} Puja';
                          }(),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Why devotees book this sacred ritual',
                          style: TextStyle(fontSize: 13, color: AzColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        ...benefitsList.map((b) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GlassCard(
                                borderRadius: 18,
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: AzColors.surfaceWarm,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: AzColors.borderAccent),
                                      ),
                                      child: Icon(_benefitIcon((b['icon'] ?? '').toString()), color: AzColors.saffron, size: 22),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            (b['title'] ?? '').toString(),
                                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AzColors.textPrimary),
                                          ),
                                          if ((b['desc'] ?? '').toString().isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              (b['desc'] ?? '').toString(),
                                              style: const TextStyle(fontSize: 13.5, height: 1.45, color: AzColors.textSecondary),
                                            ),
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

                      // 6. How Puja Happens (Clear vertical steps — no squinting!)
                      if (howItWorks.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'How Your Puja Happens',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Simple & transparent temple process',
                          style: TextStyle(fontSize: 13, color: AzColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        ...howItWorks.asMap().entries.map((entry) {
                          final i = entry.key;
                          final st = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: GlassCard(
                              borderRadius: 18,
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Stack(
                                      children: [
                                        Image.network(
                                          (st['image'] ?? '').toString(),
                                          width: 72,
                                          height: 72,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                            width: 72,
                                            height: 72,
                                            color: AzColors.surfaceWarm,
                                            child: const Center(child: Icon(Icons.temple_hindu, color: AzColors.saffron)),
                                          ),
                                        ),
                                        Positioned(
                                          left: 5,
                                          top: 5,
                                          child: Container(
                                            width: 22,
                                            height: 22,
                                            alignment: Alignment.center,
                                            decoration: const BoxDecoration(color: AzColors.saffron, shape: BoxShape.circle),
                                            child: Text(
                                              '${st['step'] ?? (i + 1)}',
                                              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (st['title'] ?? '').toString(),
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AzColors.textPrimary),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          (st['desc'] ?? '').toString(),
                                          style: const TextStyle(fontSize: 13.5, height: 1.4, color: AzColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 8),
                      ],

                      // 7. About Puja (Readable Card)
                      if (descText.isNotEmpty)
                        GlassCard(
                          borderRadius: 20,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'About This Puja',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                descText,
                                maxLines: _expandStory ? null : 6,
                                overflow: _expandStory ? TextOverflow.visible : TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 14, height: 1.55, color: AzColors.textSecondary),
                              ),
                              if (descText.length > 260) ...[
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () => setState(() => _expandStory = !_expandStory),
                                  child: Text(
                                    _expandStory ? 'Show less ▲' : 'Read full details ▼',
                                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AzColors.saffron),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                      // 8. Frequently Asked Questions
                      if (faqs.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        const Text(
                          'Common Questions',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                        ),
                        const SizedBox(height: 10),
                        ...faqs.map((f) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GlassCard(
                                borderRadius: 16,
                                padding: EdgeInsets.zero,
                                child: ExpansionTile(
                                  tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                  childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                                  shape: const Border(),
                                  title: Text(
                                    (f['q'] ?? '').toString(),
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: AzColors.textPrimary),
                                  ),
                                  children: [
                                    Text(
                                      (f['a'] ?? '').toString(),
                                      style: const TextStyle(fontSize: 13.5, height: 1.5, color: AzColors.textSecondary),
                                    ),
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
                        color: Colors.white.withValues(alpha: 0.96),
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
                                    (selectedPkg?['name'] ?? 'Puja Booking').toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary),
                                  ),
                                  Text(
                                    '₹$total',
                                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AzColors.textPrimary),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 6,
                              child: slotsFull
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade300,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        'All Slots Booked',
                                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Colors.black54),
                                      ),
                                    )
                                  : SaffronGlowButton(
                                      icon: Icons.temple_hindu_rounded,
                                      label: 'Book Puja Now  →',
                                      padding: const EdgeInsets.symmetric(vertical: 15),
                                      onTap: () => _openBooking(context, p, selectedPkg),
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

  Widget _promiseRow(IconData icon, String text, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              text,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AzColors.textPrimary, height: 1.35),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniStepBadge extends StatelessWidget {
  final String num;
  final String label;

  const _MiniStepBadge({required this.num, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AzColors.borderAccent),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 18,
            height: 18,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AzColors.saffron, shape: BoxShape.circle),
            child: Text(num, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
