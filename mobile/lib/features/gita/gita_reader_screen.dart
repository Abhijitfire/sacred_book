import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/sacred_theme.dart';
import '../authentication/auth_provider.dart';
import '../scriptures/scripture_models.dart';
import '../scriptures/scripture_repository.dart';

class GitaReaderScreen extends ConsumerStatefulWidget {
  const GitaReaderScreen({super.key, this.initialAdhyaya = 1});

  final int initialAdhyaya;

  @override
  ConsumerState<GitaReaderScreen> createState() => _GitaReaderScreenState();
}

class _GitaReaderScreenState extends ConsumerState<GitaReaderScreen> {
  late int _adhyaya;
  String _lang = 'en';
  double _fontScale = 1.0;
  double _lineHeight = 1.5;
  double _audioSpeed = 1.0;
  String _sleepTimer = 'Off';
  Map<String, int> _highlights = {};
  late Future<List<GitaShloka>> _shlokasFuture;
  final ScrollController _scrollController = ScrollController();
  bool _isAdvancing = false;
  bool _autoScroll = false;
  Timer? _autoScrollTimer;

  @override
  void initState() {
    super.initState();
    _adhyaya = widget.initialAdhyaya;
    _loadAdhyaya();
    _loadInitialPrefs();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _loadInitialPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('preferred_language');
    final rawHighlights = prefs.getString('local_highlights');
    final loadedHighlights = rawHighlights != null
        ? (jsonDecode(rawHighlights) as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, v as int))
        : <String, int>{};
    if (mounted) {
      setState(() {
        if (savedLang != null && savedLang.isNotEmpty) _lang = savedLang;
        _highlights = loadedHighlights;
        _loadAdhyaya();
      });
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleAutoScroll() {
    setState(() => _autoScroll = !_autoScroll);
    _autoScrollTimer?.cancel();
    if (_autoScroll) {
      _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
        if (!_scrollController.hasClients) return;
        final pos = _scrollController.position;
        if (pos.pixels < pos.maxScrollExtent) {
          _scrollController.jumpTo(pos.pixels + 1.2);
        }
      });
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _isAdvancing || _adhyaya >= 18) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 40 && pos.maxScrollExtent > 0) {
      _isAdvancing = true;
      setState(() {
        _adhyaya++;
        _loadAdhyaya();
      });
      _scrollController.jumpTo(0);
      Future.delayed(const Duration(milliseconds: 500), () {
        _isAdvancing = false;
      });
    }
  }

  void _loadAdhyaya() {
    _shlokasFuture = ref
        .read(scriptureRepositoryProvider)
        .getGitaShlokas(_adhyaya, lang: _lang);
  }

  Future<void> _setHighlight(String ref, int colorValue) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_highlights[ref] == colorValue) {
        _highlights.remove(ref);
      } else {
        _highlights[ref] = colorValue;
      }
    });
    await prefs.setString('local_highlights', jsonEncode(_highlights));
  }

  void _openDisplaySettings() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Display Settings',
                  style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              Text('Font Size (${(_fontScale * 100).round()}%)'),
              Slider(
                min: 0.85,
                max: 1.45,
                value: _fontScale,
                onChanged: (v) {
                  setSheetState(() {});
                  setState(() => _fontScale = v);
                },
              ),
              Text('Line Spacing (${_lineHeight.toStringAsFixed(1)}x)'),
              Slider(
                min: 1.2,
                max: 2.0,
                value: _lineHeight,
                onChanged: (v) {
                  setSheetState(() {});
                  setState(() => _lineHeight = v);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAudioControls() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Audio & Sleep Timer',
                  style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [0.75, 1.0, 1.25, 1.5]
                    .map((s) => ChoiceChip(
                          label: Text('${s}x'),
                          selected: _audioSpeed == s,
                          onSelected: (_) {
                            setSheetState(() {});
                            setState(() => _audioSpeed = s);
                          },
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['Off', '15 min', '30 min', 'End of Adhyaya']
                    .map((t) => ChoiceChip(
                          label: Text(t),
                          selected: _sleepTimer == t,
                          onSelected: (_) {
                            setSheetState(() {});
                            setState(() => _sleepTimer = t);
                          },
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openVerseActions(GitaShloka s) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.canonicalRef,
                style: Theme.of(ctx)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final c in const [0xFFFFF3CD, 0xFFD1E7DD, 0xFFCFE2FF, 0xFFF8D7DA])
                  GestureDetector(
                    onTap: () {
                      _setHighlight(s.canonicalRef, c);
                      Navigator.pop(ctx);
                    },
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Color(c),
                      child: _highlights[s.canonicalRef] == c
                          ? const Icon(Icons.check, size: 16, color: Colors.black87)
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.bookmark_border),
              title: const Text('Bookmark'),
              onTap: () {
                Navigator.pop(ctx);
                _saveBookmark(s);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_note),
              title: const Text('Add Note'),
              onTap: () {
                Navigator.pop(ctx);
                _addNoteDialog(s);
              },
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome),
              title: const Text('AI Study'),
              onTap: () {
                Navigator.pop(ctx);
                _openAiStudy(s);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveBookmark(GitaShloka shloka) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('local_bookmarks');
    final list = raw != null
        ? (jsonDecode(raw) as List)
            .map((e) => Map<String, String>.from(e as Map))
            .toList()
        : <Map<String, String>>[];
    if (!list.any((b) => b['ref'] == shloka.canonicalRef)) {
      list.insert(0, {'ref': shloka.canonicalRef, 'text': shloka.translation});
      await prefs.setString('local_bookmarks', jsonEncode(list));
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bookmarked ${shloka.canonicalRef}')),
      );
    }
  }

  Future<void> _addNoteDialog(GitaShloka shloka) async {
    final controller = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Note • ${shloka.canonicalRef}'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Write your reflection...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true && controller.text.trim().isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('local_notes');
      final list = raw != null
          ? (jsonDecode(raw) as List)
              .map((e) => Map<String, String>.from(e as Map))
              .toList()
          : <Map<String, String>>[];
      list.insert(0, {
        'ref': shloka.canonicalRef,
        'note': controller.text.trim(),
      });
      await prefs.setString('local_notes', jsonEncode(list));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Note saved for ${shloka.canonicalRef}')),
        );
      }
    }
  }

  void _openAiStudy(GitaShloka shloka) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'AI Study • ${shloka.canonicalRef}',
              style: Theme.of(ctx)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            for (final mode in const [
              ('explain_simply', 'Explain Simply'),
              ('deeper_study', 'Deeper Study'),
              ('original_language', 'Original Language Study'),
              ('apply_daily_life', 'Apply to Daily Life'),
            ])
              ListTile(
                leading: const Icon(Icons.auto_awesome),
                title: Text(mode.$2),
                onTap: () async {
                  Navigator.pop(ctx);
                  try {
                    final client = ref.read(apiClientProvider);
                    final res = await client.dio.post(
                      '/ai/study',
                      data: {
                        'canonical_ref': shloka.canonicalRef,
                        'study_type': mode.$1,
                      },
                    );
                    if (mounted) {
                      showDialog(
                        context: context,
                        builder: (dCtx) => AlertDialog(
                          title: Text('${mode.$2} • ${shloka.canonicalRef}'),
                          content: Text(
                            res.data['content']?['summary']?.toString() ??
                                'Study generated.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dCtx),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    }
                  } catch (_) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Unable to reach AI Study service.'),
                        ),
                      );
                    }
                  }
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
      appBar: AppBar(
        title: Text('Gita • Adhyaya $_adhyaya'),
        actions: [
          IconButton(
            tooltip: _autoScroll ? 'Pause Auto-Scroll' : 'Auto-Scroll',
            icon: Icon(
              _autoScroll ? Icons.pause_circle_outline : Icons.play_circle_outline,
            ),
            onPressed: _toggleAutoScroll,
          ),
          PopupMenuButton<String>(
            tooltip: 'Translation language',
            icon: const Icon(Icons.translate),
            initialValue: _lang,
            onSelected: (val) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('preferred_language', val);
              setState(() {
                _lang = val;
                _loadAdhyaya();
              });
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'hi', child: Text('हिन्दी (Hindi)')),
            ],
          ),
          IconButton(
            tooltip: 'Audio & Sleep Timer',
            icon: const Icon(Icons.volume_up_outlined),
            onPressed: _openAudioControls,
          ),
          IconButton(
            tooltip: 'Display Settings',
            icon: const Icon(Icons.tune),
            onPressed: _openDisplaySettings,
          ),
          DropdownButton<int>(
            value: _adhyaya,
            underline: const SizedBox.shrink(),
            items: List.generate(
              18,
              (i) => DropdownMenuItem(
                value: i + 1,
                child: Text('Adhyaya ${i + 1}'),
              ),
            ),
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _adhyaya = val;
                  _loadAdhyaya();
                });
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<GitaShloka>>(
        future: _shlokasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading Adhyaya $_adhyaya'));
          }
          final shlokas = snapshot.data ?? [];
          return ListView.separated(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            itemCount: shlokas.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              if (index == shlokas.length) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _adhyaya > 1
                            ? () {
                                setState(() {
                                  _adhyaya--;
                                  _loadAdhyaya();
                                });
                                _scrollController.jumpTo(0);
                              }
                            : null,
                        icon: const Icon(Icons.chevron_left),
                        label: const Text('Previous'),
                      ),
                      FilledButton.icon(
                        onPressed: _adhyaya < 18
                            ? () {
                                setState(() {
                                  _adhyaya++;
                                  _loadAdhyaya();
                                });
                                _scrollController.jumpTo(0);
                              }
                            : null,
                        icon: const Icon(Icons.chevron_right),
                        label: const Text('Next Adhyaya'),
                      ),
                    ],
                  ),
                );
              }
              final s = shlokas[index];
              final highlightColor = _highlights[s.canonicalRef];
              return Card(
                color: highlightColor != null ? Color(highlightColor) : null,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openVerseActions(s),
                  child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        s.canonicalRef,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: SacredColors.gitaAccent,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        s.sanskrit,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 20 * _fontScale,
                              height: 1.6,
                            ),
                      ),
                      if (s.transliteration.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          s.transliteration,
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
                        s.translation,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: 16 * _fontScale,
                              height: _lineHeight,
                            ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            tooltip: 'Bookmark',
                            icon: const Icon(Icons.bookmark_border, size: 20),
                            onPressed: () => _saveBookmark(s),
                          ),
                          IconButton(
                            tooltip: 'Add Note',
                            icon: const Icon(Icons.edit_note, size: 22),
                            onPressed: () => _addNoteDialog(s),
                          ),
                          IconButton(
                            tooltip: 'AI Study',
                            icon: const Icon(Icons.auto_awesome, size: 20),
                            onPressed: () => _openAiStudy(s),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: SacredColors.mutedGold.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: _adhyaya > 1
                          ? () {
                              setState(() {
                                _adhyaya--;
                                _loadAdhyaya();
                              });
                              _scrollController.jumpTo(0);
                            }
                          : null,
                    ),
                    Text(
                      'Adhyaya $_adhyaya',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: _adhyaya < 18
                          ? () {
                              setState(() {
                                _adhyaya++;
                                _loadAdhyaya();
                              });
                              _scrollController.jumpTo(0);
                            }
                          : null,
                    ),
                  ],
                ),
              ),
              FloatingActionButton.small(
                heroTag: 'gita_audio_fab',
                backgroundColor: SacredColors.deepForestGreen,
                foregroundColor: Colors.white,
                onPressed: _openAudioControls,
                child: const Icon(Icons.play_arrow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
