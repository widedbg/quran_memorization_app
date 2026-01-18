import 'package:flutter/material.dart';
import '../models/quran_model.dart';
import '../services/quran_api_service.dart';
import '../services/database_service.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({super.key});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  late Future<List<Surah>> surahsFuture;
  late List<Ayah> allAyahs;
  int currentIndex = 0;
  final dbService = DatabaseService();
  final Map<String, bool> memorizedStatus = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    surahsFuture = QuranApiService.getAllSurahs();
    allAyahs = [];
    _loadAyahs();
  }

  Future<void> _loadAyahs() async {
    try {
      final surahs = await QuranApiService.getAllSurahs();
      List<Ayah> ayahs = [];

      for (var surah in surahs.take(5)) {
        // Load first 5 Surahs
        try {
          final surahWithVerses = await QuranApiService.getSurahWithVerses(
            surah.number,
          );
          ayahs.addAll(surahWithVerses.ayahs);
        } catch (e) {
          print('Error loading surah ${surah.number}: $e');
        }
      }

      final memorized = await dbService.getAllMemorized();
      for (var record in memorized) {
        memorizedStatus['${record.surahNumber}_${record.ayahNumber}'] = true;
      }

      setState(() {
        allAyahs = ayahs;
        isLoading = false;
      });
    } catch (e) {
      print('Error loading ayahs: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _markMemorized() async {
    if (currentIndex >= allAyahs.length) return;

    final ayah = allAyahs[currentIndex];
    final key = '${ayah.surahNumber}_${ayah.number}';
    final isMemorized = memorizedStatus[key] ?? false;

    if (isMemorized) {
      await dbService.removeMemorized(ayah.surahNumber, ayah.number);
      memorizedStatus.remove(key);
    } else {
      final record = MemorizationRecord(
        id: DateTime.now().millisecondsSinceEpoch + currentIndex,
        ayahNumber: ayah.number,
        surahNumber: ayah.surahNumber,
        dateMemorized: DateTime.now(),
        lastReviewDate: DateTime.now(),
      );
      await dbService.addMemorized(record);
      memorizedStatus[key] = true;
    }

    setState(() {});
  }

  void _nextAyah() {
    if (currentIndex < allAyahs.length - 1) {
      setState(() {
        currentIndex++;
      });
    }
  }

  void _previousAyah() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || allAyahs.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('بطاقات'),
          backgroundColor: const Color(0xFF1F3A5F),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final ayah = allAyahs[currentIndex];
    final key = '${ayah.surahNumber}_${ayah.number}';
    final isMemorized = memorizedStatus[key] ?? false;
    final progress = ((currentIndex + 1) / allAyahs.length * 100)
        .toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('بطاقات'),
        backgroundColor: const Color(0xFF1F3A5F),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Progress
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'البطاقة ${currentIndex + 1}/${allAyahs.length}',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                      textDirection: TextDirection.rtl,
                    ),
                    Text(
                      '$progress%',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (currentIndex + 1) / allAyahs.length,
                    minHeight: 8,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Flashcard
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF1F3A5F).withOpacity(0.8),
                          const Color(0xFF2A5B8F),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'سورة ${ayah.surahNumber}:${ayah.number}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          ayah.text,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            height: 1.8,
                            fontFamily: 'Arabic',
                          ),
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          'اضغط لتحديد المحفوظ',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Controls
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton.extended(
                  onPressed: _previousAyah,
                  backgroundColor: Colors.grey,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('السابقة'),
                ),
                FloatingActionButton(
                  onPressed: _markMemorized,
                  backgroundColor: isMemorized
                      ? Colors.green
                      : const Color(0xFF1F3A5F),
                  child: Icon(
                    isMemorized ? Icons.done_all : Icons.check,
                    color: Colors.white,
                  ),
                ),
                FloatingActionButton.extended(
                  onPressed: _nextAyah,
                  backgroundColor: const Color(0xFF1F3A5F),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('التالية'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
