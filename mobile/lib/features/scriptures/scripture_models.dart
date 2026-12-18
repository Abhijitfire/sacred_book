class GitaShloka {
  const GitaShloka({
    required this.canonicalRef,
    required this.adhyaya,
    required this.shloka,
    required this.sanskrit,
    required this.transliteration,
    required this.translation,
  });

  final String canonicalRef;
  final int adhyaya;
  final int shloka;
  final String sanskrit;
  final String transliteration;
  final String translation;

  factory GitaShloka.fromJson(Map<String, dynamic> json) {
    return GitaShloka(
      canonicalRef: json['canonical_ref'] as String,
      adhyaya: json['adhyaya_number'] as int? ?? 1,
      shloka: json['shloka_number'] as int? ?? 1,
      sanskrit: json['original_text'] as String,
      transliteration: json['transliteration'] as String? ?? '',
      translation: json['translation'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'canonical_ref': canonicalRef,
        'adhyaya_number': adhyaya,
        'shloka_number': shloka,
        'original_text': sanskrit,
        'transliteration': transliteration,
        'translation': translation,
      };
}

class GurbaniPankti {
  const GurbaniPankti({
    required this.lineNumber,
    required this.gurmukhi,
  });

  final int lineNumber;
  final String gurmukhi;

  factory GurbaniPankti.fromJson(Map<String, dynamic> json) {
    return GurbaniPankti(
      lineNumber: json['line_number'] as int? ?? 1,
      gurmukhi: json['original_text'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'line_number': lineNumber,
        'original_text': gurmukhi,
      };
}

class GurbaniShabad {
  const GurbaniShabad({
    required this.canonicalRef,
    required this.ang,
    required this.raag,
    required this.shabadNumber,
    required this.mahalla,
    required this.panktis,
    required this.transliteration,
    required this.translation,
  });

  final String canonicalRef;
  final int ang;
  final String raag;
  final int shabadNumber;
  final String mahalla;
  final List<GurbaniPankti> panktis;
  final String transliteration;
  final String translation;

  factory GurbaniShabad.fromJson(Map<String, dynamic> json) {
    final rawLines = json['lines'] as List<dynamic>? ?? [];
    return GurbaniShabad(
      canonicalRef: json['canonical_ref'] as String,
      ang: json['ang_number'] as int? ?? 1,
      raag: json['raag_name'] as String? ?? 'Japji Sahib',
      shabadNumber: json['shabad_number'] as int? ?? 1,
      mahalla: json['mahalla'] as String? ?? 'Mahalla 1',
      panktis: rawLines
          .map((e) => GurbaniPankti.fromJson(e as Map<String, dynamic>))
          .toList(),
      transliteration: json['transliteration'] as String? ?? '',
      translation: json['translation'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'canonical_ref': canonicalRef,
        'ang_number': ang,
        'raag_name': raag,
        'shabad_number': shabadNumber,
        'mahalla': mahalla,
        'lines': panktis.map((e) => e.toJson()).toList(),
        'transliteration': transliteration,
        'translation': translation,
      };
}
