import 'package:flutter/material.dart';
import '../models/quran_model.dart';
import '../services/database_service.dart';
import '../services/quran_api_service.dart';
import 'memorization_mode_screen.dart';

/// Smart Dashboard for Intelligent Memorization
///
/// Features:
/// - Progress statistics
/// - Smart revision recommendations (spaced repetition)
/// - Confidence levels tracking
/// - Next Ayahs to memorize or review
class SmartDashboardScreen extends StatefulWidget {
  const SmartDashboardScreen({super.key});

  @override
  State<SmartDashboardScreen> createState() => _SmartDashboardScreenState();
}

class _SmartDashboardScreenState extends State<SmartDashboardScreen> {
  final dbService = DatabaseService();
  List<MemorizationRecord> allMemorized = [];
  List<MemorizationRecord> needsReview = [];
  List<MemorizationRecord> wellMemorized = [];
  Map<int, Surah> surahCache = {};

  @override
  void initState() {
    super.initState();
    _loadSmartData();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadSmartData();
    }
  }

  @override
  void deactivate() {
    _loadSmartData();
    super.deactivate();
  }

  Future<void> _loadSmartData() async {
    try {
      final memorized = await dbService.getAllMemorized();
      print('📊 Smart Dashboard loaded ${memorized.length} memorized verses');

      final now = DateTime.now();
      final needsReviewList = <MemorizationRecord>[];
      final wellMemorizedList = <MemorizationRecord>[];

      for (var record in memorized) {
        final daysSinceMemorized = now.difference(record.dateMemorized).inDays;
        final daysSinceLastReview = now
            .difference(record.lastReviewDate)
            .inDays;

        // Smart scheduling based on spaced repetition
        if (daysSinceLastReview >= _getReviewInterval(daysSinceMemorized)) {
          needsReviewList.add(record);
        } else if (record.confidence >= 90) {
          wellMemorizedList.add(record);
        }
      }

      if (mounted) {
        setState(() {
          allMemorized = memorized;
          needsReview = needsReviewList;
          wellMemorized = wellMemorizedList;
        });
      }
    } catch (e) {
      print('Error loading smart data: $e');
    }
  }

  /// Smart scheduling: when to review based on memorization date
  /// Uses spaced repetition concept
  int _getReviewInterval(int daysSinceMemorized) {
    if (daysSinceMemorized == 0) return 0; // Review same day
    if (daysSinceMemorized < 3) return 1; // Review every day
    if (daysSinceMemorized < 7) return 2; // Review every 2 days
    if (daysSinceMemorized < 14) return 3; // Review every 3 days
    if (daysSinceMemorized < 30) return 7; // Review every week
    return 14; // Review every 2 weeks
  }

  Future<void> _updateConfidence(
    MemorizationRecord record,
    double newConfidence,
  ) async {
    final updated = MemorizationRecord(
      id: record.id,
      ayahNumber: record.ayahNumber,
      surahNumber: record.surahNumber,
      dateMemorized: record.dateMemorized,
      reviewCount: record.reviewCount + 1,
      lastReviewDate: DateTime.now(),
      confidence: newConfidence,
    );

    await dbService.updateMemorized(updated);
    _loadSmartData();
  }

  Future<void> _navigateToMemorize(MemorizationRecord record) async {
    try {
      final surah = await QuranApiService.getSurahWithVerses(
        record.surahNumber,
      );
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MemorizationModeScreen(
              surah: surah,
              startingAyahNumber: record.ayahNumber,
            ),
          ),
        );
        // Reload data when returning from memorization
        _loadSmartData();
      }
    } catch (e) {
      print('Error navigating: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          // Header with statistics
          SliverAppBar(
            floating: true,
            pinned: true,
            backgroundColor: const Color(0xFF1F3A5F),
            expandedHeight: 200,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  print('🔄 Refreshing Smart Dashboard...');
                  _loadSmartData();
                },
                tooltip: 'تحديث',
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('لوحة المراقبة الذكية'),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFF1F3A5F), const Color(0xFF2A5B8F)],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatCard(
                          'المحفوظ',
                          allMemorized.length.toString(),
                          Colors.green,
                        ),
                        _buildStatCard(
                          'يحتاج مراجعة',
                          needsReview.length.toString(),
                          Colors.orange,
                        ),
                        _buildStatCard(
                          'متقن',
                          wellMemorized.length.toString(),
                          Colors.blue,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Smart recommendations
          if (needsReview.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '🔔 الآيات التي تحتاج مراجعة',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${needsReview.length} للمراجعة',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          // Review list
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index < needsReview.length) {
                  return _buildReviewCard(needsReview[index], true);
                } else if (index == needsReview.length &&
                    wellMemorized.isNotEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      '✅ آيات متقنة (${wellMemorized.length})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  );
                } else if (index > needsReview.length &&
                    index - needsReview.length - 1 < wellMemorized.length) {
                  return _buildReviewCard(
                    wellMemorized[index - needsReview.length - 1],
                    false,
                  );
                }
                return const SizedBox.shrink();
              },
              childCount:
                  needsReview.length +
                  (wellMemorized.isNotEmpty ? 1 : 0) +
                  wellMemorized.length,
            ),
          ),

          // Empty state
          if (allMemorized.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.book_outlined,
                      size: 80,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ابدأ بحفظ الآيات',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.white70),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildReviewCard(MemorizationRecord record, bool needsReview) {
    final daysSince = DateTime.now().difference(record.dateMemorized).inDays;
    final daysLastReview = DateTime.now()
        .difference(record.lastReviewDate)
        .inDays;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: needsReview ? Colors.orange[100] : Colors.green[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '${record.surahNumber}:${record.ayahNumber}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
        title: Text(
          'سورة ${record.surahNumber} • آية ${record.ayahNumber}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          children: [
            Chip(
              label: Text(
                'ثقة: ${record.confidence.toStringAsFixed(0)}%',
                style: const TextStyle(fontSize: 11),
              ),
              backgroundColor: _getConfidenceColor(record.confidence),
              labelStyle: const TextStyle(color: Colors.white, fontSize: 11),
            ),
            const SizedBox(width: 8),
            if (needsReview)
              Chip(
                label: Text(
                  'منذ $daysLastReview يوم',
                  style: const TextStyle(fontSize: 11),
                ),
                backgroundColor: Colors.orange[100],
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.arrow_forward_ios),
          onPressed: () => _navigateToMemorize(record),
        ),
        onTap: () => _navigateToMemorize(record),
      ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 90) return Colors.green;
    if (confidence >= 70) return Colors.blue;
    if (confidence >= 50) return Colors.orange;
    return Colors.red;
  }
}
