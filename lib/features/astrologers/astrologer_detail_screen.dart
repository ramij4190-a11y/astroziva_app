import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';
import 'book_consultation_sheet.dart';
import 'user_live_chat_screen.dart';

class AstrologerDetailScreen extends StatefulWidget {
  final int astrologerId;
  final Map<String, dynamic>? initialSummary;
  final bool scrollToReviews;

  const AstrologerDetailScreen({
    super.key,
    required this.astrologerId,
    this.initialSummary,
    this.scrollToReviews = false,
  });

  @override
  State<AstrologerDetailScreen> createState() => _AstrologerDetailScreenState();
}

class _AstrologerDetailScreenState extends State<AstrologerDetailScreen> {
  late Future<Map<String, dynamic>> _future;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _reviewsKey = GlobalKey();
  String _selectedDay = 'Today';
  String? _selectedSlot;
  bool _initializedSlot = false;
  bool _bioExpanded = false;

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchAstrologerDetail(widget.astrologerId);
    if (widget.scrollToReviews) {
      _future.whenComplete(() {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _scrollToReviews();
        });
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToReviews() {
    final ctx = _reviewsKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(showBack: true, subtitle: '• Acharya Profile'),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          final a = (snap.data?['astrologer'] as Map<String, dynamic>?) ?? widget.initialSummary ?? <String, dynamic>{};
          final reviews = (snap.data?['reviews'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
          final slots = parseAstrologerSlots(a);
          if (!_initializedSlot) {
            _initializedSlot = true;
            final todayFree = slots.where((s) => !isConsultationSlotPast(s, 0)).toList();
            if (todayFree.isNotEmpty) {
              _selectedDay = 'Today';
              _selectedSlot = todayFree.first;
            } else {
              _selectedDay = 'Tomorrow';
              _selectedSlot = slots.isNotEmpty ? slots.first : null;
            }
          }
          final dayOffset = _selectedDay == 'Tomorrow' ? 1 : 0;
          if (_selectedSlot != null && isConsultationSlotPast(_selectedSlot!, dayOffset)) {
            final free = slots.where((s) => !isConsultationSlotPast(s, dayOffset)).toList();
            _selectedSlot = free.isNotEmpty ? free.first : null;
          }
          final allTodayPast = dayOffset == 0 && slots.every((s) => isConsultationSlotPast(s, 0));
          final online = a['is_online'] == true;
          final rate = a['price_per_min'] ?? 15;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                    // 1. Profile Hero Card
                    GlassCard(
                      borderRadius: 22,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Stack(
                                children: [
                                  ClipOval(
                                    child: Image.network(
                                      (a['image'] ?? '').toString(),
                                      width: 82,
                                      height: 82,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const CircleAvatar(radius: 41, backgroundColor: Color(0xFFFFF7ED), child: Icon(Icons.person, color: AzColors.saffron, size: 36)),
                                    ),
                                  ),
                                  const Positioned(right: 0, bottom: 0, child: Icon(Icons.verified, color: Color(0xFF0284C7), size: 22)),
                                ],
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: online ? const Color(0xFFDCFCE7) : const Color(0xFFFFF7ED),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(online ? '● Online - Ready to Chat' : 'Available for Booking', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: online ? AzColors.emerald : AzColors.textSecondary)),
                                    ),
                                    const SizedBox(height: 6),
                                    Text((a['name'] ?? '').toString(), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                                    Text((a['designation'] ?? a['specialty'] ?? '').toString(), style: const TextStyle(fontSize: 12.5, color: AzColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Divider(height: 1, color: AzColors.borderLight),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _Metric(label: 'Rating', value: '★ ${a['rating'] ?? 4.9}', onTap: _scrollToReviews),
                              _Metric(label: 'Reviews ›', value: '${a['reviews_count'] ?? reviews.length}', onTap: _scrollToReviews),
                              _Metric(label: 'Experience', value: formatExp(a['experience'])),
                              _Metric(label: 'Fee', value: '₹$rate/m'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 2. Specialties & Languages
                    GlassCard(
                      borderRadius: 18,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('About Acharya', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                          const SizedBox(height: 6),
                          Text('Specialty: ${a['specialty'] ?? 'Vedic Astrology'}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.saffron)),
                          const SizedBox(height: 3),
                          Text('Languages: ${a['languages'] ?? 'Hindi, English'}', style: const TextStyle(fontSize: 12.5, color: AzColors.textSecondary)),
                          if ((a['bio'] ?? '').toString().trim().isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _ExpandableBio(
                              bio: (a['bio'] ?? '').toString().trim(),
                              expanded: _bioExpanded,
                              onToggle: () => setState(() => _bioExpanded = !_bioExpanded),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 3. Book Consultation Slot (Interactive like website)
                    GlassCard(
                      borderRadius: 18,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Select Consultation Slot',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                                ),
                              ),
                              if (_selectedSlot != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AzColors.surfaceWarm,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: AzColors.borderAccent),
                                  ),
                                  child: Text(
                                    '$_selectedDay • $_selectedSlot',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AzColors.saffronDeep),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: ['Today', 'Tomorrow'].asMap().entries.map((entry) {
                              final idx = entry.key;
                              final d = entry.value;
                              final active = _selectedDay == d;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(right: idx == 0 ? 8 : 0),
                                  child: GestureDetector(
                                    onTap: () => setState(() {
                                      _selectedDay = d;
                                      final nextOffset = d == 'Tomorrow' ? 1 : 0;
                                      if (_selectedSlot == null || isConsultationSlotPast(_selectedSlot!, nextOffset)) {
                                        final free = slots.where((s) => !isConsultationSlotPast(s, nextOffset)).toList();
                                        _selectedSlot = free.isNotEmpty ? free.first : null;
                                      }
                                    }),
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: active ? AzColors.royalPlum : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: active ? AzColors.royalPlum : AzColors.borderLight,
                                          width: active ? 1.5 : 1,
                                        ),
                                      ),
                                      child: Text(
                                        d,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.5,
                                          color: active ? Colors.white : AzColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 10),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: slots.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              mainAxisExtent: 40,
                            ),
                            itemBuilder: (_, idx) {
                              final s = slots[idx];
                              final isPast = isConsultationSlotPast(s, dayOffset);
                              final active = !isPast && _selectedSlot == s;
                              return GestureDetector(
                                onTap: isPast ? null : () => setState(() => _selectedSlot = s),
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: isPast
                                        ? const Color(0xFFF1F5F9)
                                        : (active ? AzColors.surfaceWarm : Colors.white),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isPast
                                          ? const Color(0xFFE2E8F0)
                                          : (active ? AzColors.saffron : AzColors.borderLight),
                                      width: active ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Text(
                                    s,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      decoration: isPast ? TextDecoration.lineThrough : null,
                                      color: isPast
                                          ? AzColors.textMuted
                                          : (active ? AzColors.saffronDeep : AzColors.textPrimary),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          if (allTodayPast) ...[
                            const SizedBox(height: 8),
                            const Text(
                              "Today's slots have already passed. Please choose Tomorrow.",
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AzColors.textMuted),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 4. Verified Devotee Reviews
                    SectionHeader(key: _reviewsKey, title: 'Verified Devotee Reviews (${reviews.length})'),
                    if (snap.connectionState == ConnectionState.waiting)
                      const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
                    else if (reviews.isEmpty)
                      const GlassCard(child: Text('5.0★ Rated Acharya — Be the first to review after your session.', style: TextStyle(color: AzColors.textSecondary)))
                    else
                      ...reviews.map((r) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: GlassCard(
                              borderRadius: 16,
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 15,
                                        backgroundColor: const Color(0xFFFFF7ED),
                                        child: Text(((r['name'] ?? 'D').toString())[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, color: AzColors.saffron)),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text((r['name'] ?? 'Devotee').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AzColors.textPrimary)),
                                            Text((r['date'] ?? '').toString(), style: const TextStyle(fontSize: 10.5, color: AzColors.textMuted)),
                                          ],
                                        ),
                                      ),
                                      Text('★ ${r['rating'] ?? 5}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AzColors.gold)),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text((r['text'] ?? '').toString(), style: const TextStyle(fontSize: 12.5, height: 1.45, color: AzColors.textSecondary)),
                                ],
                              ),
                            ),
                          )),
                    const SizedBox(height: 10),
                    const Text(
                      'Astrology consultations provide traditional spiritual insight only and do not substitute professional medical, legal, or financial advice.',
                      style: TextStyle(fontSize: 11, height: 1.4, color: AzColors.textMuted),
                    ),
                    ],
                  ),
                ),
              ),

              // Sticky Action Footer (Chat + Book Session)
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: AzColors.borderLight)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (online) {
                              startInstantLiveChat(context, a);
                            } else {
                              showBookConsultationSheet(
                                context,
                                a,
                                initialMode: 'Chat',
                                initialDateLabel: _selectedSlot == null ? 'Tomorrow' : _selectedDay,
                                initialSlot: _selectedSlot ?? (slots.isNotEmpty ? slots.first : null),
                              );
                            }
                          },
                          icon: Icon(online ? Icons.chat_rounded : Icons.chat_bubble_outline, size: 17),
                          label: Text(
                            online ? 'Live Chat ₹$rate/m' : 'Chat ₹$rate/min',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: online ? AzColors.emerald : AzColors.saffron,
                            side: BorderSide(color: online ? AzColors.emerald : AzColors.saffron, width: 1.5),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
                            minimumSize: const Size(0, 44),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SaffronGlowButton(
                          icon: Icons.event_available_rounded,
                          label: _selectedSlot != null ? 'Book ($_selectedDay $_selectedSlot)' : 'Book Tomorrow',
                          fontSize: 12.5,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          onTap: () => showBookConsultationSheet(
                            context,
                            a,
                            initialMode: 'Audio Call',
                            initialDateLabel: _selectedSlot == null ? 'Tomorrow' : _selectedDay,
                            initialSlot: _selectedSlot ?? (slots.isNotEmpty ? slots.first : null),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ExpandableBio extends StatelessWidget {
  final String bio;
  final bool expanded;
  final VoidCallback onToggle;

  const _ExpandableBio({
    required this.bio,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    const bioStyle = TextStyle(fontSize: 13, height: 1.55, color: AzColors.textSecondary);
    return LayoutBuilder(
      builder: (context, constraints) {
        final tp = TextPainter(
          text: TextSpan(text: bio, style: bioStyle),
          maxLines: 3,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final hasOverflow = tp.didExceedMaxLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topLeft,
              child: Text(
                bio,
                maxLines: expanded ? null : 3,
                overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                style: bioStyle,
              ),
            ),
            if (hasOverflow) ...[
              const SizedBox(height: 6),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onToggle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        expanded ? 'Read less' : 'Read more',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AzColors.saffron,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        size: 17,
                        color: AzColors.saffron,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _Metric({required this.label, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: onTap != null ? FontWeight.w700 : FontWeight.w500,
              color: onTap != null ? AzColors.saffron : AzColors.textMuted,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: content,
      ),
    );
  }
}
