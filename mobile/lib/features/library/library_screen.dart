import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../authentication/auth_provider.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  List<Map<String, String>> _bookmarks = [];
  List<Map<String, String>> _notes = [];
  List<Map<String, String>> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadLibrary();
  }

  Future<void> _loadLibrary() async {
    if (mounted) setState(() => _loading = true);
    final auth = ref.read(authProvider);
    if (auth.isAuthenticated) {
      try {
        final client = ref.read(apiClientProvider);
        final results = await Future.wait([
          client.dio.get('/library/bookmarks'),
          client.dio.get('/library/notes'),
          client.dio.get('/library/history'),
          Future.delayed(const Duration(milliseconds: 300)),
        ]);
        final bmRes = results[0];
        final notesRes = results[1];
        final histRes = results[2];
        if (mounted) {
          setState(() {
            _bookmarks = (bmRes.data as List)
                .map((e) => {
                      'ref': e['passage_id']?.toString() ?? '',
                      'text': e['language_code']?.toString() ?? '',
                    })
                .toList();
            _notes = (notesRes.data as List)
                .map((e) => {
                      'ref': e['passage_id']?.toString() ?? '',
                      'note': e['note_text']?.toString() ?? '',
                    })
                .toList();
            _history = (histRes.data as List)
                .map((e) => {
                      'ref': e['passage_id']?.toString() ?? '',
                      'time': e['last_read_at']?.toString() ?? '',
                    })
                .toList();
            _loading = false;
          });
          return;
        }
      } catch (_) {
        // Fall back to local SharedPreferences if offline.
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final rawBookmarks = prefs.getString('local_bookmarks');
    final rawNotes = prefs.getString('local_notes');
    if (mounted) {
      setState(() {
        if (rawBookmarks != null) {
          _bookmarks = (jsonDecode(rawBookmarks) as List)
              .map((e) => Map<String, String>.from(e as Map))
              .toList();
        }
        if (rawNotes != null) {
          _notes = (jsonDecode(rawNotes) as List)
              .map((e) => Map<String, String>.from(e as Map))
              .toList();
        }
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Bookmarks'),
            Tab(text: 'Notes'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
        controller: _tabController,
        children: [
          _bookmarks.isEmpty
              ? const Center(child: Text('No saved bookmarks yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _bookmarks.length,
                  itemBuilder: (context, index) {
                    final b = _bookmarks[index];
                    return Card(
                      child: ListTile(
                        title: Text(b['ref'] ?? ''),
                        subtitle: Text(b['text'] ?? ''),
                      ),
                    );
                  },
                ),
          _notes.isEmpty
              ? const Center(child: Text('No personal notes yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _notes.length,
                  itemBuilder: (context, index) {
                    final n = _notes[index];
                    return Card(
                      child: ListTile(
                        title: Text(n['ref'] ?? ''),
                        subtitle: Text(n['note'] ?? ''),
                      ),
                    );
                  },
                ),
          _history.isEmpty
              ? const Center(
                  child: Text('Your recent reading history will appear here.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _history.length,
                  itemBuilder: (context, index) {
                    final h = _history[index];
                    return Card(
                      child: ListTile(
                        title: Text(h['ref'] ?? ''),
                        subtitle: Text(h['time'] ?? ''),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
