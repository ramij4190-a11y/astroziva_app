import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';

class AstrologerDetailScreen extends StatefulWidget {
  final int astrologerId;
  final Map<String, dynamic>? initialSummary;

  const AstrologerDetailScreen({super.key, required this.astrologerId, this.initialSummary});

  @override
  State<AstrologerDetailScreen> createState() => _AstrologerDetailScreenState();
}

class _AstrologerDetailScreenState extends State<AstrologerDetailScreen> {
  late Future<Map<String, dynamic>> _future;
  String _selectedDay = 'Today';
  String? _selectedSlot;

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchAstrologerDetail(widget.astrologerId);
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
          final slots = (a['slots'] as List?)?.map((e) => e.toString()).toList() ?? ['11 AM', '12 PM', '1 PM', '2 PM', '3 PM', '4 PM', '5 PM'];
          _selectedSlot ??= slots.isNotEmpty ? slots.first : '11 AM';
          final online = a['is_online'] == true;
          final rate = a['price_per_min'] ?? 15;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(14),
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
                                        color: online ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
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
                              _Metric(label: 'Rating', value: '★ ${a['rating'] ?? 4.9}'),
                              _Metric(label: 'Reviews', value: '${a['reviews_count'] ?? reviews.length}'),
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
                          const SizedBox(height: 8),
                          Text((a['bio'] ?? '').toString(), style: const TextStyle(fontSize: 13, height: 1.55, color: AzColors.textSecondary)),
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
                          const Text('Select Consultation Slot', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                          const SizedBox(height: 10),
                          Row(
                            children: ['Today', 'Tomorrow'].map((d) {
                              final active = _selectedDay == d;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(d, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: active ? Colors.white : AzColors.textPrimary)),
                                  selected: active,
                                  selectedColor: AzColors.royalPlum,
                                  onSelected: (_) => setState(() => _selectedDay = d),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: slots.map((s) {
                              final active = _selectedSlot == s;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedSlot = s),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: active ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: active ? AzColors.saffron : AzColors.borderLight, width: active ? 1.5 : 1),
                                  ),
                                  child: Text(s, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: active ? AzColors.saffron : AzColors.textPrimary)),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 4. Verified Devotee Reviews
                    SectionHeader(title: 'Verified Devotee Reviews (${reviews.length})'),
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
                            final slug = (a['slug'] ?? '').toString().trim();
                            final query = slug.isNotEmpty ? 'slug=${Uri.encodeComponent(slug)}' : 'id=${a['id'] ?? widget.astrologerId}';
                            launchTrustedUrl(context, 'https://www.astroziva.com/astrologer.php?$query');
                          },
                          icon: const Icon(Icons.chat_bubble_outline, size: 18),
                          label: Text('Chat ₹$rate/min'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AzColors.saffron,
                            side: const BorderSide(color: AzColors.saffron, width: 1.5),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SaffronGlowButton(
                          icon: Icons.event_available_rounded,
                          label: 'Book ($_selectedDay ${_selectedSlot ?? ''})',
                          fontSize: 12.5,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          onTap: () {
                            final slug = (a['slug'] ?? '').toString().trim();
                            final query = slug.isNotEmpty ? 'slug=${Uri.encodeComponent(slug)}' : 'id=${a['id'] ?? widget.astrologerId}';
                            launchTrustedUrl(context, 'https://www.astroziva.com/astrologer.php?$query');
                          },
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

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
        Text(label, style: const TextStyle(fontSize: 11, color: AzColors.textMuted)),
      ],
    );
  }
}
