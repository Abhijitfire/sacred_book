import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  bool _loading = true;
  int _streakDays = 1;
  int _dailyMinutes = 5;
  final int _dailyGoal = 10;
  int _lastAdhyaya = 1;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    if (mounted) setState(() => _loading = true);
    final prefs = await SharedPreferences.getInstance();
    final streak = prefs.getInt('streak_days') ?? 1;
    final mins = prefs.getInt('daily_minutes_done') ?? 5;
    final lastAdh = prefs.getInt('last_gita_adhyaya') ?? 1;

    try {
      final client = ref.read(apiClientProvider);
      final results = await Future.wait([
        client.dio.get('/discover/daily-wisdom'),
        client.dio.get('/discover/reading-plans'),
        Future.delayed(const Duration(milliseconds: 300)),
      ]);
      final wisdomRes = results[0];
      final plansRes = results[1];
      if (mounted) {
        setState(() {
          _dailyWisdom = Map<String, dynamic>.from(wisdomRes.data as Map);
          _plans = List<Map<String, dynamic>>.from(plansRes.data as List);
          _streakDays = streak;
          _dailyMinutes = mins;
          _lastAdhyaya = lastAdh;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _streakDays = streak;
          _dailyMinutes = mins;
          _lastAdhyaya = lastAdh;
          _loading = false;
        });
      }
    }
  }

  void _shareVerse(String title, String body) {
    Clipboard.setData(ClipboardData(text: '$title\n\n$body\n— Sacred Scroll'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Verse copied for sharing!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final gitaWisdom = _dailyWisdom?['gita'] as Map<String, dynamic>?;
    final gurbaniWisdom = _dailyWisdom?['gurbani'] as Map<String, dynamic>?;
    final gitaRef = gitaWisdom?['canonical_ref']?.toString() ?? 'BG 2.47';
    final gitaReflection = gitaWisdom?['reflection']?.toString() ??
        'Focus on your duty without attachment to the fruits of action.';
    final gurbaniRef = gurbaniWisdom?['canonical_ref']?.toString() ?? 'Ang 1';
    final gurbaniReflection = gurbaniWisdom?['reflection']?.toString() ??
        'Ik Oankaar — One Universal Creator, Truth, Fearless, Without Hatred.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sacred Scroll'),
        actions: [
          if (auth.isAuthenticated)
            IconButton(
              tooltip: 'Sign Out',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
            )
          else
            TextButton.icon(
              onPressed: () => context.go('/login'),
              icon: const Icon(Icons.person_outline, size: 18),
              label: const Text('Sign In'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadHomeData,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_loading) const LinearProgressIndicator(),
            if (_loading) const SizedBox(height: 12),

            // 1. Reading Streak & Daily Goal Progress Ring
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      height: 52,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: (_dailyMinutes / _dailyGoal).clamp(0.0, 1.0),
                            strokeWidth: 5,
                            backgroundColor:
                                SacredColors.mutedGold.withValues(alpha: 0.2),
                            color: SacredColors.deepForestGreen,
                          ),
                          Center(
                            child: Text(
                              '$_dailyMinutes/${_dailyGoal}m',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_streakDays Day Reading Streak',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Daily Goal: $_dailyGoal min',
                            style: TextStyle(
                              fontSize: 13,
                              color: SacredColors.mutedSlate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.local_fire_department,
                        color: SacredColors.gitaAccent),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 2. Continue Reading Shortcut
            Card(
              child: ListTile(
                leading: const Icon(Icons.play_circle_fill,
                    color: SacredColors.deepForestGreen),
                title: const Text('Continue Reading'),
                subtitle: Text('Bhagavad Gita • Adhyaya $_lastAdhyaya'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => context.push('/scriptures/gita'),
              ),
            ),
            const SizedBox(height: 20),

            // 3. Verse of the Day
            Text(
              'Daily Wisdom',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bhagavad Gita • $gitaRef',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: SacredColors.gitaAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(gitaReflection),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () =>
                              _shareVerse('Bhagavad Gita • $gitaRef', gitaReflection),
                          icon: const Icon(Icons.share, size: 18),
                          label: const Text('Share'),
                        ),
                        TextButton.icon(
                          onPressed: () => context.push('/scriptures/gita'),
                          icon: const Icon(Icons.menu_book, size: 18),
                          label: const Text('Read'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sri Guru Granth Sahib Ji • $gurbaniRef',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: SacredColors.gurbaniAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(gurbaniReflection),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => _shareVerse(
                              'Sri Guru Granth Sahib Ji • $gurbaniRef',
                              gurbaniReflection),
                          icon: const Icon(Icons.share, size: 18),
                          label: const Text('Share'),
                        ),
                        TextButton.icon(
                          onPressed: () => context.push('/scriptures/gurbani'),
                          icon: const Icon(Icons.menu_book, size: 18),
                          label: const Text('Read'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 4. Reading Plans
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
                  leading:
                      Icon(Icons.calendar_today, color: SacredColors.gitaAccent),
                  title: const Text('Complete Gita in 18 Days'),
                  subtitle: const Text('1 Adhyaya per day • Beginner friendly'),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: ListTile(
                  leading:
                      Icon(Icons.menu_book, color: SacredColors.gurbaniAccent),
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
