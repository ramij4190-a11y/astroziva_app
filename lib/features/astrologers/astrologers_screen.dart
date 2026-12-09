import 'package:flutter/material.dart';
import '../../core/app_data.dart';

class AstrologersScreen extends StatefulWidget {
  const AstrologersScreen({super.key});

  @override
  State<AstrologersScreen> createState() => _AstrologersScreenState();
}

class _AstrologersScreenState extends State<AstrologersScreen> {
  late Future<AstroZivaSyncData> _future;
  String _filter = 'All';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _future = SyncRepository.fetchHome();
  }

  void _openConsultSheet(Map<String, dynamic> a, String mode) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('$mode with ${a['name']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('${a['specialty']} • ₹${a['price_per_min']}/min', style: const TextStyle(color: Color(0xFF64748B))),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Connecting $mode with ${a['name']}...')),
                );
              },
              icon: Icon(mode == 'Chat' ? Icons.chat : Icons.call),
              label: Text('Start $mode Now'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEA580C), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'Online Now', 'Vedic', 'Love', 'Career', 'Marriage', 'Vastu'];

    return Scaffold(
      appBar: AppBar(title: const Text('Verified Astrologers')),
      body: FutureBuilder<AstroZivaSyncData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data?.astrologers ?? [];
          final filtered = all.where((a) {
            final name = (a['name'] ?? '').toString().toLowerCase();
            final spec = (a['specialty'] ?? '').toString().toLowerCase();
            final matchesSearch = _search.isEmpty || name.contains(_search) || spec.contains(_search);
            final matchesFilter = _filter == 'All' ||
                (_filter == 'Online Now' && a['is_online'] == true) ||
                spec.contains(_filter.toLowerCase());
            return matchesSearch && matchesFilter;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v.toLowerCase().trim()),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search by astrologer name or skill...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  ),
                ),
              ),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  scrollDirection: Axis.horizontal,
                  itemCount: filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final f = filters[i];
                    final active = f == _filter;
                    return ChoiceChip(
                      label: Text(f, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: active ? Colors.white : Colors.black87)),
                      selected: active,
                      selectedColor: const Color(0xFFEA580C),
                      onSelected: (_) => setState(() => _filter = f),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final a = filtered[i];
                    final online = a['is_online'] == true;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          ClipOval(
                            child: Image.network(
                              (a['image'] ?? '').toString(),
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const CircleAvatar(radius: 28, backgroundColor: Color(0xFFFFF7ED), child: Icon(Icons.person, color: Color(0xFFEA580C))),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: Text((a['name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: online ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(online ? 'Online' : 'Busy', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: online ? const Color(0xFF15803D) : const Color(0xFF64748B))),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text((a['specialty'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                                const SizedBox(height: 4),
                                Text('★ ${a['rating']} (${a['reviews_count']}) • ${a['experience']} yrs • ₹${a['price_per_min']}/min', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFFEA580C))),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => _openConsultSheet(a, 'Chat'),
                                        style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFEA580C), side: const BorderSide(color: Color(0xFFEA580C))),
                                        child: const Text('Chat', style: TextStyle(fontWeight: FontWeight.w700)),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => _openConsultSheet(a, 'Call'),
                                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEA580C), foregroundColor: Colors.white),
                                        child: const Text('Call', style: TextStyle(fontWeight: FontWeight.w700)),
                                      ),
                                    ),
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
