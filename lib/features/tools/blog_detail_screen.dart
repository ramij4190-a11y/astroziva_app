import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';

class BlogDetailScreen extends StatefulWidget {
  final int blogId;
  final Map<String, dynamic>? initialSummary;

  const BlogDetailScreen({super.key, required this.blogId, this.initialSummary});

  @override
  State<BlogDetailScreen> createState() => _BlogDetailScreenState();
}

class _BlogDetailScreenState extends State<BlogDetailScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchBlogDetail(widget.blogId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: buildAzHeader(showBack: true, subtitle: '• Spiritual Wisdom'),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          final b = (snap.data?['blog'] as Map<String, dynamic>?) ?? widget.initialSummary ?? <String, dynamic>{};
          final title = (b['title'] ?? '').toString().trim();
          final content = (b['content'] ?? '').toString();
          final readMins = content.trim().isNotEmpty ? ArticleBody.estimateReadMinutes(content) : null;

          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(14),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  (b['image'] ?? '').toString(),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(height: 160, color: const Color(0xFFFFF7ED), child: const Icon(Icons.article_outlined, size: 48, color: AzColors.saffron)),
                ),
              ),
              const SizedBox(height: 14),
              GlassCard(
                borderRadius: 18,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(999)),
                          child: Text((b['category'] ?? 'ASTROLOGY').toString().toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AzColors.saffron)),
                        ),
                        if (readMins != null) ...[
                          const SizedBox(width: 8),
                          Text('$readMins min read', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AzColors.textMuted)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(title, style: const TextStyle(fontSize: 19.5, fontWeight: FontWeight.w800, height: 1.3, color: AzColors.textPrimary)),
                    if (b['date'] != null && b['date'].toString().trim().isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text('Published ${b['date']}', style: const TextStyle(fontSize: 11.5, color: AzColors.textMuted)),
                    ],
                    const Divider(height: 24, color: AzColors.borderLight),
                    if (snap.connectionState == ConnectionState.waiting && content.trim().isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (content.trim().isEmpty)
                      const Text(
                        'Unable to load article right now. Please try again.',
                        style: TextStyle(fontSize: 14, height: 1.6, color: AzColors.textMuted),
                      )
                    else
                      ArticleBody(rawContent: content, title: title),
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
