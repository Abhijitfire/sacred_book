import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/sacred_theme.dart';
import '../authentication/auth_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryController = TextEditingController();
  Timer? _debounce;
  String? _scriptureFilter;
  bool _isLoading = false;
  List<Map<String, dynamic>> _results = [];

  @override
  void dispose() {
    _debounce?.cancel();
    _queryController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      setState(() => _results = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), _search);
  }

  Future<void> _search() async {
    final q = _queryController.text.trim();
    if (q.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final client = ref.read(apiClientProvider);
      final response = await client.dio.get(
        '/search',
        queryParameters: {
          'q': q,
          if (_scriptureFilter != null) 'scripture': _scriptureFilter,
        },
      );
      setState(() {
        _results = List<Map<String, dynamic>>.from(response.data as List);
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _results = [];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _queryController,
              textInputAction: TextInputAction.search,
              onChanged: _onQueryChanged,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Search Gita, Gurbani, reference (e.g. BG 2.47)...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _search,
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _scriptureFilter == null,
                  onSelected: (_) {
                    setState(() => _scriptureFilter = null);
                    _search();
                  },
                ),
                FilterChip(
                  label: const Text('Bhagavad Gita'),
                  selected: _scriptureFilter == 'bhagavad_gita',
                  onSelected: (_) {
                    setState(() => _scriptureFilter = 'bhagavad_gita');
                    _search();
                  },
                ),
                FilterChip(
                  label: const Text('Gurbani'),
                  selected: _scriptureFilter == 'sri_guru_granth_sahib',
                  onSelected: (_) {
                    setState(
                        () => _scriptureFilter = 'sri_guru_granth_sahib');
                    _search();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _results.isEmpty
                      ? Center(
                          child: Text(
                            'Enter a keyword or reference to search.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: SacredColors.mutedSlate),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _results.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = _results[index];
                            return Card(
                              child: ListTile(
                                title: Text(
                                  item['canonical_ref']?.toString() ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                subtitle: Text(
                                  item['translation']?.toString() ??
                                      item['original_text']?.toString() ??
                                      '',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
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
