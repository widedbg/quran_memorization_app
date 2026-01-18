# Quick Start Guide - Quran Memorization App

## 🚀 Getting Started in 5 Minutes

### Step 1: Verify Flutter Installation

```bash
flutter --version
flutter doctor
```

### Step 2: Navigate to Project Directory

```bash
cd c:\Users\wided\Desktop\flutter\flutters\coolapp
```

### Step 3: Install Dependencies

```bash
flutter pub get
```

### Step 4: Run the App

```bash
flutter run
```

Or with a specific device:

```bash
flutter run -d <device_id>
```

## 📱 Supported Devices

- Android 6.0+ (API level 21+)
- iOS 11.0+
- Web browsers (Chrome, Firefox, Safari)
- Windows 10+
- macOS 10.13+
- Linux

## 🎯 Main Features Quick Reference

| Feature            | Access        | How It Works                              |
| ------------------ | ------------- | ----------------------------------------- |
| **Browse Surahs**  | Home Tab      | Tap a Surah to see all verses             |
| **Study Verses**   | Surah Detail  | Click checkmark to mark as memorized      |
| **Flashcards**     | Flashcard Tab | Tap card to flip, use buttons to navigate |
| **Track Progress** | Progress Tab  | View overall and per-Surah statistics     |
| **Favorites**      | Favorites Tab | Mark verses with heart icon               |
| **Settings**       | Settings Tab  | Customize display and preferences         |

## 🔧 Project Structure Overview

```
coolapp/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/
│   │   └── quran_model.dart        # Data structures
│   ├── services/
│   │   └── quran_data_service.dart # Data provider
│   └── screens/
│       ├── home_screen.dart
│       ├── surah_detail_screen.dart
│       ├── flashcard_screen.dart
│       ├── progress_screen.dart
│       ├── favorites_screen.dart
│       └── settings_screen.dart
├── test/                            # Test files
├── pubspec.yaml                    # Dependencies
└── android/, ios/, web/, ...       # Platform-specific code
```

## 💡 Key Code Locations

### Data Models

**File:** `lib/models/quran_model.dart`

- `Surah` - Chapter model
- `Ayah` - Verse model
- `MemorizationProgress` - Progress tracking
- `UserSettings` - User preferences

### Data Source

**File:** `lib/services/quran_data_service.dart`

- `getAllSurahs()` - Get all chapters
- `_getSurahAyahs()` - Get verses for a chapter
- `getSurahByNumber()` - Find specific chapter
- `searchSurahs()` - Search functionality

### Screens

- **HomeScreen** - Main Surah listing and search
- **SurahDetailScreen** - View and mark verses
- **FlashcardScreen** - Interactive study mode
- **ProgressScreen** - Statistics and tracking
- **FavoritesScreen** - Bookmarked verses
- **SettingsScreen** - App configuration

## 🔄 Navigation Flow

```
┌─────────────────────────────────────────┐
│         Main Navigation                  │
│  (Bottom Tab Bar - 3 main sections)     │
└─────────────────────────────────────────┘
        │              │              │
        ▼              ▼              ▼
    Home Tab    Flashcard Tab    Settings Tab
        │
        ├─► Surah List
        │      │
        │      ▼
        └─► Surah Detail (verses)
```

## 📝 Common Tasks

### Adding a New Surah

1. Open `lib/services/quran_data_service.dart`
2. Add entry in `getAllSurahs()` method
3. Add verses in `_getSurahAyahs()` method

### Changing App Colors

1. Open `lib/main.dart`
2. Find `seedColor: const Color(0xFF1F3A5F)`
3. Replace with desired color code

### Modifying a Screen

1. Go to `lib/screens/` directory
2. Edit the corresponding `.dart` file
3. Changes will hot-reload automatically

## 🐛 Troubleshooting

### App won't run

```bash
# Clean build cache
flutter clean
flutter pub get
flutter run
```

### Slow performance

```bash
# Build in release mode
flutter run --release
```

### Dependencies error

```bash
# Update pub cache
flutter pub upgrade
flutter pub get
```

### Emulator not found

```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device_id>
```

## 📚 Sample Data

Current app includes:

- ✅ Surah Al-Fatiha (7 verses)
- ✅ Surah Al-Baqarah (3 sample verses)
- ✅ Surah Al-Imran (2 sample verses)
- ✅ Surah An-Nisa (1 sample verse)
- ✅ Surah Al-Maidah (1 sample verse)

**Total:** 5 Surahs with 14 verses

## 🎨 UI/UX Tips

- **Search:** Use search bar to find Surahs quickly
- **Favorites:** Mark important verses for quick access
- **Progress:** Check the progress tab to monitor memorization
- **Flashcards:** Best for daily memorization practice
- **Settings:** Adjust text size for comfortable reading

## ⚡ Performance Notes

- App uses efficient list building with `ListView.builder()`
- Navigation is optimized for smooth transitions
- State management is kept simple for fast rebuilds

## 📲 Building for Different Platforms

### Android

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### iOS

```bash
flutter build ios --release
# Output: build/ios/iphoneos/Runner.app
```

### Web

```bash
flutter build web
# Output: build/web/
```

## 🔐 Important Notes

- ⚠️ Data is not persisted (resets on app restart)
- ⚠️ Only sample data included (not complete Quran)
- ⚠️ No user authentication implemented
- ⚠️ No internet connectivity required (offline only)

## 📞 Need Help?

1. Check the main [APP_FEATURES.md](APP_FEATURES.md) for detailed documentation
2. Review error messages in the console
3. Run `flutter doctor` to check environment setup
4. Check Flutter documentation: https://flutter.dev/docs

## 🎓 Learning Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language](https://dart.dev)
- [Material Design](https://material.io/design)
- [Flutter Cookbook](https://flutter.dev/docs/cookbook)

---

**Happy Memorizing! 📖✨**
