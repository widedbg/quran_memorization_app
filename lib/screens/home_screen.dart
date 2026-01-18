import 'package:flutter/material.dart';
import '../models/quran_model.dart';
import '../services/quran_api_service.dart';
import '../services/database_service.dart';
import 'memorization_mode_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Surah>> surahsFuture;
  late List<Surah> allSurahs;
  late List<Surah> filteredSurahs;
  final searchController = TextEditingController();
  final dbService = DatabaseService();
  int memorizedCount = 0;

  @override
  void initState() {
    super.initState();
    surahsFuture = QuranApiService.getAllSurahs();
    allSurahs = [];
    filteredSurahs = [];
    _loadMemorizedCount();
  }

  Future<void> _loadMemorizedCount() async {
    final count = await dbService.getTotalMemorized();
    setState(() {
      memorizedCount = count;
    });
  }

  void _filterSurahs(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredSurahs = allSurahs;
      } else {
        filteredSurahs = allSurahs
            .where(
              (surah) =>
                  surah.nameArabic.contains(query) ||
                  surah.number.toString().contains(query),
            )
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('حفظ القرآن الكريم'),
        elevation: 0,
        backgroundColor: const Color(0xFF1F3A5F),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: searchController,
              onChanged: _filterSurahs,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'ابحث عن سورة...',
                hintTextDirection: TextDirection.rtl,
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          // Statistics Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('إجمالي السور', '114', Colors.blue),
                _buildStatCard(
                  'محفوظ',
                  memorizedCount.toString(),
                  Colors.green,
                ),
                _buildStatCard(
                  'المتبقي',
                  '${1856 - memorizedCount}',
                  Colors.orange,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Surahs List
          Expanded(
            child: FutureBuilder<List<Surah>>(
              future: surahsFuture,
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
                if (!snapshot.hasData) {
                  return const Center(child: Text('لا توجد بيانات'));
                }

                allSurahs = snapshot.data!;
                filteredSurahs = allSurahs;

                return ListView.builder(
                  itemCount: filteredSurahs.length,
                  itemBuilder: (context, index) {
                    final surah = filteredSurahs[index];
                    return _buildSurahCard(context, surah);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: color.withOpacity(0.1),
          ),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSurahCard(BuildContext context, Surah surah) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF1F3A5F),
          ),
          child: Center(
            child: Text(
              surah.number.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),
        title: Text(
          surah.nameArabic,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const SizedBox(height: 4),
            Text(
              '${surah.versesCount} آية • ${surah.revelation}',
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    MemorizationModeScreen(surah: surah, startingAyahNumber: 1),
              ),
            );
          },
          icon: const Icon(Icons.play_arrow, size: 16),
          label: const Text('ابدأ'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          ),
        ),
        onTap: () {
          Navigator.pushNamed(context, '/surah-detail', arguments: surah);
        },
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
