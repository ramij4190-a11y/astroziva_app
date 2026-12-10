import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';
import 'puja_detail_screen.dart';

class PujasListScreen extends StatefulWidget {
  final AppWorld? activeWorld;
  final ValueChanged<AppWorld>? onSwitchWorld;

  const PujasListScreen({super.key, this.activeWorld, this.onSwitchWorld});

  @override
  State<PujasListScreen> createState() => _PujasListScreenState();
}

class _PujasListScreenState extends State<PujasListScreen> {
  late Future<PujaSyncData> _future;
  String _search = '';
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchPujaHome();
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'Shiva', 'Devi', 'Vishnu', 'Baglamukhi', 'Dosh', 'Wealth', 'Health'];
    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(
        subtitle: '• Temple Pujas',
        activeWorld: widget.activeWorld,
        onSwitchWorld: widget.onSwitchWorld,
      ),
      body: FutureBuilder<PujaSyncData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting && snap.data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data?.pujas ?? [];
          final filtered = all.where((p) {
            final text = '${p['name'] ?? ''} ${p['deity'] ?? ''} ${p['temple_name'] ?? ''} ${p['purpose'] ?? ''}'.toLowerCase();
            final okSearch = _search.isEmpty || text.contains(_search);
            final okFilter = _filter == 'All' || text.contains(_filter.toLowerCase());
            return okSearch && okFilter;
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
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: AzColors.saffron),
                      hintText: 'Search temple pujas or deities...',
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
                          border: Border.all(color: active ? Colors.transparent : AzColors.borderLight),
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
                    final p = filtered[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        borderRadius: 18,
                        padding: const EdgeInsets.all(12),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => PujaDetailScreen(pujaId: (p['id'] as num?)?.toInt() ?? 0, initialSummary: p),
                        )),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.network(
                                (p['image'] ?? '').toString(),
                                width: 88,
                                height: 88,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(width: 88, height: 88, color: const Color(0xFFFFF7ED), child: const Icon(Icons.temple_hindu, color: AzColors.saffron)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('📅 ${p['event_date'] ?? 'Muhurat Open'}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AzColors.saffron)),
                                  const SizedBox(height: 3),
                                  Text((p['name'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AzColors.textPrimary)),
                                  const SizedBox(height: 3),
                                  Text('📍 ${p['temple_name'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('From ₹${p['price']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                                      const Text('Book Sankalp ›', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AzColors.saffron)),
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
