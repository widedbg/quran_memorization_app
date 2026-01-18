import 'package:flutter/material.dart';
import '../models/quran_model.dart';
import '../services/quran_api_service.dart';
import '../services/database_service.dart';
import '../services/audio_service.dart';

/// MemorizationMode Screen
///
/// Implements the traditional Qur'an memorization methodology:
/// 1. Ayah-level learning (one Ayah at a time)
/// 2. Auditory reinforcement (with repetition)
/// 3. Active recall (hide/show text)
/// 4. Sequential linking (previous + current)
/// 5. Progress validation (mark as memorized)
/// 6. Revision tracking (Murājaʿa)
class MemorizationModeScreen extends StatefulWidget {
  final Surah surah;
  final int startingAyahNumber;

  const MemorizationModeScreen({
    super.key,
    required this.surah,
    required this.startingAyahNumber,
  });

  @override
  State<MemorizationModeScreen> createState() => _MemorizationModeScreenState();
}

class _MemorizationModeScreenState extends State<MemorizationModeScreen> {
  late Future<Surah> surahFuture;
  final audioService = AudioService();
  final dbService = DatabaseService();

  int currentAyahIndex = 0;
  bool showAyahText = true;
  bool isAudioPlaying = false;
  int repetitionCount = 1;
  int maxRepetitions = 3;

  late List<Ayah> ayahs;
  Ayah? currentAyah;
  Ayah? previousAyah;

  @override
  void initState() {
    super.initState();
    audioService.initialize();
    surahFuture = QuranApiService.getSurahWithVerses(widget.surah.number);
    _loadSurah();
  }

  Future<void> _loadSurah() async {
    try {
      final surah = await QuranApiService.getSurahWithVerses(
        widget.surah.number,
      );
      setState(() {
        ayahs = surah.ayahs;
        // Find starting Ayah index
        currentAyahIndex = ayahs.indexWhere(
          (a) => a.number == widget.startingAyahNumber,
        );
        if (currentAyahIndex == -1) currentAyahIndex = 0;

        _updateCurrentAyah();
      });
    } catch (e) {
      print('Error loading Surah: $e');
    }
  }

  void _updateCurrentAyah() {
    if (currentAyahIndex < ayahs.length) {
      currentAyah = ayahs[currentAyahIndex];
      previousAyah = currentAyahIndex > 0 ? ayahs[currentAyahIndex - 1] : null;
    }
  }

  /// Play current Ayah with repetition
  /// Audio is optional - app continues if audio fails
  Future<void> _playAyahWithRepetition() async {
    if (currentAyah == null) return;

    try {
      setState(() => isAudioPlaying = true);

      await audioService.playAyahWithRepetition(
        widget.surah.number,
        currentAyah!.number,
        repetitions: maxRepetitions,
      );

      setState(() => isAudioPlaying = false);
    } catch (e) {
      // Audio is optional - silently continue
      print('⚠️ Audio playback unavailable: $e');
      setState(() => isAudioPlaying = false);
    }
  }

  /// Play sequential linking: previous + current
  /// Audio is optional - app continues if audio fails
  Future<void> _playSequentialLinking() async {
    if (currentAyah == null || previousAyah == null) return;

    try {
      setState(() => isAudioPlaying = true);

      await audioService.playSequentialAyahs(
        widget.surah.number,
        previousAyah!.number,
        currentAyah!.number,
      );

      setState(() => isAudioPlaying = false);
    } catch (e) {
      // Audio is optional - silently continue
      print('⚠️ Sequential linking audio unavailable: $e');
      setState(() => isAudioPlaying = false);
    }
  }

  /// Mark current Ayah as memorized with initial confidence
  Future<void> _markAsMemorized() async {
    if (currentAyah == null) return;

    try {
      final record = MemorizationRecord(
        id: DateTime.now().millisecondsSinceEpoch,
        ayahNumber: currentAyah!.number,
        surahNumber: widget.surah.number,
        dateMemorized: DateTime.now(),
        reviewCount: 0,
        lastReviewDate: DateTime.now(),
        confidence: 70, // Start with 70% confidence (needs review)
      );

      print(
        '💾 Saving to database: Surah ${record.surahNumber}:${record.ayahNumber}',
      );
      final result = await dbService.addMemorized(record);
      print('✅ Database save result: $result');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ تم تحديد الآية ${currentAyah!.number} كمحفوظة • ستحتاج للمراجعة',
            textDirection: TextDirection.rtl,
          ),
          backgroundColor: Colors.green,
        ),
      );

      // Move to next Ayah
      _nextAyah();
    } catch (e) {
      print('❌ Error saving to database: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    }
  }

  void _nextAyah() {
    if (currentAyahIndex < ayahs.length - 1) {
      setState(() {
        currentAyahIndex++;
        repetitionCount = 1;
        showAyahText = true;
        _updateCurrentAyah();
      });
    }
  }

  void _previousAyah() {
    if (currentAyahIndex > 0) {
      setState(() {
        currentAyahIndex--;
        repetitionCount = 1;
        showAyahText = true;
        _updateCurrentAyah();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentAyah == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('وضع الحفظ')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('وضع الحفظ'),
            Text(
              'سورة ${widget.surah.nameArabic} • الآية ${currentAyah!.number}/${ayahs.length}',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1F3A5F),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Progress Card
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'التقدم',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: (currentAyahIndex + 1) / ayahs.length,
                        minHeight: 8,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'الآية ${currentAyahIndex + 1} من ${ayahs.length}',
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Main Ayah Display Card
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF1F3A5F).withOpacity(0.9),
                        const Color(0xFF2A5B8F),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Ayah Reference
                      Text(
                        'سورة ${widget.surah.nameArabic}:${currentAyah!.number}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Ayah Text (toggleable)
                      if (showAyahText)
                        Text(
                          currentAyah!.text,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            height: 1.8,
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 40,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white30),
                          ),
                          child: const Text(
                            '؟',
                            style: TextStyle(
                              fontSize: 48,
                              color: Colors.white30,
                            ),
                          ),
                        ),

                      const SizedBox(height: 20),

                      // Toggle Text Button
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() => showAyahText = !showAyahText);
                        },
                        icon: Icon(
                          showAyahText
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        label: Text(
                          showAyahText ? 'إخفاء النص' : 'إظهار النص',
                          textDirection: TextDirection.rtl,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.2),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Audio Controls Section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'التعزيز السمعي',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Repetition Count Slider
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'عدد التكرارات: $maxRepetitions',
                            textDirection: TextDirection.rtl,
                          ),
                          Slider(
                            value: maxRepetitions.toDouble(),
                            min: 1,
                            max: 5,
                            divisions: 4,
                            label: maxRepetitions.toString(),
                            onChanged: (value) {
                              setState(() => maxRepetitions = value.toInt());
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Audio Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Play with Repetition
                          Column(
                            children: [
                              FloatingActionButton(
                                onPressed: isAudioPlaying
                                    ? null
                                    : _playAyahWithRepetition,
                                backgroundColor: isAudioPlaying
                                    ? Colors.grey
                                    : Colors.blue,
                                child: const Icon(
                                  Icons.repeat,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'تكرار',
                                textDirection: TextDirection.rtl,
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),

                          // Sequential Linking (if previous exists)
                          if (previousAyah != null)
                            Column(
                              children: [
                                FloatingActionButton(
                                  onPressed: isAudioPlaying
                                      ? null
                                      : _playSequentialLinking,
                                  backgroundColor: isAudioPlaying
                                      ? Colors.grey
                                      : Colors.orange,
                                  child: const Icon(
                                    Icons.link,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'ربط',
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _previousAyah,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('السابقة'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _markAsMemorized,
                    icon: const Icon(Icons.check),
                    label: const Text('محفوظة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _nextAyah,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('التالية'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    audioService.dispose();
    super.dispose();
  }
}
