/// Model for Quranic Surahs (Chapters)
class Surah {
  final int number;
  final String nameArabic;
  final int versesCount;
  final String revelation;
  final List<Ayah> ayahs;

  Surah({
    required this.number,
    required this.nameArabic,
    required this.versesCount,
    required this.revelation,
    required this.ayahs,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      number: json['number'] as int,
      nameArabic: json['name'] as String? ?? '',
      versesCount: json['numberOfAyahs'] as int? ?? 0,
      revelation: json['revelationType'] as String? ?? 'Meccan',
      ayahs: [],
    );
  }
}

/// Model for individual verses (Ayahs)
class Ayah {
  final int number;
  final String text; // Arabic text
  final int surahNumber;
  bool isMemorized;
  bool isFavorite;

  Ayah({
    required this.number,
    required this.text,
    required this.surahNumber,
    this.isMemorized = false,
    this.isFavorite = false,
  });

  factory Ayah.fromJson(Map<String, dynamic> json, int surahNumber) {
    return Ayah(
      number: json['numberInSurah'] as int,
      text: json['text'] as String? ?? '',
      surahNumber: surahNumber,
      isMemorized: false,
      isFavorite: false,
    );
  }
}

/// Model for memorization progress
class MemorizationRecord {
  final int id;
  final int ayahNumber;
  final int surahNumber;
  final DateTime dateMemorized;
  final int reviewCount;
  final DateTime lastReviewDate;
  final double confidence; // 0.0 to 1.0

  MemorizationRecord({
    required this.id,
    required this.ayahNumber,
    required this.surahNumber,
    required this.dateMemorized,
    this.reviewCount = 0,
    required this.lastReviewDate,
    this.confidence = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ayahNumber': ayahNumber,
      'surahNumber': surahNumber,
      'dateMemorized': dateMemorized.toIso8601String(),
      'reviewCount': reviewCount,
      'lastReviewDate': lastReviewDate.toIso8601String(),
      'confidence': confidence,
    };
  }

  factory MemorizationRecord.fromMap(Map<String, dynamic> map) {
    return MemorizationRecord(
      id: map['id'] as int,
      ayahNumber: map['ayahNumber'] as int,
      surahNumber: map['surahNumber'] as int,
      dateMemorized: DateTime.parse(map['dateMemorized'] as String),
      reviewCount: map['reviewCount'] as int? ?? 0,
      lastReviewDate: DateTime.parse(map['lastReviewDate'] as String),
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Model for user settings
class UserSettings {
  String fontSize;
  String theme;
  bool enableNotifications;

  UserSettings({
    this.fontSize = 'large',
    this.theme = 'light',
    this.enableNotifications = true,
  });
}
