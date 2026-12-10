import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';
import 'mandir_detail_screen.dart';
import 'blog_detail_screen.dart';

class MandirsBlogsScreen extends StatefulWidget {
  final AppWorld? activeWorld;
  final ValueChanged<AppWorld>? onSwitchWorld;

  const MandirsBlogsScreen({super.key, this.activeWorld, this.onSwitchWorld});

  @override
  State<MandirsBlogsScreen> createState() => _MandirsBlogsScreenState();
}

class _MandirsBlogsScreenState extends State<MandirsBlogsScreen> {
  late Future<AstroZivaSyncData> _future;

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchHome();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(
        subtitle: '• Mandirs & Blogs',
        activeWorld: widget.activeWorld,
        onSwitchWorld: widget.onSwitchWorld,
      ),
      body: FutureBuilder<AstroZivaSyncData>(
        future: _future,
        builder: (context, snap) {
          final data = snap.data ?? const AstroZivaSyncData();
          if (snap.connectionState == ConnectionState.waiting && data.mandirs.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(14),
            children: [
              const SectionHeader(title: 'Sacred Mandirs of India', subtitle: 'Tap any temple for history & darshan timings'),
              ...data.mandirs.map((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(10),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MandirDetailScreen(mandirId: (m['id'] as int?) ?? 0, initialSummary: m))),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network((m['image'] ?? '').toString(), width: 68, height: 68, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.temple_hindu, color: AzColors.saffron, size: 32)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text((m['title'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                                const SizedBox(height: 3),
                                Text('📍 ${(m['location'] ?? '').toString()}', style: const TextStyle(fontSize: 11.5, color: AzColors.saffron, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: AzColors.textMuted),
                        ],
                      ),
                    ),
                  )),
              const SizedBox(height: 16),
              const SectionHeader(title: 'Spiritual Wisdom & Blogs', subtitle: 'Tap any article to read in full'),
              ...data.blogs.map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      borderRadius: 16,
                      padding: const EdgeInsets.all(10),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BlogDetailScreen(blogId: (b['id'] as int?) ?? 0, initialSummary: b))),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network((b['image'] ?? '').toString(), width: 64, height: 64, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.article_outlined, color: AzColors.saffron, size: 30)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text((b['category'] ?? 'ASTROLOGY').toString().toUpperCase(), style: const TextStyle(fontSize: 9.5, color: AzColors.saffron, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 3),
                                Text((b['title'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AzColors.textPrimary)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: AzColors.textMuted),
                        ],
                      ),
                    ),
                  )),
            ],
          );
        },
      ),
    );
  }
}
