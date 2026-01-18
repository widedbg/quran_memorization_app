import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/quran_model.dart';

class QuranApiService {
  static const String baseUrl = 'https://api.alquran.cloud/v1';

  /// Get all Surahs with metadata
  static Future<List<Surah>> getAllSurahs() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/surah'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List<dynamic> surahs = json['data'] ?? [];
        return surahs.map((surah) => Surah.fromJson(surah)).toList();
      } else {
        throw Exception('Failed to load Surahs');
      }
    } catch (e) {
      throw Exception('Error fetching Surahs: $e');
    }
  }

  /// Get a specific Surah with all verses
  static Future<Surah> getSurahWithVerses(int surahNumber) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/surah/$surahNumber'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final surahData = json['data'] as Map<String, dynamic>;

        final surah = Surah.fromJson(surahData);

        final ayahs =
            (surahData['ayahs'] as List<dynamic>?)
                ?.map((ayah) => Ayah.fromJson(ayah, surahNumber))
                .toList() ??
            [];

        return Surah(
          number: surah.number,
          nameArabic: surah.nameArabic,
          versesCount: surah.versesCount,
          revelation: surah.revelation,
          ayahs: ayahs,
        );
      } else {
        throw Exception('Failed to load Surah');
      }
    } catch (e) {
      throw Exception('Error fetching Surah: $e');
    }
  }

  /// Get verses for a specific range
  static Future<List<Ayah>> getVerses(
    int surahNumber, {
    int? startVerse,
    int? endVerse,
  }) async {
    try {
      final url = startVerse != null && endVerse != null
          ? '$baseUrl/surah/$surahNumber/$startVerse:$endVerse'
          : '$baseUrl/surah/$surahNumber';

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final surahData = json['data'] as Map<String, dynamic>;

        final ayahs =
            (surahData['ayahs'] as List<dynamic>?)
                ?.map((ayah) => Ayah.fromJson(ayah, surahNumber))
                .toList() ??
            [];

        return ayahs;
      } else {
        throw Exception('Failed to load verses');
      }
    } catch (e) {
      throw Exception('Error fetching verses: $e');
    }
  }

  /// Search verses by text
  static Future<List<Map<String, dynamic>>> searchVerses(String query) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/search/$query/all'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final results = json['data']['matches'] as List<dynamic>? ?? [];
        return results.cast<Map<String, dynamic>>();
      } else {
        return [];
      }
    } catch (e) {
      print('Error searching verses: $e');
      return [];
    }
  }

  /// Get Juz (part) of Quran
  static Future<List<Ayah>> getJuz(int juzNumber) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/juz/$juzNumber'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final juzData = json['data'] as Map<String, dynamic>;

        final ayahs =
            (juzData['ayahs'] as List<dynamic>?)?.map((ayah) {
              final surahNum = ayah['surah']['number'] as int;
              return Ayah.fromJson(ayah, surahNum);
            }).toList() ??
            [];

        return ayahs;
      } else {
        throw Exception('Failed to load Juz');
      }
    } catch (e) {
      throw Exception('Error fetching Juz: $e');
    }
  }

  /// Get Rub (quarter) of Quran
  static Future<List<Ayah>> getRub(int rubNumber) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/rub/$rubNumber'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final rubData = json['data'] as Map<String, dynamic>;

        final ayahs =
            (rubData['ayahs'] as List<dynamic>?)?.map((ayah) {
              final surahNum = ayah['surah']['number'] as int;
              return Ayah.fromJson(ayah, surahNum);
            }).toList() ??
            [];

        return ayahs;
      } else {
        throw Exception('Failed to load Rub');
      }
    } catch (e) {
      throw Exception('Error fetching Rub: $e');
    }
  }

  /// Check internet connectivity
  static Future<bool> hasInternetConnection() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/surah'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
