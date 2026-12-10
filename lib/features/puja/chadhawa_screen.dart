import 'dart:ui';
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
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: buildAzHeader(
          subtitle: '• Puja Chadhawa',
          activeWorld: widget.activeWorld,
          onSwitchWorld: widget.onSwitchWorld,
        ),
        body: FutureBuilder<PujaSyncData>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting && snap.data == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final pujas = snap.data?.pujas ?? [];
            final filtered = pujas.where((p) {
              if (_search.isEmpty) return true;
              final text = '${p['name'] ?? ''} ${p['temple_name'] ?? ''} ${p['deity'] ?? ''}'.toLowerCase();
              return text.contains(_search);
            }).toList();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                  child: GlassCard(
                    borderRadius: 16,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v.toLowerCase().trim()),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        prefixIcon: Icon(Icons.search, color: AzColors.saffron),
                        hintText: 'Search Puja or Temple for Chadhawa...',
                        hintStyle: TextStyle(color: AzColors.textMuted),
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Row(
                    children: [
                      Icon(Icons.local_florist_rounded, size: 16, color: AzColors.saffron),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Choose a Sacred Puja to offer multiple Chadhawas',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text('No Pujas matched your search.', style: TextStyle(color: AzColors.textSecondary, fontWeight: FontWeight.w600)),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final p = filtered[i];
                            final count = (p['chadhawa_count'] as num?)?.toInt() ?? 0;
                            final minPrice = (p['min_chadhawa_price'] as num?)?.toInt() ?? 11;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: GlassCard(
                                borderRadius: 22,
                                padding: EdgeInsets.zero,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => PujaChadhawaDetailScreen(puja: p)),
                                ),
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
                                                child: const Center(child: Icon(Icons.local_florist, color: AzColors.saffron, size: 42)),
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
                                          Positioned(
                                            right: 10,
                                            top: 10,
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(999),
                                              child: BackdropFilter(
                                                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                  color: AzColors.saffron.withValues(alpha: 0.92),
                                                  child: Text(
                                                    count > 0 ? '$count Offerings Available' : 'Chadhawa Seva Open',
                                                    style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800),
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
                                            (p['name'] ?? 'Sacred Puja').toString(),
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
                                                  const Text('Offerings From', style: TextStyle(fontSize: 10, color: AzColors.textMuted, fontWeight: FontWeight.w600)),
                                                  Text('₹$minPrice', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: AzColors.saffron)),
                                                ],
                                              ),
                                              SaffronGlowButton(
                                                label: 'Offer Chadhawa  →',
                                                fontSize: 12.5,
                                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                                onTap: () => Navigator.of(context).push(
                                                  MaterialPageRoute(builder: (_) => PujaChadhawaDetailScreen(puja: p)),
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
      ),
    );
  }
}

class PujaChadhawaDetailScreen extends StatefulWidget {
  final Map<String, dynamic> puja;

  const PujaChadhawaDetailScreen({super.key, required this.puja});

  @override
  State<PujaChadhawaDetailScreen> createState() => _PujaChadhawaDetailScreenState();
}

class _PujaChadhawaDetailScreenState extends State<PujaChadhawaDetailScreen> {
  late Future<List<Map<String, dynamic>>> _future;
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    final id = (widget.puja['id'] as num?)?.toInt() ?? 0;
    _future = SyncRepository.fetchPujaChadhawas(id);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.puja;
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: buildAzHeader(showBack: true, subtitle: '• Sacred Chadhawa'),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting && snap.data == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = snap.data ?? [];
            final selectedItems = items.where((c) => _selectedIds.contains((c['id'] as num?)?.toInt() ?? 0)).toList();
            final total = selectedItems.fold<int>(0, (sum, c) => sum + ((c['price'] ?? 0) as num).toInt());

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                    children: [
                      GlassCard(
                        borderRadius: 22,
                        padding: EdgeInsets.zero,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Image.network(
                                  (p['image'] ?? '').toString(),
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: double.infinity,
                                    color: const Color(0xFFFFF7ED),
                                    child: const Center(child: Icon(Icons.temple_hindu, color: AzColors.saffron, size: 42)),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (p['name'] ?? 'Sacred Puja').toString(),
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AzColors.textPrimary),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '📍 ${p['temple_name'] ?? ''} • ${p['event_date'] ?? 'Muhurat Open'}',
                                    style: const TextStyle(fontSize: 12, color: AzColors.textSecondary, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const SectionHeader(
                        title: 'Select Sacred Chadhawa Offerings',
                        subtitle: 'Tap + Add to include multiple offerings in one Sankalp',
                      ),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.72,
                        ),
                        itemBuilder: (_, i) {
                          final c = items[i];
                          final cid = (c['id'] as num?)?.toInt() ?? 0;
                          final added = _selectedIds.contains(cid);
                          return GlassCard(
                            borderRadius: 18,
                            tint: added ? const Color(0xFFFFF7ED) : Colors.white.withValues(alpha: 0.94),
                            borderColor: added ? AzColors.saffron : AzColors.borderLight,
                            padding: const EdgeInsets.all(10),
                            onTap: () => setState(() {
                              if (added) {
                                _selectedIds.remove(cid);
                              } else {
                                _selectedIds.add(cid);
                              }
                            }),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    (c['image'] ?? '').toString(),
                                    height: 92,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      height: 92,
                                      width: double.infinity,
                                      color: const Color(0xFFFFF7ED),
                                      child: const Center(child: Icon(Icons.local_florist, color: AzColors.saffron)),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  (c['title'] ?? '').toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AzColors.textPrimary, height: 1.25),
                                ),
                                const Spacer(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('₹${c['price']}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5, color: AzColors.textPrimary)),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: added ? AzColors.saffron : const Color(0xFFFFF7ED),
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(color: AzColors.saffron),
                                      ),
                                      child: Text(
                                        added ? 'Added ✓' : '+ Add',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: added ? Colors.white : AzColors.saffron,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                if (selectedItems.isNotEmpty)
                  ClipRRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.95),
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
                                      '${selectedItems.length} ${selectedItems.length == 1 ? 'Offering' : 'Offerings'} Selected',
                                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary),
                                    ),
                                    Text('₹$total', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AzColors.textPrimary)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 6,
                                child: SaffronGlowButton(
                                  icon: Icons.local_florist_rounded,
                                  label: 'Offer Sankalp  →',
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  onTap: () => showBookChadhawaCartSheet(
                                    context,
                                    puja: p,
                                    items: selectedItems,
                                    totalAmount: total,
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
}
