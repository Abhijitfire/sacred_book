import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/sacred_theme.dart';
import '../authentication/auth_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Map<String, dynamic>? _dailyWisdom;
  List<Map<String, dynamic>> _plans = [];

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    try {
      final client = ref.read(apiClientProvider);
      final wisdomRes = await client.dio.get('/discover/daily-wisdom');
      final plansRes = await client.dio.get('/discover/reading-plans');
      if (mounted) {
        setState(() {
          _dailyWisdom = Map<String, dynamic>.from(wisdomRes.data as Map);
          _plans = List<Map<String, dynamic>>.from(plansRes.data as List);
        });
      }
    } catch (_) {
      // Keep graceful offline fallback if backend is unreachable.
    }
  }

  @override
  Widget build(BuildContext context) {
    final gitaWisdom = _dailyWisdom?['gita'] as Map<String, dynamic>?;
    final gurbaniWisdom = _dailyWisdom?['gurbani'] as Map<String, dynamic>?;

    return Scaffold(
      appBar: AppBar(title: const Text('Sacred Scroll')),
      body: RefreshIndicator(
        onRefresh: _loadHomeData,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Daily Wisdom',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                title: Text(
                  'Bhagavad Gita • ${gitaWisdom?['canonical_ref'] ?? 'BG 2.47'}',
                ),
                subtitle: Text(
                  gitaWisdom?['reflection']?.toString() ??
                      'Focus on your duty without attachment to the fruits of action.',
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => context.push('/scriptures/gita'),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                title: Text(
                  'Sri Guru Granth Sahib Ji • ${gurbaniWisdom?['canonical_ref'] ?? 'Ang 1'}',
                ),
                subtitle: Text(
                  gurbaniWisdom?['reflection']?.toString() ??
                      'Ik Oankaar — One Universal Creator, Truth, Fearless, Without Hatred.',
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => context.push('/scriptures/gurbani'),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Reading Plans',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (_plans.isEmpty) ...[
              Card(
                child: ListTile(
                  leading: Icon(Icons.calendar_today, color: SacredColors.gitaAccent),
                  title: const Text('Complete Gita in 18 Days'),
                  subtitle: const Text('1 Adhyaya per day • Beginner friendly'),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: ListTile(
                  leading: Icon(Icons.menu_book, color: SacredColors.gurbaniAccent),
                  title: const Text('Guided Introductory Gurbani Reading'),
                  subtitle: const Text('14-day thematic Shabad study'),
                ),
              ),
            ] else
              for (final plan in _plans)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: Icon(
                        plan['scripture'] == 'bhagavad_gita'
                            ? Icons.calendar_today
                            : Icons.menu_book,
                        color: plan['scripture'] == 'bhagavad_gita'
                            ? SacredColors.gitaAccent
                            : SacredColors.gurbaniAccent,
                      ),
                      title: Text(plan['title']?.toString() ?? ''),
                      subtitle: Text('${plan['duration_days'] ?? 14} days'),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
