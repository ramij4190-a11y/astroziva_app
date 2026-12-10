import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';

class PujaTemplesScreen extends StatefulWidget {
  final AppWorld? activeWorld;
  final ValueChanged<AppWorld>? onSwitchWorld;
  final VoidCallback? onExplorePujas;

  const PujaTemplesScreen({
    super.key,
    this.activeWorld,
    this.onSwitchWorld,
    this.onExplorePujas,
  });

  @override
  State<PujaTemplesScreen> createState() => _PujaTemplesScreenState();
}

class _PujaTemplesScreenState extends State<PujaTemplesScreen> {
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
          subtitle: '• Sacred Temples',
          activeWorld: widget.activeWorld,
          onSwitchWorld: widget.onSwitchWorld,
        ),
        body: FutureBuilder<PujaSyncData>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting && snap.data == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final all = snap.data?.temples ?? [];
            final filtered = all.where((t) {
              if (_search.isEmpty) return true;
              final text = '${t['name'] ?? ''} ${t['location'] ?? ''} ${t['deity'] ?? ''}'.toLowerCase();
              return text.contains(_search);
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
                        hintText: 'Search sacred temples, cities or deities...',
                        hintStyle: TextStyle(color: AzColors.textMuted),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text('No temples matched your search.', style: TextStyle(color: AzColors.textSecondary, fontWeight: FontWeight.w600)),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final t = filtered[i];
                            final pujaCount = (t['puja_count'] as num?)?.toInt() ?? 0;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: GlassCard(
                                borderRadius: 22,
                                padding: EdgeInsets.zero,
                                onTap: widget.onExplorePujas,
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
                                              (t['image'] ?? '').toString(),
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => Container(
                                                width: double.infinity,
                                                color: const Color(0xFFFFF7ED),
                                                child: const Center(child: Icon(Icons.temple_hindu, color: AzColors.saffron, size: 44)),
                                              ),
                                            ),
                                          ),
                                          Positioned.fill(
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [
                                                    Colors.transparent,
                                                    Colors.black.withValues(alpha: 0.12),
                                                    Colors.black.withValues(alpha: 0.78),
                                                  ],
                                                  stops: const [0.35, 0.65, 1.0],
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 10,
                                            top: 10,
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(999),
                                              child: BackdropFilter(
                                                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                                  color: const Color(0xFF064E3B).withValues(alpha: 0.78),
                                                  child: const Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.verified_rounded, size: 12, color: Color(0xFF34D399)),
                                                      SizedBox(width: 4),
                                                      Text('Verified Dham', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                                                    ],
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
                                                  color: Colors.black.withValues(alpha: 0.56),
                                                  child: Text(
                                                    (t['deity'] ?? 'Sacred Sanctum').toString(),
                                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            left: 14,
                                            right: 14,
                                            bottom: 12,
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  (t['name'] ?? 'Sacred Temple').toString(),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16.5, letterSpacing: -0.2),
                                                ),
                                                const SizedBox(height: 3),
                                                Row(
                                                  children: [
                                                    const Icon(Icons.location_on_rounded, size: 13, color: Color(0xFFFDBA74)),
                                                    const SizedBox(width: 4),
                                                    Expanded(
                                                      child: Text(
                                                        (t['location'] ?? 'India').toString(),
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: 12, fontWeight: FontWeight.w600),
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
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                pujaCount > 0 ? '$pujaCount Active ${pujaCount == 1 ? 'Puja' : 'Pujas'}' : 'Consecrated Sanctum',
                                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                                              ),
                                              const Text(
                                                'Name & Gotra Sankalp • Video Proof',
                                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AzColors.textSecondary),
                                              ),
                                            ],
                                          ),
                                          SaffronGlowButton(
                                            label: 'View Pujas  →',
                                            fontSize: 12,
                                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                                            onTap: () => widget.onExplorePujas?.call(),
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
