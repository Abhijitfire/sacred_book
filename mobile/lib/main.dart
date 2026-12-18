import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/sacred_theme.dart';

void main() {
  runApp(const ProviderScope(child: SacredScrollApp()));
}

class SacredScrollApp extends StatelessWidget {
  const SacredScrollApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sacred Scroll',
      debugShowCheckedModeBanner: false,
      theme: SacredTheme.light(),
      darkTheme: SacredTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
