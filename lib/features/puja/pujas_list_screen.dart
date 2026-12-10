import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';
import 'puja_detail_screen.dart';

class PujasListScreen extends StatefulWidget {
  final AppWorld? activeWorld;
  final ValueChanged<AppWorld>? onSwitchWorld;
  final String initialFilter;

  const PujasListScreen({
    super.key,
    this.activeWorld,
    this.onSwitchWorld,
    this.initialFilter = 'All',
  });

  @override
  State<PujasListScreen> createState() => _PujasListScreenState();
}

class _PujasListScreenState extends State<PujasListScreen> {
  late Future<PujaSyncData> _future;
  String _search = '';
  late String _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _future = SyncRepository.fetchPujaHome();
  }

  @override
  void didUpdateWidget(covariant PujasListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFilter != oldWidget.initialFilter && widget.initialFilter.isNotEmpty) {
      _filter = widget.initialFilter;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'Shiva', 'Devi', 'Vishnu', 'Baglamukhi', 'Dosh', 'Wealth', 'Health', 'Marriage', 'Navagraha', 'Pitra Dosh'];
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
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
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.temple_hindu_rounded, size: 42, color: AzColors.saffron),
                            const SizedBox(height: 8),
                            const Text('No pujas matched your filter.', style: TextStyle(color: AzColors.textSecondary, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 10),
                            SaffronGlowButton(
                              label: 'Show All Pujas',
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              onTap: () => setState(() {
                                _filter = 'All';
                                _search = '';
                              }),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final p = filtered[i];
                          final prasadAvail = p['is_prasad_available'] == true;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: GlassCard(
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
                                        AspectRatio(
                                          aspectRatio: 16 / 9,
                                          child: Image.network(
                                            (p['image'] ?? '').toString(),
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Container(
                                              width: double.infinity,
                                              color: const Color(0xFFFFF7ED),
                                              child: const Center(child: Icon(Icons.temple_hindu, color: AzColors.saffron, size: 44)),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          left: 10,
                                          bottom: 10,
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(999),
                                            child: BackdropFilter(
                                              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                color: Colors.black.withValues(alpha: 0.62),
                                                child: Text(
                                                  '📅 ${p['event_date'] ?? 'Muhurat Open'}',
                                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (prasadAvail)
                                          Positioned(
                                            right: 10,
                                            top: 10,
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(999),
                                              child: BackdropFilter(
                                                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                                  color: const Color(0xFF064E3B).withValues(alpha: 0.8),
                                                  child: const Text(
                                                    '✓ Prasad Included',
                                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (p['deity'] ?? 'Vedic Deity').toString().toUpperCase(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AzColors.saffron, letterSpacing: 0.4),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          (p['name'] ?? '').toString(),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: AzColors.textPrimary, height: 1.28),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Icon(Icons.location_on_outlined, size: 14, color: AzColors.saffron),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                '${p['temple_name'] ?? ''} • ${p['temple_location'] ?? 'India'}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(fontSize: 12, color: AzColors.textSecondary, fontWeight: FontWeight.w600),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Text('Sankalp Starts At', style: TextStyle(fontSize: 10, color: AzColors.textMuted, fontWeight: FontWeight.w600)),
                                                Text('₹${p['price']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: AzColors.textPrimary)),
                                              ],
                                            ),
                                            SaffronGlowButton(
                                              label: 'Book Sankalp  →',
                                              fontSize: 12.5,
                                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                                                builder: (_) => PujaDetailScreen(pujaId: (p['id'] as num?)?.toInt() ?? 0, initialSummary: p),
                                              )),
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
    ),
    );
  }
}
