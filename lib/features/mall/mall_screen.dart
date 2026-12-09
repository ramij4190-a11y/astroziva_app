import 'package:flutter/material.dart';
import '../../core/app_data.dart';
import '../../core/glass_ui.dart';

class MallScreen extends StatefulWidget {
  const MallScreen({super.key});

  @override
  State<MallScreen> createState() => _MallScreenState();
}

class _MallScreenState extends State<MallScreen> {
  late Future<AstroZivaSyncData> _future;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchHome();
  }

  void _openProduct(Map<String, dynamic> p) {
    final imgUrl = (p['image'] ?? '').toString();
    final price = (p['price'] ?? '₹499').toString();
    final compare = (p['compare_price'] ?? '').toString();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(imgUrl, height: 185, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(height: 120, child: Icon(Icons.diamond, size: 48, color: AzColors.saffron))),
            ),
            const SizedBox(height: 14),
            Text((p['title'] ?? '').toString(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(price, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AzColors.saffron)),
                if (compare.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Text(compare, style: const TextStyle(fontSize: 14, color: AzColors.textMuted, decoration: TextDecoration.lineThrough)),
                ],
              ],
            ),
            const SizedBox(height: 16),
            SaffronGlowButton(
              label: 'Order Remedy ($price)  →',
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added "${p['title']}" to checkout ($price)')));
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AzColors.bgCanvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: const Color(0xFFF1F5F9))),
        title: Row(
          children: [
            Image.asset('assets/images/logobanner.png', height: 24, fit: BoxFit.contain),
            const SizedBox(width: 8),
            const Text('• Mall', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AzColors.textSecondary)),
          ],
        ),
      ),
      body: FutureBuilder<AstroZivaSyncData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = (snap.data?.mallProducts ?? []).where((p) {
            final t = (p['title'] ?? '').toString().toLowerCase();
            return _search.isEmpty || t.contains(_search);
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: GlassCard(
                  borderRadius: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v.toLowerCase().trim()),
                    style: const TextStyle(color: AzColors.textPrimary),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: AzColors.saffron),
                      hintText: 'Search Gemstones, Rudraksha, Yantras...',
                      hintStyle: TextStyle(color: AzColors.textMuted),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: products.isEmpty
                    ? const Center(child: Text('No AstroZiva Mall products found.', style: TextStyle(color: AzColors.textSecondary)))
                    : GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: products.length,
                        itemBuilder: (_, i) {
                          final p = products[i];
                          final imgUrl = (p['image'] ?? '').toString();
                          final price = (p['price'] ?? '₹499').toString();
                          final compare = (p['compare_price'] ?? '').toString();
                          return GlassCard(
                            borderRadius: 18,
                            padding: EdgeInsets.zero,
                            onTap: () => _openProduct(p),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                                    child: imgUrl.isNotEmpty
                                        ? Image.network(imgUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.diamond, size: 42, color: AzColors.saffron))
                                        : const Icon(Icons.diamond, size: 42, color: AzColors.saffron),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text((p['title'] ?? 'Remedy').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AzColors.textPrimary)),
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          if (compare.isNotEmpty) ...[
                                            Text(compare, style: const TextStyle(fontSize: 11, color: AzColors.textMuted, decoration: TextDecoration.lineThrough)),
                                            const SizedBox(width: 6),
                                          ],
                                          Text(price, style: const TextStyle(color: AzColors.saffron, fontWeight: FontWeight.w800, fontSize: 14)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
