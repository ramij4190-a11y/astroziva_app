import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';

class AstrologersScreen extends StatefulWidget {
  const AstrologersScreen({super.key});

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
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('$mode with ${a['name']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
            const SizedBox(height: 6),
            Text('${a['designation'] ?? a['specialty']} • ₹${a['price_per_min']}/min', style: const TextStyle(color: AzColors.saffron, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            SaffronGlowButton(
              icon: mode == 'Chat' ? Icons.chat_bubble_outline : Icons.call,
              label: 'Start $mode Now  →',
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Connecting $mode with ${a['name']}...')));
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'Online Now', 'Vedic', 'Tarot', 'Love', 'Career', 'Business', 'Marriage', 'Vastu'];

    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: const Color(0xFFF1F5F9))),
        title: Row(
          children: [
            Image.asset('assets/images/logobanner.png', height: 24, fit: BoxFit.contain),
            const SizedBox(width: 8),
            const Text('• Astrologers', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AzColors.textSecondary)),
          ],
        ),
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
                          border: Border.all(color: active ? Colors.transparent : const Color(0xFFE2E8F0)),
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
                                          color: online ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(online ? '● Online' : 'Booking', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: online ? AzColors.emerald : AzColors.textSecondary)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text((a['designation'] ?? a['specialty'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AzColors.textSecondary)),
                                  const SizedBox(height: 4),
                                  Text('★ ${a['rating']} (${a['reviews_count']}) • ${formatExp(a['experience'])} • ₹${a['price_per_min']}/min', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.saffron)),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () => _openConsultSheet(a, 'Chat'),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: AzColors.saffron,
                                            side: const BorderSide(color: AzColors.saffron),
                                            shape: const StadiumBorder(),
                                          ),
                                          child: const Text('Chat', style: TextStyle(fontWeight: FontWeight.w700)),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: SaffronGlowButton(
                                          label: 'Call',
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
