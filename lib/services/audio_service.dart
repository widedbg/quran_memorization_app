import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'dart:async';

/// AudioService for Qur'an Memorization
/// Implements: Auditory Reinforcement & Sequential Linking
///
/// Based on traditional Hafiz methodology:
/// - Repetition with configurable count
/// - Proper Tajweed pronunciation
/// - Sequential playback (previous + current Ayah)
class AudioService {
  static final AudioService _instance = AudioService._internal();
  late AudioPlayer _audioPlayer;
  String? _currentUrl;
  bool _isPlaying = false;

  factory AudioService() {
    return _instance;
  }

  AudioService._internal() {
    _audioPlayer = AudioPlayer();
  }

  Future<void> initialize() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
  }

  /// Get audio URL for a specific Ayah
  /// Using Quran.com API with individual Ayah audio files
  /// Mishari Al-Afasy (الشيخ مشاري العفاسي)
  String getAyahAudioUrl(int surahNumber, int ayahNumber) {
    // Individual Ayah audio file format: {surah}{ayah}.mp3
    // Example: Surah 1 Ayah 1 = 001001.mp3
    final formattedSurah = surahNumber.toString().padLeft(3, '0');
    final formattedAyah = ayahNumber.toString().padLeft(3, '0');
    return 'https://audio.qurancdn.com/recitations/ar-ar/mishari_al_afasy/$formattedSurah$formattedAyah.mp3';
  }

  /// Play Ayah audio with repetition
  ///
  /// [surahNumber] - Surah number (1-114)
  /// [ayahNumber] - Ayah number within Surah
  /// [repetitions] - Number of times to repeat (default: 3)
  Future<void> playAyahWithRepetition(
    int surahNumber,
    int ayahNumber, {
    int repetitions = 3,
  }) async {
    try {
      print('🎵 Starting memorization: Surah $surahNumber:$ayahNumber');
      print('📢 Repetitions: $repetitions');

      final url = getAyahAudioUrl(surahNumber, ayahNumber);

      // Load audio once
      if (_currentUrl != url) {
        print('⏳ Loading audio...');
        await _audioPlayer
            .setUrl(url)
            .timeout(
              const Duration(seconds: 15),
              onTimeout: () =>
                  throw TimeoutException('Audio load timeout', Duration.zero),
            );
        _currentUrl = url;
        print('✅ Audio loaded successfully');
      }

      print('▶️ Beginning repetition loop...');

      for (int i = 1; i <= repetitions; i++) {
        print('🔁 Repetition $i/$repetitions');

        // Seek to beginning for this Ayah
        await _audioPlayer.seek(Duration.zero);
        await _audioPlayer.play();
        _isPlaying = true;

        // Wait for audio to complete (get actual duration)
        final duration = _audioPlayer.duration ?? const Duration(seconds: 8);
        await Future.delayed(duration + const Duration(milliseconds: 500));

        if (i < repetitions) {
          print('⏸️ Short pause before next repetition');
          await Future.delayed(const Duration(milliseconds: 300));
        }
      }

      _isPlaying = false;
      print('✅ Repetition cycle complete');
    } catch (e) {
      print('❌ Error in repetition: $e');
      _isPlaying = false;
      rethrow;
    }
  }

  /// Play previous Ayah + current Ayah (Sequential Linking)
  ///
  /// Based on principle: "Each new Ayah is linked to the previous one"
  Future<void> playSequentialAyahs(
    int surahNumber,
    int previousAyahNumber,
    int currentAyahNumber,
  ) async {
    try {
      print('🔗 Sequential Linking: $previousAyahNumber → $currentAyahNumber');

      // Play previous Ayah
      print('▶️ Playing Previous Ayah: $previousAyahNumber');
      final previousUrl = getAyahAudioUrl(surahNumber, previousAyahNumber);
      await _audioPlayer.setUrl(previousUrl);
      _currentUrl = previousUrl;

      await _audioPlayer.play();
      _isPlaying = true;

      // Wait for previous Ayah to complete
      final previousDuration =
          _audioPlayer.duration ?? const Duration(seconds: 5);
      await Future.delayed(
        previousDuration + const Duration(milliseconds: 200),
      );

      // Small pause between Ayat
      await Future.delayed(const Duration(milliseconds: 300));

      // Play current Ayah
      print('▶️ Playing Current Ayah: $currentAyahNumber');
      final currentUrl = getAyahAudioUrl(surahNumber, currentAyahNumber);
      await _audioPlayer.setUrl(currentUrl);
      _currentUrl = currentUrl;

      await _audioPlayer.play();
      final currentDuration =
          _audioPlayer.duration ?? const Duration(seconds: 5);
      await Future.delayed(currentDuration + const Duration(milliseconds: 200));

      _isPlaying = false;
      print('✅ Sequential linking complete');
    } catch (e) {
      print('❌ Error in sequential linking: $e');
      _isPlaying = false;
      rethrow;
    }
  }

  /// Simple play for review/revision
  Future<void> play(int surahNumber) async {
    try {
      final url = getAyahAudioUrl(surahNumber, 1);

      if (_currentUrl != url) {
        await _audioPlayer.setUrl(url);
        _currentUrl = url;
      }

      await _audioPlayer.play();
      _isPlaying = true;
    } catch (e) {
      print('❌ Error playing: $e');
      rethrow;
    }
  }

  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
      _isPlaying = false;
    } catch (e) {
      print('Error pausing: $e');
    }
  }

  Future<void> resume() async {
    try {
      await _audioPlayer.play();
      _isPlaying = true;
    } catch (e) {
      print('Error resuming: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
      _currentUrl = null;
    } catch (e) {
      print('Error stopping: $e');
    }
  }

  /// Seek to position in audio
  Future<void> seek(Duration position) async {
    try {
      await _audioPlayer.seek(position);
    } catch (e) {
      print('Error seeking: $e');
    }
  }

  // Getters and streams
  bool get isPlaying => _isPlaying;
  Duration get position => _audioPlayer.position;
  Duration? get duration => _audioPlayer.duration;

  Stream<Duration> get positionStream => _audioPlayer.positionStream;
  Stream<Duration?> get durationStream => _audioPlayer.durationStream;
  Stream<PlayerState> get playerStateStream => _audioPlayer.playerStateStream;

  Future<void> dispose() async {
    await _audioPlayer.dispose();
  }
}
