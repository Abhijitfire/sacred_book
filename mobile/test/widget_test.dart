import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gita/features/discover/discover_screen.dart';
import 'package:gita/features/gita/gita_reader_screen.dart';
import 'package:gita/features/gurbani/gurbani_reader_screen.dart';
import 'package:gita/features/home/home_screen.dart';
import 'package:gita/features/library/library_screen.dart';
import 'package:gita/features/search/search_screen.dart';
import 'package:gita/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('SacredScrollApp renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SacredScrollApp()));
    await tester.pumpAndSettle();

    expect(find.text('Sacred Scroll'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
  });

  testWidgets('GitaReaderScreen renders sample shloka', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: GitaReaderScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('BG 1.1'), findsOneWidget);
  });

  testWidgets('GurbaniReaderScreen renders sample Ang 1 Shabad', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: GurbaniReaderScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('SGGS Ang 1 Shabad 1'), findsOneWidget);
  });

  testWidgets('SearchScreen renders search input and filters', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SearchScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Bhagavad Gita'), findsOneWidget);
    expect(find.text('Gurbani'), findsOneWidget);
  });

  testWidgets('LibraryScreen renders Bookmarks, Notes, History tabs', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LibraryScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bookmarks'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
  });

  testWidgets('HomeScreen renders Daily Wisdom and Reading Plans', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: HomeScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daily Wisdom'), findsOneWidget);
    expect(find.text('Continue Reading'), findsOneWidget);
  });

  testWidgets('DiscoverScreen renders filters and items', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: DiscoverScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Karma Yoga: Action Without Attachment'), findsOneWidget);
  });
}
