import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/auth_service.dart';
import '../../core/glass_ui.dart';
import '../auth/login_screen.dart';
import 'razorpay_checkout_screen.dart';

class WalletScreen extends StatefulWidget {
  final AppWorld? activeWorld;
  final ValueChanged<AppWorld>? onSwitchWorld;

  const WalletScreen({super.key, this.activeWorld, this.onSwitchWorld});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  int _selectedAmount = 200;
  final List<int> _amounts = [100, 200, 500, 1000, 2000];
  bool _processing = false;

  Future<void> _startInAppRecharge() async {
    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    setState(() => _processing = true);
    try {
      final orderRes = await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'wallet_create_order'},
        data: {'amount': _selectedAmount},
      );
      final orderData = orderRes.data as Map<String, dynamic>;
      if (orderData['success'] != true) {
        throw Exception(orderData['error'] ?? 'Could not create recharge order');
      }

      if (!mounted) return;
      final user = AuthService.currentUser.value;
      final paymentRes = await Navigator.of(context).push<Map<String, dynamic>?>(
        MaterialPageRoute(
          builder: (_) => RazorpayCheckoutScreen(
            keyId: orderData['key_id'].toString(),
            orderId: orderData['razorpay_order_id'].toString(),
            amountPaise: (orderData['amount_paise'] as num).toInt(),
            title: 'AstroZiva Wallet',
            description: 'Wallet Recharge ₹$_selectedAmount',
            userName: user?.name ?? 'Devotee',
            userPhone: user?.phone ?? '',
            userEmail: user?.email ?? '',
          ),
        ),
      );

      if (paymentRes == null || paymentRes['status'] != 'success') {
        if (mounted) {
          setState(() => _processing = false);
          final err = paymentRes?['error']?.toString();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(err != null && err.isNotEmpty ? err : 'Payment cancelled.')),
          );
        }
        return;
      }

      final verifyRes = await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'wallet_verify_payment'},
        data: {
          'razorpay_order_id': paymentRes['razorpay_order_id'],
          'razorpay_payment_id': paymentRes['razorpay_payment_id'],
          'razorpay_signature': paymentRes['razorpay_signature'],
          'amount': _selectedAmount,
        },
      );
      final vData = verifyRes.data as Map<String, dynamic>;
      if (vData['success'] == true) {
        await AuthService.refreshProfile();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('₹$_selectedAmount added to your AstroZiva Wallet!')),
          );
        }
      } else {
        throw Exception(vData['error'] ?? 'Verification failed');
      }
    } catch (e) {
      if (mounted) {
        if (e.toString().contains('Session expired')) {
          AuthService.currentUser.value = null;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ApiClient.formatError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AzUser?>(
      valueListenable: AuthService.currentUser,
      builder: (context, user, _) {
        final txs = AuthService.transactions;
        final bookings = AuthService.bookings;
        final questions = AuthService.questionOrders;
        final pujas = AuthService.pujaBookings;
        final chadhawas = AuthService.chadhawaOrders;

        return Scaffold(
          backgroundColor: AzColors.bgCanvas,
          appBar: buildAzHeader(
            subtitle: '• Wallet & Orders',
            activeWorld: widget.activeWorld,
            onSwitchWorld: widget.onSwitchWorld,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                onPressed: () => AuthService.refreshProfile(),
              ),
              IconButton(
                icon: const Icon(Icons.account_circle_outlined, color: Colors.white),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen())),
              ),
            ],
          ),
          body: RefreshIndicator(
            color: AzColors.saffron,
            onRefresh: () => AuthService.refreshProfile(),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(colors: [Color(0xFF28183A), Color(0xFF4C1D95)]),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF28183A).withValues(alpha: 0.2),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user != null ? 'Available Balance (${user.name})' : 'AstroZiva Consultation Wallet',
                        style: const TextStyle(fontSize: 12.5, color: Colors.white70, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        user != null ? '₹${user.walletBalance.toStringAsFixed(2)}' : 'Sign In Required',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFFFACC15)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        user != null
                            ? 'Use your balance for instant 1-tap Astrologer Chat, Call & Ask Pandit Ji bookings.'
                            : 'Sign in inside the app to view live balance, recharge with UPI/Card & track orders.',
                        style: const TextStyle(fontSize: 12, color: Colors.white70, height: 1.4),
                      ),
                      if (user == null) ...[
                        const SizedBox(height: 12),
                        SaffronGlowButton(
                          icon: Icons.login_rounded,
                          label: 'Sign In Inside App  →',
                          onTap: () => ensureLoggedIn(context),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Instant Wallet Recharge'),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _amounts.map((amt) {
                    final selected = amt == _selectedAmount;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedAmount = amt),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: selected
                              ? const LinearGradient(colors: [Color(0xFFEA580C), Color(0xFFF97316)])
                              : null,
                          color: selected ? null : Colors.white,
                          border: Border.all(color: selected ? Colors.transparent : const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          '₹$amt',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: selected ? Colors.white : AzColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                SaffronGlowButton(
                  icon: Icons.lock_rounded,
                  label: _processing ? 'Opening Payment...' : 'Add ₹$_selectedAmount via UPI / Card  →',
                  onTap: _processing ? () {} : _startInAppRecharge,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                if (bookings.isNotEmpty || questions.isNotEmpty || pujas.isNotEmpty || chadhawas.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'My Bookings & Services'),
                  ...pujas.map((pb) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Color(0xFFFFF7ED),
                                child: Icon(Icons.temple_hindu_rounded, color: AzColors.saffron, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text((pb['puja_name'] ?? 'Sacred Puja').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                                    Text('${pb['package_name'] ?? 'Sankalp Seva'} • Gotra: ${pb['gotra'] ?? 'Kashyap'}', style: const TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                                    Text('Order: ${pb['order_id'] ?? ''}', style: const TextStyle(fontSize: 10.5, color: AzColors.textMuted)),
                                  ],
                                ),
                              ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('₹${pb['total_amount'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                                    Builder(builder: (_) {
                                      final ps = (pb['payment_status'] ?? 'PAID').toString().toUpperCase();
                                      final st = (pb['status'] ?? '').toString().toUpperCase();
                                      final isRef = ps == 'REFUNDED' || st == 'REFUNDED';
                                      return Container(
                                        margin: const EdgeInsets.only(top: 4),
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: isRef ? const Color(0xFFFCE7F3) : const Color(0xFFDCFCE7),
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          isRef ? 'REFUNDED' : ps,
                                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: isRef ? const Color(0xFFBE185D) : AzColors.emerald),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      )),
                  ...chadhawas.map((co) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Color(0xFFFFF7ED),
                                child: Icon(Icons.local_florist_rounded, color: AzColors.saffron, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text((co['chadhawa_title'] ?? 'Sacred Chadhawa').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                                    Text('Order: ${co['order_token'] ?? ''}', style: const TextStyle(fontSize: 10.5, color: AzColors.textMuted)),
                                  ],
                                ),
                              ),
                              Text('₹${co['amount'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800, color: AzColors.saffron)),
                            ],
                          ),
                        ),
                      )),
                  ...bookings.map((b) {
                    final st = (b['status'] ?? 'paid').toString().toLowerCase();
                    final isRefunded = st == 'refunded';
                    final isFailed = st == 'failed';
                    final isWallet = (b['razorpay_order_id'] ?? '').toString().toLowerCase() == 'wallet_pay';
                    final badgeBg = isRefunded
                        ? const Color(0xFFFCE7F3)
                        : (isFailed ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7));
                    final badgeFg = isRefunded
                        ? const Color(0xFFBE185D)
                        : (isFailed ? const Color(0xFFDC2626) : AzColors.emerald);
                    return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: isRefunded ? const Color(0xFFFCE7F3) : const Color(0xFFFFF7ED),
                                child: Icon(
                                  isRefunded ? Icons.replay_rounded : Icons.event_available_rounded,
                                  color: isRefunded ? const Color(0xFFBE185D) : AzColors.saffron,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text((b['astrologer'] ?? 'Consultation').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                                    Text('${b['consultation_mode'] ?? 'Chat'} • ${b['preferred_date'] ?? ''} ${b['preferred_slot'] ?? ''}', style: const TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                                    Text(
                                      isRefunded
                                          ? 'Order: ${b['order_id'] ?? ''} • ${isWallet ? 'Credited to Wallet' : 'Refunded via Razorpay'}'
                                          : 'Order: ${b['order_id'] ?? ''}',
                                      style: TextStyle(fontSize: 10.5, color: isRefunded ? const Color(0xFFBE185D) : AzColors.textMuted, fontWeight: isRefunded ? FontWeight.w700 : FontWeight.normal),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('₹${b['amount_paid'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(999)),
                                    child: Text(st.toUpperCase(), style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: badgeFg)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                  }),
                  ...questions.map((q) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Color(0xFFFFF7ED),
                                child: Icon(Icons.help_outline_rounded, color: AzColors.saffron, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Ask Pandit Ji Question', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AzColors.textPrimary)),
                                    Text((q['question_text'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                                  ],
                                ),
                              ),
                              Text('₹${q['price_paid'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800, color: AzColors.saffron)),
                            ],
                          ),
                        ),
                      )),
                ],
                if (txs.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Recent Wallet Transactions'),
                  ...txs.map((t) {
                    final isCredit = (t['type'] ?? '').toString().toLowerCase() == 'credit';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GlassCard(
                        borderRadius: 14,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            Icon(isCredit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, color: isCredit ? AzColors.emerald : AzColors.saffron, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text((t['description'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AzColors.textPrimary)),
                            ),
                            Text(
                              '${isCredit ? '+' : '-'}₹${t['amount'] ?? 0}',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: isCredit ? AzColors.emerald : AzColors.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
