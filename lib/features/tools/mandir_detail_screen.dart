import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';

class MandirDetailScreen extends StatefulWidget {
  final int mandirId;
  final Map<String, dynamic>? initialSummary;

  const MandirDetailScreen({super.key, required this.mandirId, this.initialSummary});

  @override
  State<MandirDetailScreen> createState() => _MandirDetailScreenState();
}

class _MandirDetailScreenState extends State<MandirDetailScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchMandirDetail(widget.mandirId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(showBack: true, subtitle: '• Sacred Mandir'),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          final m = (snap.data?['mandir'] as Map<String, dynamic>?) ?? widget.initialSummary ?? <String, dynamic>{};
          final content = (m['content'] ?? m['short_description'] ?? '').toString();

          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(14),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  (m['image'] ?? '').toString(),
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(height: 180, color: const Color(0xFFFFF7ED), child: const Icon(Icons.temple_hindu, size: 48, color: AzColors.saffron)),
                ),
              ),
              const SizedBox(height: 14),
              GlassCard(
                borderRadius: 18,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text((m['title'] ?? 'Sacred Mandir').toString(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(999)),
                      child: Text('📍 ${(m['location'] ?? 'India').toString()}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AzColors.saffron)),
                    ),
                    const Divider(height: 24, color: AzColors.borderLight),
                    if (snap.connectionState == ConnectionState.waiting && content.trim().isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else
                      ArticleBody(
                        rawContent: content.trim().isEmpty
                            ? 'Discover the sacred history, darshan timings, and spiritual heritage of this temple.'
                            : content,
                        title: (m['title'] ?? '').toString(),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
