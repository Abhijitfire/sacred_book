import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/sacred_theme.dart';

class ScripturesScreen extends StatelessWidget {
  const ScripturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scriptures')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _ScriptureCard(
            title: 'Bhagavad Gita',
            nativeTitle: 'श्रीमद्भगवद्गीता',
            subtitle:
                'Sanskrit • Transliteration • Translation • Adhyaya & Shloka navigation',
            accentColor: SacredColors.gitaAccent,
            onTap: () => context.push('/scriptures/gita'),
          ),
          const SizedBox(height: 16),
          _ScriptureCard(
            title: 'Sri Guru Granth Sahib Ji',
            nativeTitle: 'ਸ੍ਰੀ ਗੁਰੂ ਗ੍ਰੰਥ ਸਾਹਿਬ ਜੀ',
            subtitle:
                'Gurmukhi • Transliteration • Translation • Ang, Raag & Shabad navigation',
            accentColor: SacredColors.gurbaniAccent,
            onTap: () => context.push('/scriptures/gurbani'),
          ),
        ],
      ),
    );
  }
}

class _ScriptureCard extends StatelessWidget {
  const _ScriptureCard({
    required this.title,
    required this.nativeTitle,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final String nativeTitle;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nativeTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: SacredColors.mutedSlate,
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Open Reader',
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward, size: 18, color: accentColor),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
