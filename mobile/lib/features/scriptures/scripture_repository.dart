import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../authentication/auth_provider.dart';
import 'scripture_models.dart';

final scriptureRepositoryProvider = Provider<ScriptureRepository>(
  (ref) => ScriptureRepository(ref),
);

class ScriptureRepository {
  ScriptureRepository(this._ref);

  final Ref _ref;

  Future<List<GitaShloka>> getGitaShlokas(int adhyaya, {String lang = 'en'}) async {
    final cacheKey = 'cache_gita_adhyaya_${adhyaya}_$lang';
    final prefs = await SharedPreferences.getInstance();

    try {
      final client = _ref.read(apiClientProvider);
      final response = await client.dio.get(
        '/scriptures/gita/chapters/$adhyaya/shlokas',
        queryParameters: {'lang': lang},
      );
      final list = (response.data as List<dynamic>)
          .map((e) => GitaShloka.fromJson(e as Map<String, dynamic>))
          .toList();
      if (list.isNotEmpty) {
        await prefs.setString(
          cacheKey,
          jsonEncode(list.map((e) => e.toJson()).toList()),
        );
        return list;
      }
    } catch (_) {
      // Fall back to offline cache or sample development fixture.
    }

    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      final decoded = jsonDecode(cached) as List<dynamic>;
      return decoded
          .map((e) => GitaShloka.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return _sampleGitaFixture(adhyaya);
  }

  Future<List<GurbaniShabad>> getGurbaniAng(int ang) async {
    final cacheKey = 'cache_gurbani_ang_$ang';
    final prefs = await SharedPreferences.getInstance();

    try {
      final client = _ref.read(apiClientProvider);
      final response = await client.dio.get('/scriptures/gurbani/angs/$ang');
      final list = (response.data as List<dynamic>)
          .map((e) => GurbaniShabad.fromJson(e as Map<String, dynamic>))
          .toList();
      if (list.isNotEmpty) {
        await prefs.setString(
          cacheKey,
          jsonEncode(list.map((e) => e.toJson()).toList()),
        );
        return list;
      }
    } catch (_) {
      // Fall back to offline cache or sample development fixture.
    }

    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      final decoded = jsonDecode(cached) as List<dynamic>;
      return decoded
          .map((e) => GurbaniShabad.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return _sampleGurbaniFixture(ang);
  }

  List<GitaShloka> _sampleGitaFixture(int adhyaya) {
    if (adhyaya == 2) {
      return const [
        GitaShloka(
          canonicalRef: 'BG 2.47',
          adhyaya: 2,
          shloka: 47,
          sanskrit:
              'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥',
          transliteration:
              'karmaṇy-evādhikāras te mā phaleṣu kadācana\nmā karma-phala-hetur bhūr mā te saṅgo ’stv akarmaṇi',
          translation:
              'You have a right to perform your prescribed duty, but you are not entitled to the fruits of action. Never consider yourself the cause of the results of your activities, and never be attached to not doing your duty.',
        ),
      ];
    }
    return [
      GitaShloka(
        canonicalRef: 'BG $adhyaya.1',
        adhyaya: adhyaya,
        shloka: 1,
        sanskrit: 'धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः।',
        transliteration: 'dharma-kṣetre kuru-kṣetre samavetā yuyutsavaḥ',
        translation:
            'Sample development fixture for Adhyaya $adhyaya. Connect verified Gita dataset in production.',
      ),
    ];
  }

  List<GurbaniShabad> _sampleGurbaniFixture(int ang) {
    return [
      GurbaniShabad(
        canonicalRef: 'SGGS Ang $ang Shabad 1',
        ang: ang,
        raag: ang == 1 ? 'Japji Sahib' : 'Sri Raag',
        shabadNumber: 1,
        mahalla: 'Mahalla 1',
        panktis: const [
          GurbaniPankti(
            lineNumber: 1,
            gurmukhi: 'ੴ ਸਤਿ ਨਾਮੁ ਕਰਤਾ ਪੁਰਖੁ ਨਿਰਭਉ ਨਿਰਵੈਰੁ ॥',
          ),
          GurbaniPankti(
            lineNumber: 2,
            gurmukhi: 'ਅਕਾਲ ਮੂਰਤਿ ਅਜੂਨੀ ਸੈਭੰ ਗੁਰ ਪ੍ਰਸਾਦਿ ॥',
          ),
        ],
        transliteration:
            'Ik Oankaar Sat Naam Kartaa Purakh Nirbhau Nirvair\nAkaal Moorat Ajoonee Saibhang Gur Prasaad',
        translation:
            'One Universal Creator God. The Name Is Truth. Creative Being Personified. No Fear. No Hatred. Image Of The Undying, Beyond Birth, Self-Existent. By Guru\'s Grace.',
      ),
    ];
  }
}
