# Quran Memorization App

A beautiful and interactive Flutter mobile application designed to help users memorize the Quran in Arabic. This app provides a comprehensive platform for Quranic study with features to track memorization progress, practice through flashcards, and maintain a collection of favorite verses.

## Features

### 📖 Surah Browser

- Browse all 114 Surahs (chapters) of the Quran
- Search functionality to quickly find specific Surahs
- Detailed view of each Surah with all verses
- Display Arabic text with transliteration and English translation
- Mark verses as memorized with visual indicators

### 🎴 Flashcard Study Mode

- Interactive flashcard system for effective memorization
- Flip between Arabic text and English translation
- Progress tracking with card counter
- Quick memorization marking
- Navigate between cards easily

### 📊 Progress Tracking

- Visual progress bars for each Surah
- Overall completion percentage
- Statistics dashboard
- Track total verses memorized
- Monitor study progress over time

### ⭐ Favorites System

- Mark important verses as favorites
- Quick access to favorite verses
- Organized collection of bookmarked content

### ⚙️ Settings

- Customizable text size
- Toggle display options (Translation, Transliteration)
- Theme selection (Light/Dark mode)
- Notification preferences
- Reset progress option

## Project Structure

```
lib/
├── main.dart                 # App entry point and navigation
├── models/
│   └── quran_model.dart     # Data models (Surah, Ayah, Progress)
├── services/
│   └── quran_data_service.dart  # Quran data provider
└── screens/
    ├── home_screen.dart      # Surah list and search
    ├── surah_detail_screen.dart  # Surah detail with verses
    ├── flashcard_screen.dart # Flashcard study mode
    ├── favorites_screen.dart # Favorite verses
    ├── progress_screen.dart  # Progress tracking
    └── settings_screen.dart  # App settings
```

## Getting Started

### Prerequisites

- Flutter SDK (version 3.0 or higher)
- Dart SDK
- Android Studio or Xcode (for building on mobile devices)

### Installation

1. **Clone or extract the project:**

   ```bash
   cd coolapp
   ```

2. **Get dependencies:**

   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

### Building for Release

**For Android:**

```bash
flutter build apk --release
```

**For iOS:**

```bash
flutter build ios --release
```

## Usage Guide

### 1. Home Screen

- View all available Surahs
- Use the search bar to find specific Surahs
- Tap on a Surah to view its verses
- Monitor statistics at the top

### 2. Surah Detail Screen

- View all verses of a selected Surah
- Read Quranic text in Arabic
- See transliteration and English translation
- Click the checkmark icon to mark verses as memorized
- Click the heart icon to mark verses as favorites

### 3. Flashcard Study

- Study using the interactive flashcard interface
- Tap the card to toggle between Arabic and translation
- Use Previous/Next buttons to navigate
- Mark verses as memorized in flashcard mode
- Track your progress percentage

### 4. Progress Tracking

- View overall memorization progress
- See individual Surah progress
- Monitor memorized verses count
- Track completion percentage by Surah

### 5. Favorites

- Access your collection of marked verses
- Quick review of important verses
- See which favorites are also memorized

### 6. Settings

- Adjust text size for comfortable reading
- Toggle translation and transliteration display
- Choose between light and dark themes
- Manage notification settings
- Reset progress if needed

## Data

The app includes sample Quranic data for demonstration:

- Surah Al-Fatiha (Chapter 1) - Complete
- Surah Al-Baqarah (Chapter 2) - Sample verses
- Surah Al-Imran (Chapter 3) - Sample verses
- Surah An-Nisa (Chapter 4) - Sample verses
- Surah Al-Maidah (Chapter 5) - Sample verses

**Note:** This is a demonstration app with limited data. For a production app, integrate with a complete Quran API or database.

## Features Roadmap

- [ ] Complete Quran database (all 114 Surahs with all verses)
- [ ] Local data persistence (SQLite/Hive)
- [ ] Audio recitation with Quranic reciters
- [ ] Daily reminder notifications
- [ ] Spaced repetition algorithm
- [ ] Social sharing features
- [ ] Multiple language translations
- [ ] Collaborative study groups
- [ ] Tajweed rules guide
- [ ] Quran search by meaning

## Technical Details

### Architecture

- **State Management:** StatefulWidget/SetState (can be upgraded to Provider, GetX, or Riverpod)
- **Navigation:** Named routes with Material navigation
- **Styling:** Material Design 3 with custom color schemes

### Color Scheme

- Primary: #1F3A5F (Deep Blue)
- Secondary: #2A5B8F
- Success: #4CAF50 (Green)
- Warning: #FF9800 (Orange)

### Dependencies

- flutter
- flutter_test
- cupertino_icons

## Customization

### Adding More Surahs

Edit `lib/services/quran_data_service.dart` and add entries to:

1. `getAllSurahs()` method
2. `_getSurahAyahs()` method for each Surah

### Changing Theme Colors

Modify the primary color in `lib/main.dart`:

```dart
seedColor: const Color(0xFF1F3A5F), // Change this value
```

### Updating Translations

Edit the `Ayah` objects in `quran_data_service.dart` to use different English translations.

## Performance Tips

- The app efficiently handles large lists using `ListView.builder()`
- Gestures and animations are optimized for smooth performance
- State management is kept simple for faster rebuilds

## Known Limitations

1. Limited Quranic data (5 Surahs with sample verses)
2. No persistent storage (data resets on app restart)
3. No audio recitation feature
4. No offline support beyond the app installation
5. No user authentication or cloud sync

## Future Enhancements

- Integrate with Quran API
- Add local database for persistence
- Implement spaced repetition algorithm
- Add audio recitations from famous Qaris
- Create user accounts for progress sync
- Add collaborative learning features
- Implement advanced search capabilities

## Contributing

To contribute improvements to this app:

1. Make your changes
2. Test thoroughly
3. Submit a pull request with a clear description

## License

This project is open source and available under the MIT License.

## Support

For issues, questions, or suggestions, please create an issue in the project repository.

## Acknowledgments

- Flutter community for excellent documentation
- Quranic science scholars for text accuracy
- UI/UX inspiration from modern Islamic apps

---

**Version:** 1.0.0  
**Last Updated:** January 2026  
**Flutter Version:** 3.0+
