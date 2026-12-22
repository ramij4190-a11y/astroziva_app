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
  late Future<Map<String, dynamic>> _future;
  final Set<int> _selectedIds = {};
  bool _includePuja = false;
  int? _selectedPackageId;

  @override
  void initState() {
    super.initState();
    final id = (widget.puja['id'] as num?)?.toInt() ?? 0;
    _future = _loadBundle(id);
  }

  Future<Map<String, dynamic>> _loadBundle(int id) async {
    final results = await Future.wait([
      SyncRepository.fetchPujaChadhawas(id),
      SyncRepository.fetchPujaDetail(id).catchError((_) => <String, dynamic>{}),
    ]);
    return {
      'chadhawas': results[0] as List<Map<String, dynamic>>,
      'detail': results[1] as Map<String, dynamic>,
    };
  }

  @override
  Widget build(BuildContext context) {
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: buildAzHeader(showBack: true, subtitle: '• Offer Chadhawa'),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting && snap.data == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = (snap.data?['chadhawas'] as List<Map<String, dynamic>>?) ?? [];
            final detail = (snap.data?['detail'] as Map<String, dynamic>?) ?? {};
            final p = (detail['puja'] as Map<String, dynamic>?) ?? widget.puja;
            final pkgs = (detail['packages'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];

            if (_selectedPackageId == null && pkgs.isNotEmpty) {
              _selectedPackageId = (pkgs.first['id'] as num?)?.toInt();
            }
            final selectedPkg = pkgs.cast<Map<String, dynamic>?>().firstWhere(
                  (pk) => (pk?['id'] as num?)?.toInt() == _selectedPackageId,
                  orElse: () => pkgs.isNotEmpty ? pkgs.first : null,
                );

            final slotsFull = p['is_slots_full'] == true || p['slots_full'] == true;
            final selectedItems = items.where((c) => _selectedIds.contains((c['id'] as num?)?.toInt() ?? 0)).toList();
            final chadhawasTotal = selectedItems.fold<int>(0, (sum, c) => sum + ((c['price'] ?? 0) as num).toInt());
            final pujaPrice = _includePuja ? ((selectedPkg?['price'] ?? p['price'] ?? 351) as num).toInt() : 0;
            final total = chadhawasTotal + pujaPrice;
            final hasSelection = selectedItems.isNotEmpty || _includePuja;

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
                    children: [
                      // 1. Clean Temple & Puja Header Card
                      GlassCard(
                        borderRadius: 22,
                        padding: EdgeInsets.zero,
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
                                        color: AzColors.surfaceWarm,
                                        child: const Center(child: Icon(Icons.temple_hindu, color: AzColors.saffron, size: 44)),
                                      ),
                                    ),
                                  ),
                                  Positioned.fill(
                                    child: IgnorePointer(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
                                            stops: const [0.45, 1.0],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 12,
                                    bottom: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.72),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.calendar_month_rounded, size: 13, color: AzColors.amberGold),
                                          const SizedBox(width: 5),
                                          Text(
                                            '${p['event_date'] ?? 'Puja Date Open'}',
                                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 12,
                                    top: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: slotsFull
                                            ? Colors.red.shade800.withValues(alpha: 0.9)
                                            : const Color(0xFF065F46).withValues(alpha: 0.9),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        slotsFull ? 'All Slots Booked' : 'Offerings Open',
                                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (p['name'] ?? 'Sacred Chadhawa').toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 19,
                                      color: AzColors.textPrimary,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on_rounded, size: 17, color: AzColors.saffron),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          '${p['temple_name'] ?? 'Sacred Temple'}${(p['temple_location'] ?? '').toString().isNotEmpty ? ' • ${p['temple_location']}' : ''}',
                                          style: const TextStyle(fontSize: 13.5, color: AzColors.textSecondary, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Divider(height: 1, color: AzColors.borderLight),
                                  const SizedBox(height: 10),
                                  const Row(
                                    children: [
                                      Icon(Icons.verified_rounded, size: 16, color: AzColors.emerald),
                                      SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          'Offered in your Name & Gotra • Video sent on WhatsApp',
                                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.textPrimary),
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
                      const SizedBox(height: 18),

                      // 2. Step 1: Spacious Full-Width Chadhawa Offerings
                      const Text(
                        'Step 1: Select Sacred Offerings',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap "+ Add" on one or more items you wish to offer at the temple.',
                        style: TextStyle(fontSize: 13, color: AzColors.textSecondary, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 12),

                      if (items.isEmpty)
                        const GlassCard(
                          borderRadius: 18,
                          padding: EdgeInsets.all(18),
                          child: Center(
                            child: Text(
                              'No offerings listed for this Puja yet.',
                              style: TextStyle(fontSize: 14, color: AzColors.textSecondary, fontWeight: FontWeight.w600),
                            ),
                          ),
                        )
                      else
                        ...items.map((c) {
                          final cid = (c['id'] as num?)?.toInt() ?? 0;
                          final added = _selectedIds.contains(cid);
                          final desc = (c['description'] ?? '').toString().trim();

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GlassCard(
                              borderRadius: 18,
                              tint: added ? AzColors.surfaceWarm : Colors.white.withValues(alpha: 0.96),
                              borderColor: added ? AzColors.saffron : AzColors.borderLight,
                              padding: const EdgeInsets.all(12),
                              onTap: () => setState(() {
                                if (added) {
                                  _selectedIds.remove(cid);
                                } else {
                                  _selectedIds.add(cid);
                                }
                              }),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.network(
                                      (c['image'] ?? '').toString(),
                                      width: 82,
                                      height: 82,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 82,
                                        height: 82,
                                        color: AzColors.peachWash,
                                        child: const Center(child: Icon(Icons.local_florist, color: AzColors.saffron, size: 30)),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (c['title'] ?? '').toString(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15.5,
                                            color: AzColors.textPrimary,
                                            height: 1.25,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          desc.isNotEmpty ? desc : 'Offered in your name & Gotra by temple Pandit ji',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12.5, color: AzColors.textSecondary, height: 1.35),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '₹${c['price']}',
                                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AzColors.textPrimary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: added ? AzColors.saffron : AzColors.surfaceWarm,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: AzColors.saffron, width: 1.4),
                                    ),
                                    child: Text(
                                      added ? 'Added ✓' : '+ Add',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: added ? Colors.white : AzColors.saffronDeep,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),

                      const SizedBox(height: 10),

                      // 3. Step 2 (Optional): Add Full Puja Sankalp
                      const Text(
                        'Step 2 (Optional): Include Full Puja?',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'You can also book the main Puja Sankalp along with your Chadhawa.',
                        style: TextStyle(fontSize: 13, color: AzColors.textSecondary),
                      ),
                      const SizedBox(height: 10),
                      GlassCard(
                        borderRadius: 18,
                        tint: _includePuja ? AzColors.surfaceWarm : Colors.white,
                        borderColor: _includePuja ? AzColors.saffron : AzColors.borderLight,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: AzColors.peachWash,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.temple_hindu_rounded, color: AzColors.saffronDeep, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (p['name'] ?? 'Main Puja Sankalp').toString(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: AzColors.textPrimary),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'From ₹${selectedPkg?['price'] ?? p['price'] ?? 351} • Personal Sankalp',
                                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AzColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => setState(() => _includePuja = !_includePuja),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                    decoration: BoxDecoration(
                                      color: _includePuja ? AzColors.saffron : AzColors.surfaceWarm,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: AzColors.saffron, width: 1.4),
                                    ),
                                    child: Text(
                                      _includePuja ? 'Added ✓' : '+ Add Puja',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: _includePuja ? Colors.white : AzColors.saffronDeep,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_includePuja && pkgs.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Divider(height: 1, color: AzColors.borderLight),
                              const SizedBox(height: 10),
                              const Text(
                                'Choose Puja Package:',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: pkgs.map((pk) {
                                  final pkId = (pk['id'] as num?)?.toInt();
                                  final act = pkId == _selectedPackageId;
                                  return GestureDetector(
                                    onTap: () => setState(() => _selectedPackageId = pkId),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: act ? AzColors.saffron : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: act ? AzColors.saffron : AzColors.borderAccent),
                                      ),
                                      child: Text(
                                        '${pk['name']} • ₹${pk['price']}',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: act ? Colors.white : AzColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Always-visible Sticky Bottom Bar (Guides user clearly!)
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
                                    hasSelection
                                        ? (_includePuja
                                            ? 'Puja + ${selectedItems.length} Chadhawa'
                                            : '${selectedItems.length} ${selectedItems.length == 1 ? 'Offering' : 'Offerings'}')
                                        : 'Nothing selected',
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AzColors.textSecondary),
                                  ),
                                  Text(
                                    hasSelection ? '₹$total' : 'Tap + Add',
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AzColors.textPrimary),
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
                                      icon: Icons.local_florist_rounded,
                                      label: hasSelection ? 'Offer Chadhawa  →' : 'Select Offering Above',
                                      padding: const EdgeInsets.symmetric(vertical: 15),
                                      onTap: () {
                                        if (!hasSelection) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Please tap "+ Add" on any Chadhawa offering above.')),
                                          );
                                          return;
                                        }
                                        showBookChadhawaCartSheet(
                                          context,
                                          puja: p,
                                          items: selectedItems,
                                          availableChadhawas: items,
                                          addedPujaPackage: selectedPkg,
                                          includePuja: _includePuja,
                                        );
                                      },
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
