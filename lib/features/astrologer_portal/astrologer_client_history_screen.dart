import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/astrologer_service.dart';
import '../../core/glass_ui.dart';

class AstrologerClientHistoryScreen extends StatefulWidget {
  final String clientName;
  final int? sessionId;
  final String? orderId;

  const AstrologerClientHistoryScreen({
    super.key,
    required this.clientName,
    this.sessionId,
    this.orderId,
  });

  @override
  State<AstrologerClientHistoryScreen> createState() => _AstrologerClientHistoryScreenState();
}

class _AstrologerClientHistoryScreenState extends State<AstrologerClientHistoryScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = AstrologerService.fetchClientHistory(
      sessionId: widget.sessionId,
      orderId: widget.orderId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: buildAzHeader(showBack: true, subtitle: '• History: ${widget.clientName}'),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text(ApiClient.formatError(snap.error!)));
            }
            final data = snap.data ?? {};
            final chats = (data['previous_chats'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
            final questions = (data['past_questions'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
            final consultations = (data['past_consultations'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];

            if (chats.isEmpty && questions.isEmpty && consultations.isEmpty) {
              return const Center(
                child: Text('No previous sessions or bookings with this client.', style: TextStyle(color: AzColors.textSecondary, fontWeight: FontWeight.w600)),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(14),
              children: [
                if (consultations.isNotEmpty) ...[
                  const SectionHeader(title: 'Past Consultation Bookings'),
                  ...consultations.map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('#${c['order_id']} • ${c['consultation_mode'] ?? 'Consultation'}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                              const SizedBox(height: 3),
                              Text('${c['preferred_date'] ?? ''} ${c['preferred_slot'] ?? ''} • ${c['consultation_status'] ?? 'SCHEDULED'}', style: const TextStyle(fontSize: 12, color: AzColors.textSecondary)),
                              if ((c['astrologer_notes'] ?? '').toString().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text('Notes: ${c['astrologer_notes']}', style: const TextStyle(fontSize: 12, color: AzColors.textPrimary)),
                              ],
                            ],
                          ),
                        ),
                      )),
                  const SizedBox(height: 10),
                ],
                if (questions.isNotEmpty) ...[
                  const SectionHeader(title: 'Past Ask Questions'),
                  ...questions.map((q) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Q#${q['id']}: ${q['question_text'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                              if ((q['answer_text'] ?? '').toString().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text('Answer: ${q['answer_text']}', style: const TextStyle(fontSize: 12, color: AzColors.textSecondary)),
                              ],
                            ],
                          ),
                        ),
                      )),
                  const SizedBox(height: 10),
                ],
                if (chats.isNotEmpty) ...[
                  const SectionHeader(title: 'Previous Chat Sessions'),
                  ...chats.map((ch) {
                    final msgs = (ch['messages'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        borderRadius: 16,
                        padding: EdgeInsets.zero,
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                          shape: const Border(),
                          title: Text('Session #${ch['id']} • ${ch['total_duration_minutes'] ?? 0} mins', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                          subtitle: Text('${ch['start_time'] ?? ''}', style: const TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                          children: msgs.isEmpty
                              ? [const Text('No messages recorded.', style: TextStyle(fontSize: 12, color: AzColors.textMuted))]
                              : msgs.map((m) {
                                  final isAstro = (m['sender_type'] ?? '').toString().toLowerCase() == 'astrologer';
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(isAstro ? 'You: ' : 'Client: ', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: isAstro ? AzColors.saffron : AzColors.royalPlum)),
                                        Expanded(child: Text((m['message'] ?? '').toString(), style: const TextStyle(fontSize: 12))),
                                      ],
                                    ),
                                  );
                                }).toList(),
                        ),
                      ),
                    );
                  }),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
