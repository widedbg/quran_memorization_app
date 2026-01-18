import 'package:flutter/material.dart';
import '../models/quran_model.dart';
import '../services/quran_api_service.dart';
import '../services/database_service.dart';

class SurahDetailScreen extends StatefulWidget {
  final Surah surah;

  const SurahDetailScreen({super.key, required this.surah});

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  late Future<Surah> surahWithVersesFuture;
  final dbService = DatabaseService();
  final Map<int, bool> memorizedStatus = {};
  final Map<int, bool> favoriteStatus = {};

  @override
  void initState() {
    super.initState();
    surahWithVersesFuture = QuranApiService.getSurahWithVerses(
      widget.surah.number,
    );
    _loadStatuses();
  }

  Future<void> _loadStatuses() async {
    final memorized = await dbService.getMemorizedBySurah(widget.surah.number);
    final favorites = await dbService.getAllFavorites();

    setState(() {
      for (var record in memorized) {
        memorizedStatus[record.ayahNumber] = true;
      }
      for (var fav in favorites) {
        if (fav['surahNumber'] == widget.surah.number) {
          favoriteStatus[fav['ayahNumber']] = true;
        }
      }
    });
  }

  Future<void> _toggleMemorized(Ayah ayah) async {
    final isMemorized = memorizedStatus[ayah.number] ?? false;

    if (isMemorized) {
      await dbService.removeMemorized(widget.surah.number, ayah.number);
    } else {
      final record = MemorizationRecord(
        id: DateTime.now().millisecondsSinceEpoch,
        ayahNumber: ayah.number,
        surahNumber: widget.surah.number,
        dateMemorized: DateTime.now(),
        lastReviewDate: DateTime.now(),
      );
      await dbService.addMemorized(record);
    }

    setState(() {
      memorizedStatus[ayah.number] = !isMemorized;
    });
  }

  Future<void> _toggleFavorite(Ayah ayah) async {
    final isFavorite = favoriteStatus[ayah.number] ?? false;

    if (isFavorite) {
      await dbService.removeFavorite(widget.surah.number, ayah.number);
    } else {
      await dbService.addFavorite(widget.surah.number, ayah.number);
    }

    setState(() {
      favoriteStatus[ayah.number] = !isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.surah.nameArabic),
        backgroundColor: const Color(0xFF1F3A5F),
        elevation: 0,
      ),
      body: FutureBuilder<Surah>(
        future: surahWithVersesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'خطأ: ${snapshot.error}',
                textDirection: TextDirection.rtl,
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.ayahs.isEmpty) {
            return const Center(child: Text('لا توجد آيات'));
          }

          final surah = snapshot.data!;
          final memorizedCount = memorizedStatus.values.where((v) => v).length;
          final progress = surah.ayahs.isEmpty
              ? 0.0
              : (memorizedCount / surah.ayahs.length);

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Surah Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: const Color(0xFF1F3A5F).withOpacity(0.1),
                  child: Column(
                    children: [
                      Text(
                        surah.nameArabic,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'عدد الآيات: ${surah.versesCount} • ${surah.revelation}',
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      // Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.grey[300],
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.green,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'التقدم: $memorizedCount/${surah.ayahs.length} آية محفوظة',
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                // Ayahs List
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: List.generate(
                      surah.ayahs.length,
                      (index) => _buildAyahCard(context, surah.ayahs[index]),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAyahCard(BuildContext context, Ayah ayah) {
    final isMemorized = memorizedStatus[ayah.number] ?? false;
    final isFavorite = favoriteStatus[ayah.number] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Ayah Header with number and actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _toggleFavorite(ayah),
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.red : Colors.grey,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _toggleMemorized(ayah),
                      icon: Icon(
                        isMemorized
                            ? Icons.check_circle
                            : Icons.check_circle_outline,
                        color: isMemorized ? Colors.green : Colors.grey,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F3A5F),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'الآية ${ayah.number}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Ayah Text (Arabic)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                ayah.text,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  height: 1.8,
                  fontFamily: 'Arabic',
                ),
              ),
            ),
            if (isMemorized)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.done_all, color: Colors.green),
                      SizedBox(width: 8),
                      Text(
                        'محفوظة ✓',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
