import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';
import 'book_puja_sheet.dart';

class ChadhawaScreen extends StatefulWidget {
  final AppWorld? activeWorld;
  final ValueChanged<AppWorld>? onSwitchWorld;

  const ChadhawaScreen({super.key, this.activeWorld, this.onSwitchWorld});

  @override
  State<ChadhawaScreen> createState() => _ChadhawaScreenState();
}

class _ChadhawaScreenState extends State<ChadhawaScreen> {
  late Future<PujaSyncData> _future;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchPujaHome();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(
        subtitle: '• Chadhawa Seva',
        activeWorld: widget.activeWorld,
        onSwitchWorld: widget.onSwitchWorld,
      ),
      body: FutureBuilder<PujaSyncData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting && snap.data == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data?.chadhawas ?? [];
          final filtered = all.where((c) {
            final t = '${c['title'] ?? ''} ${c['temple_name'] ?? ''} ${c['deity'] ?? ''}'.toLowerCase();
            return _search.isEmpty || t.contains(_search);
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
                      hintText: 'Search Chadhawa offerings...',
                      hintStyle: TextStyle(color: AzColors.textMuted),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final c = filtered[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        borderRadius: 18,
                        padding: const EdgeInsets.all(12),
                        onTap: () => showBookChadhawaSheet(context, chadhawa: c),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.network(
                                (c['image'] ?? '').toString(),
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(width: 80, height: 80, color: const Color(0xFFFFF7ED), child: const Icon(Icons.local_florist, color: AzColors.saffron)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text((c['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                                  const SizedBox(height: 3),
                                  Text('🛕 ${c['temple_name'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('₹${c['price']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AzColors.saffron)),
                                      SaffronGlowButton(
                                        label: 'Offer Now',
                                        fontSize: 11.5,
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                        onTap: () => showBookChadhawaSheet(context, chadhawa: c),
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
