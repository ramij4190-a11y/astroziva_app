import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';
import 'astrologer_detail_screen.dart';
import 'book_consultation_sheet.dart';
import 'user_live_chat_screen.dart';

class AstrologersScreen extends StatefulWidget {
  final AppWorld? activeWorld;
  final ValueChanged<AppWorld>? onSwitchWorld;

  const AstrologersScreen({super.key, this.activeWorld, this.onSwitchWorld});

  @override
  State<AstrologersScreen> createState() => _AstrologersScreenState();
}

class _AstrologersScreenState extends State<AstrologersScreen> {
  late Future<AstroZivaSyncData> _future;
  String _filter = 'All';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchHome();
  }

  void _openConsultSheet(Map<String, dynamic> a, String mode) {
    if (mode == 'Chat') {
      if (a['is_online'] == true) {
        startInstantLiveChat(context, a);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Astrologer is offline for Live Chat. Please Book Consultation instead.')),
        );
      }
      return;
    }
    showBookConsultationSheet(context, a, initialMode: 'Audio Call');
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'Online Now', 'Vedic', 'Tarot', 'Love', 'Career', 'Business', 'Marriage', 'Vastu'];

    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(
        subtitle: '• Astrologers',
        activeWorld: widget.activeWorld,
        onSwitchWorld: widget.onSwitchWorld,
      ),
      body: FutureBuilder<AstroZivaSyncData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data?.astrologers ?? [];
          final filtered = all.where((a) {
            final name = (a['name'] ?? '').toString().toLowerCase();
            final spec = '${a['specialty'] ?? ''} ${a['designation'] ?? ''}'.toLowerCase();
            final matchesSearch = _search.isEmpty || name.contains(_search) || spec.contains(_search);
            final matchesFilter = _filter == 'All' ||
                (_filter == 'Online Now' && a['is_online'] == true) ||
                spec.contains(_filter.toLowerCase());
            return matchesSearch && matchesFilter;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: GlassCard(
                  borderRadius: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v.toLowerCase().trim()),
                    style: const TextStyle(color: AzColors.textPrimary),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: AzColors.saffron),
                      hintText: 'Search by astrologer name or skill...',
                      hintStyle: TextStyle(color: AzColors.textMuted),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  scrollDirection: Axis.horizontal,
                  itemCount: filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final f = filters[i];
                    final active = f == _filter;
                    return GestureDetector(
                      onTap: () => setState(() => _filter = f),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: active ? const LinearGradient(colors: [Color(0xFFEA580C), Color(0xFFF97316)]) : null,
                          color: active ? null : Colors.white,
                          border: Border.all(color: active ? Colors.transparent : const Color(0xFFF6EEE0)),
                        ),
                        child: Text(f, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: active ? Colors.white : AzColors.textSecondary)),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final a = filtered[i];
                    final online = a['is_online'] == true;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        borderRadius: 18,
                        padding: const EdgeInsets.all(14),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => AstrologerDetailScreen(astrologerId: (a['id'] as int?) ?? 0, initialSummary: a),
                        )),
                        child: Row(
                          children: [
                            ClipOval(
                              child: Image.network(
                                (a['image'] ?? '').toString(),
                                width: 62,
                                height: 62,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const CircleAvatar(radius: 31, backgroundColor: Color(0xFFFFF7ED), child: Icon(Icons.person, color: AzColors.saffron)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: Text((a['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AzColors.textPrimary))),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: online ? const Color(0xFFDCFCE7) : const Color(0xFFFFF7ED),
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(online ? '● Online' : 'Booking', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: online ? AzColors.emerald : AzColors.textSecondary)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text((a['designation'] ?? a['specialty'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AzColors.textSecondary)),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 4,
                                    children: [
                                      GestureDetector(
                                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                                          builder: (_) => AstrologerDetailScreen(
                                            astrologerId: (a['id'] as int?) ?? 0,
                                            initialSummary: a,
                                            scrollToReviews: true,
                                          ),
                                        )),
                                        child: Text(
                                          '★ ${a['rating']} (${a['reviews_count']})',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: AzColors.saffron,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '• ${formatExp(a['experience'])} • ₹${a['price_per_min']}/min',
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.saffron),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: online ? () => _openConsultSheet(a, 'Chat') : null,
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: AzColors.emerald,
                                            disabledForegroundColor: AzColors.textMuted,
                                            backgroundColor: online ? null : const Color(0xFFF1F5F9),
                                            side: BorderSide(color: online ? AzColors.emerald : const Color(0xFFE2E8F0)),
                                            shape: const StadiumBorder(),
                                            padding: const EdgeInsets.symmetric(vertical: 9),
                                            minimumSize: const Size(0, 36),
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          child: const Text(
                                            'Live Chat',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: SaffronGlowButton(
                                          label: 'Book Call',
                                          fontSize: 12.5,
                                          padding: const EdgeInsets.symmetric(vertical: 9),
                                          onTap: () => _openConsultSheet(a, 'Call'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
