import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/sacred_theme.dart';
import '../authentication/auth_provider.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  String _filter = 'all';
  List<Map<String, dynamic>> _items = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadDiscover();
  }

  Future<void> _loadDiscover() async {
    setState(() => _loading = true);
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.dio.get(
        '/discover',
        queryParameters: {
          if (_filter != 'all') 'scripture': _filter,
        },
      );
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(res.data as List);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _items = [
            {
              'scripture': 'bhagavad_gita',
              'title': 'Karma Yoga: Action Without Attachment',
              'summary': 'Philosophical Concept • BG 2.47',
            },
            {
              'scripture': 'sri_guru_granth_sahib',
              'title': 'Seva & Simran in Gurbani',
              'summary': 'Important Teaching • SGGS Ang 1',
            },
          ]
              .where((e) => _filter == 'all' || e['scripture'] == _filter)
              .toList();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _filter == 'all',
                  onSelected: (_) {
                    setState(() => _filter = 'all');
                    _loadDiscover();
                  },
                ),
                FilterChip(
                  label: const Text('Gita'),
                  selected: _filter == 'bhagavad_gita',
                  onSelected: (_) {
                    setState(() => _filter = 'bhagavad_gita');
                    _loadDiscover();
                  },
                ),
                FilterChip(
                  label: const Text('Gurbani'),
                  selected: _filter == 'sri_guru_granth_sahib',
                  onSelected: (_) {
                    setState(() => _filter = 'sri_guru_granth_sahib');
                    _loadDiscover();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.separated(
                      itemCount: _items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return Card(
                          child: ListTile(
                            title: Text(
                              item['title']?.toString() ?? '',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              item['summary']?.toString() ?? '',
                              style: TextStyle(color: SacredColors.mutedSlate),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
