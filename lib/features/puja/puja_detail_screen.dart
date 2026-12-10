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

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchPujaDetail(widget.pujaId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(showBack: true, subtitle: '• Sacred Puja'),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          final p = (snap.data?['puja'] as Map<String, dynamic>?) ?? widget.initialSummary ?? <String, dynamic>{};
          final pkgs = (snap.data?['packages'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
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

          return Column(
            children: [
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(14),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        children: [
                          Image.network(
                            (p['image'] ?? '').toString(),
                            height: 215,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(height: 190, color: const Color(0xFFFFF7ED), child: const Icon(Icons.temple_hindu, size: 52, color: AzColors.saffron)),
                          ),
                          Positioned(
                            left: 12,
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.65), borderRadius: BorderRadius.circular(999)),
                              child: Text('📅 ${p['event_date'] ?? 'Muhurat Open'}', style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text((p['deity'] ?? 'Vedic Deity').toString().toUpperCase(), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AzColors.saffron)),
                          const SizedBox(height: 4),
                          Text((p['name'] ?? '').toString(), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 15, color: AzColors.saffron),
                              const SizedBox(width: 4),
                              Expanded(child: Text('${p['temple_name'] ?? ''} • ${p['temple_location'] ?? ''}', style: const TextStyle(fontSize: 12, color: AzColors.textSecondary, fontWeight: FontWeight.w600))),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (pkgs.isNotEmpty) ...[
                      const SectionHeader(title: 'Select Seva Package', subtitle: 'Choose individual or family Sankalp'),
                      ...pkgs.map((pk) {
                        final id = (pk['id'] as num?)?.toInt();
                        final active = id == _selectedPackageId;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            borderRadius: 18,
                            tint: active ? const Color(0xFFFFF7ED) : Colors.white,
                            borderColor: active ? AzColors.saffron : AzColors.borderLight,
                            padding: const EdgeInsets.all(14),
                            onTap: () => setState(() => _selectedPackageId = id),
                            child: Row(
                              children: [
                                Icon(active ? Icons.radio_button_checked : Icons.radio_button_off, color: active ? AzColors.saffron : AzColors.textMuted),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text((pk['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AzColors.textPrimary)),
                                      if ((pk['description'] ?? '').toString().isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(pk['description'].toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text('₹${pk['price']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AzColors.saffron)),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                    if (prasadAvail)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: GlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            activeThumbColor: AzColors.saffron,
                            title: Text('Include Temple Prasad (+₹$prasadFee)', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AzColors.textPrimary)),
                            subtitle: const Text('Blessed Prasad shipped to your address', style: TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                            value: _includePrasad,
                            onChanged: (v) => setState(() => _includePrasad = v),
                          ),
                        ),
                      ),
                    if ((p['description'] ?? '').toString().isNotEmpty)
                      GlassCard(
                        borderRadius: 18,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Puja Significance & Benefits', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                            const SizedBox(height: 8),
                            Text((p['description'] ?? '').toString(), style: const TextStyle(fontSize: 13, height: 1.55, color: AzColors.textSecondary)),
                            if ((p['benefits'] ?? '').toString().isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text(p['benefits'].toString(), style: const TextStyle(fontSize: 12.5, height: 1.5, color: AzColors.textSecondary)),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AzColors.borderLight))),
                child: SafeArea(
                  top: false,
                  child: SaffronGlowButton(
                    icon: Icons.temple_hindu_rounded,
                    label: 'Book Sankalp • ₹$total  →',
                    onTap: () => showBookPujaSheet(
                      context,
                      puja: p,
                      selectedPackage: selectedPkg,
                      includePrasad: _includePrasad && prasadAvail,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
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
