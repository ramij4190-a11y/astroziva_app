import 'package:flutter/material.dart';
import '../../core/glass_ui.dart';

class AstrologerEarningsScreen extends StatelessWidget {
  final Map<String, dynamic> stats;
  final List<Map<String, dynamic>> transactions;
  final List<Map<String, dynamic>> payouts;
  final VoidCallback onRequestPayout;

  const AstrologerEarningsScreen({
    super.key,
    required this.stats,
    required this.transactions,
    required this.payouts,
    required this.onRequestPayout,
  });

  @override
  Widget build(BuildContext context) {
    return LightAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: buildAzHeader(showBack: true, subtitle: '• Payment Overview'),
        body: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
          children: [
            // 1. Today's Earnings Hero Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: AzColors.headerGradient,
                boxShadow: [
                  BoxShadow(
                    color: AzColors.royalPlum.withValues(alpha: 0.2),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "TODAY'S EARNINGS",
                    style: TextStyle(color: Color(0xFFFDE047), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹${stats['today_total'] ?? 0}',
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _todayPill('Consultations', '₹${stats['today_consultations'] ?? 0}'),
                      _todayPill('Questions', '₹${stats['today_questions'] ?? 0}'),
                      _todayPill('Live Chats', '₹${stats['today_chats'] ?? 0}'),
                      _todayPill('Mall', '₹${stats['today_mall'] ?? 0}'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Wallet & Payout Summary
            GlassCard(
              borderRadius: 20,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Available Wallet Balance', style: TextStyle(fontSize: 12, color: AzColors.textSecondary, fontWeight: FontWeight.w600)),
                          Text('₹${stats['wallet_balance'] ?? 0}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AzColors.emerald)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(999)),
                        child: Text('${stats['commission_percentage'] ?? 50}% Share', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AzColors.saffron)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AzColors.borderLight),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _summaryCol('Lifetime', '₹${stats['lifetime_earnings'] ?? 0}'),
                      _summaryCol('Paid Out', '₹${stats['total_paid_out'] ?? 0}'),
                      _summaryCol('Pending', '₹${stats['total_pending_payout'] ?? 0}'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SaffronGlowButton(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'Request Payout  →',
                    onTap: () {
                      Navigator.of(context).pop();
                      onRequestPayout();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 3. Lifetime Earnings Breakdown by Stream
            const SectionHeader(title: 'Earnings by Revenue Stream', subtitle: 'All 4 AstroZiva income sources'),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.48,
              children: [
                _streamCard(
                  icon: Icons.event_available_rounded,
                  color: AzColors.saffron,
                  title: 'Consultations',
                  amount: '₹${stats['consultation_earnings'] ?? 0}',
                  meta: '${stats['consultation_completed'] ?? 0} completed',
                ),
                _streamCard(
                  icon: Icons.help_outline_rounded,
                  color: AzColors.royalPlum,
                  title: 'Ask Questions',
                  amount: '₹${stats['question_earnings'] ?? 0}',
                  meta: '${stats['questions_answered'] ?? 0} answered',
                ),
                _streamCard(
                  icon: Icons.chat_bubble_rounded,
                  color: AzColors.emerald,
                  title: 'Live Chats',
                  amount: '₹${stats['chat_earnings'] ?? 0}',
                  meta: '${stats['chat_sessions_count'] ?? 0} chats • ${stats['chat_minutes'] ?? 0}m',
                ),
                _streamCard(
                  icon: Icons.shopping_bag_rounded,
                  color: const Color(0xFF0284C7),
                  title: 'Mall Referrals',
                  amount: '₹${stats['mall_earnings'] ?? 0}',
                  meta: '${stats['mall_orders_count'] ?? 0} orders',
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 4. Payout History
            if (payouts.isNotEmpty) ...[
              const SectionHeader(title: 'Payout History'),
              ...payouts.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      borderRadius: 14,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text((p['invoice_number'] ?? '#${p['id']}').toString(), style: const TextStyle(fontWeight: FontWeight.w800)),
                                Text('Gross: ₹${p['amount']} • TDS: ₹${p['tds_amount']} • Net: ₹${p['net_payable']}', style: const TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                              ],
                            ),
                          ),
                          Text((p['status'] ?? 'pending').toString().toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, color: AzColors.saffron, fontSize: 11.5)),
                        ],
                      ),
                    ),
                  )),
              const SizedBox(height: 12),
            ],

            // 5. Complete Wallet Ledger
            const SectionHeader(title: 'Recent Wallet Ledger'),
            if (transactions.isEmpty)
              const Padding(padding: EdgeInsets.all(16), child: Center(child: Text('No wallet transactions yet.')))
            else
              ...transactions.map((t) {
                final isCredit = (t['type'] ?? '').toString().toLowerCase() == 'credit';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GlassCard(
                    borderRadius: 14,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(isCredit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, color: isCredit ? AzColors.emerald : AzColors.saffron, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text((t['description'] ?? '').toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                              if ((t['created_at'] ?? '').toString().isNotEmpty)
                                Text(t['created_at'].toString(), style: const TextStyle(fontSize: 10, color: AzColors.textMuted)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${isCredit ? '+' : '-'}₹${t['amount']}',
                          style: TextStyle(fontWeight: FontWeight.w800, color: isCredit ? AzColors.emerald : AzColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _todayPill(String label, String val) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text('$label: $val', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Widget _summaryCol(String label, String val) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AzColors.textSecondary)),
          Text(val, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _streamCard({
    required IconData icon,
    required Color color,
    required String title,
    required String amount,
    required String meta,
  }) {
    return GlassCard(
      borderRadius: 18,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 6),
              Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AzColors.textSecondary))),
            ],
          ),
          Text(amount, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AzColors.textPrimary)),
          Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
