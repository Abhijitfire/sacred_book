import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/sacred_theme.dart';
import '../scriptures/scripture_models.dart';
import '../scriptures/scripture_repository.dart';

class GurbaniReaderScreen extends ConsumerStatefulWidget {
  const GurbaniReaderScreen({super.key, this.initialAng = 1});

  final int initialAng;

  @override
  ConsumerState<GurbaniReaderScreen> createState() =>
      _GurbaniReaderScreenState();
}

class _GurbaniReaderScreenState extends ConsumerState<GurbaniReaderScreen> {
  late int _ang;
  double _fontScale = 1.0;
  late Future<List<GurbaniShabad>> _angFuture;

  @override
  void initState() {
    super.initState();
    _ang = widget.initialAng;
    _loadAng();
  }

  void _loadAng() {
    _angFuture = ref.read(scriptureRepositoryProvider).getGurbaniAng(_ang);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sri Guru Granth Sahib Ji • Ang $_ang'),
        actions: [
          IconButton(
            tooltip: 'Text size',
            icon: const Icon(Icons.text_fields),
            onPressed: () {
              setState(() {
                _fontScale = _fontScale >= 1.3 ? 1.0 : _fontScale + 0.15;
              });
            },
          ),
          IconButton(
            tooltip: 'Previous Ang',
            icon: const Icon(Icons.chevron_left),
            onPressed: _ang > 1
                ? () => setState(() {
                      _ang--;
                      _loadAng();
                    })
                : null,
          ),
          IconButton(
            tooltip: 'Next Ang',
            icon: const Icon(Icons.chevron_right),
            onPressed: _ang < 1430
                ? () => setState(() {
                      _ang++;
                      _loadAng();
                    })
                : null,
          ),
        ],
      ),
      body: FutureBuilder<List<GurbaniShabad>>(
        future: _angFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading Ang $_ang'));
          }
          final shabads = snapshot.data ?? [];
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: shabads.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final shabad = shabads[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${shabad.canonicalRef} • ${shabad.raag} • ${shabad.mahalla}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: SacredColors.gurbaniAccent,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 12),
                      for (final pankti in shabad.panktis)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            pankti.gurmukhi,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontSize: 20 * _fontScale,
                                  height: 1.6,
                                ),
                          ),
                        ),
                      if (shabad.transliteration.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          shabad.transliteration,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontStyle: FontStyle.italic,
                                    fontSize: 14 * _fontScale,
                                    color: SacredColors.mutedSlate,
                                  ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        shabad.translation,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: 16 * _fontScale,
                              height: 1.5,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
