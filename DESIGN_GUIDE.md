# 🎨 Quran Memorization App - Visual Design Guide

## 📱 Screen Preview Guide

### App Color Palette

```
┌─────────────────────────────────────────┐
│ Primary Blue      #1F3A5F (Deep Blue)   │
│ Secondary Blue    #2A5B8F (Light Blue)  │
│ Success Green     #4CAF50                │
│ Warning Orange    #FF9800                │
│ Text Dark         #333333                │
│ Light Background  #F5F5F5                │
└─────────────────────────────────────────┘
```

---

## 🏠 Home Screen Layout

```
┌─────────────────────────────────────┐
│  ← Quran Memorization        ⋮      │  ← AppBar (Dark Blue)
├─────────────────────────────────────┤
│  🔍 Search Surah...                 │  ← Search Bar
├─────────────────────────────────────┤
│  114        0         0              │  ← Statistics Cards
│ Surahs   Memorized  Progress        │
├─────────────────────────────────────┤
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ 1                               │ │  ← Surah Card
│ │ الفاتحة                          │ │
│ │ Al-Fatiha                      →│ │
│ │ 7 verses • Meccan              │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ 2                               │ │
│ │ البقرة                           │ │
│ │ Al-Baqarah                     →│ │
│ │ 286 verses • Medinan           │ │
│ └─────────────────────────────────┘ │
│                                     │
│ [More Surahs...]                    │
│                                     │
├─────────────────────────────────────┤
│ 📖 Surahs  🎴 Flashcards ⚙️ Settings │  ← Bottom Navigation
└─────────────────────────────────────┘
```

---

## 📖 Surah Detail Screen

```
┌─────────────────────────────────────┐
│  ← Al-Fatiha                    ⋮    │
├─────────────────────────────────────┤
│          الفاتحة                     │
│     7 verses • Meccan              │
│  ███████████░░░░ 85% Progress      │
│  6/7 verses memorized              │
├─────────────────────────────────────┤
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Verse 1        ❤ ✓              │ │  ← Verse Card
│ │                                 │ │
│ │ بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ  │ │
│ │                                 │ │
│ │ Transliteration:                │ │
│ │ Bismillahi ar-Rahman ar-Rahim   │ │
│ │                                 │ │
│ │ Translation:                    │ │
│ │ In the name of Allah, the Most  │ │
│ │ Gracious, the Most Merciful.    │ │
│ │                                 │ │
│ │ ✓ Memorized ✓                  │ │
│ └─────────────────────────────────┘ │
│                                     │
│ [More verses...]                    │
│                                     │
└─────────────────────────────────────┘
```

---

## 🎴 Flashcard Study Screen

```
┌─────────────────────────────────────┐
│  ← Flashcards                   ⋮    │
├─────────────────────────────────────┤
│ Card 15/452          100/452 = 22%   │
│ ████░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░ │
├─────────────────────────────────────┤
│                                     │
│       ┌─────────────────────────┐   │
│       │  Surah 1:5              │   │
│       │                         │   │
│       │  إِيَّاكَ نَعْبُدُ       │   │  ← Beautiful
│       │  وَإِيَّاكَ نَسْتَعِينُ  │   │    Gradient Card
│       │                         │   │
│       │  Tap to reveal text     │   │
│       └─────────────────────────┘   │
│                                     │
├─────────────────────────────────────┤
│  ◀ Previous  ✓ Memorize  Next ▶     │  ← Controls
│                                     │
└─────────────────────────────────────┘
```

### When Flipped:

```
┌─────────────────────────────────────┐
│                                     │
│       ┌─────────────────────────┐   │
│       │  Translation:           │   │
│       │                         │   │
│       │  You alone we worship,  │   │
│       │  and You alone we ask   │   │
│       │  for help.              │   │
│       │                         │   │
│       │  Transliteration:       │   │
│       │  Iyyaka naebudu wa-     │   │
│       │  iyyaka nasta'in        │   │
│       │                         │   │
│       │  Tap to see Arabic      │   │
│       └─────────────────────────┘   │
│                                     │
└─────────────────────────────────────┘
```

---

## 📊 Progress Screen

```
┌─────────────────────────────────────┐
│  ← Progress Tracking            ⋮    │
├─────────────────────────────────────┤
│ ┌──────────────────────────────────┐ │
│ │  Overall Progress                │ │
│ │  22.5%                           │ │  ← Progress Card
│ │ ████░░░░░░░░░░░░░░░░░░░░░░░░░░ │ │
│ │ 451 out of 1856 verses memorized │ │
│ └──────────────────────────────────┘ │
│                                      │
│ ┌──────────────────────────────────┐ │
│ │ Total Surahs:        114         │ │
│ └──────────────────────────────────┘ │
│ ┌──────────────────────────────────┐ │
│ │ Completed Surahs:    0           │ │
│ └──────────────────────────────────┘ │
│ ┌──────────────────────────────────┐ │
│ │ In Progress:         15          │ │
│ └──────────────────────────────────┘ │
│                                      │
│ Surah Progress                       │
│                                      │
│ الفاتحة                   6/7  86%    │
│ ███████░░░░░░░░░░░░░░░░░░░░░░░░│     │
│                                      │
│ البقرة                    15/286 5%   │
│ █░░░░░░░░░░░░░░░░░░░░░░░░░░░░░│     │
│                                      │
│ [More Surahs...]                     │
│                                      │
└─────────────────────────────────────┘
```

---

## ⭐ Favorites Screen

```
┌─────────────────────────────────────┐
│  ← Favorites                    ⋮    │
├─────────────────────────────────────┤
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Surah 1:5          ❤ (Active)  │ │
│ │                                 │ │
│ │ إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ │ │
│ │                                 │ │
│ │ You alone we worship, and You   │ │
│ │ alone we ask for help.          │ │
│ │                                 │ │
│ │ ✓ Memorized                     │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Surah 2:255        ❤ (Active)  │ │
│ │                                 │ │
│ │ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ       │ │
│ │                                 │ │
│ │ Allah - there is no deity       │ │
│ │ except Him...                   │ │
│ └─────────────────────────────────┘ │
│                                     │
│ [More Favorites...]                 │
│                                     │
└─────────────────────────────────────┘
```

---

## ⚙️ Settings Screen

```
┌─────────────────────────────────────┐
│  ← Settings                     ⋮    │
├─────────────────────────────────────┤
│ Display Settings                    │
│                                     │
│ Text Size                           │
│ ░░░░░●░░░░ 1.1                     │  ← Slider
│                                     │
│ ☑ Show Translation                  │  ← Toggle
│ ☐ Show Transliteration              │
│ ___________________________________  │
│ Theme                               │
│ ◉ Light Theme                       │  ← Radio
│ ○ Dark Theme                        │
│ ___________________________________  │
│ Notifications                       │
│ ☑ Daily Reminders                   │
│ ___________________________________  │
│ About                               │
│ App Version: 1.0.0                  │
│ Build Number: 1                     │
│ ___________________________________  │
│                                     │
│ [Reset Progress Button - RED]       │
│                                     │
└─────────────────────────────────────┘
```

---

## 🎯 Navigation Structure

```
                 ┌──────────────┐
                 │   MyApp      │
                 └──────┬───────┘
                        │
                 ┌──────▼───────┐
                 │ MainNavigation│
                 │ (StatefulW)   │
                 └──────┬───────┘
         ┌───────────────┼───────────────┐
         │               │               │
    ┌────▼────┐    ┌────▼────┐    ┌────▼─────┐
    │ HomeTab  │    │Flashcard│    │ Settings │
    │          │    │   Tab   │    │   Tab    │
    └────┬─────┘    └────┬────┘    └──────────┘
         │                │
    ┌────▼──────────┐     │
    │ HomeScreen    │     │
    │ - Surah List  │     │
    │ - Search      │     │
    └────┬──────────┘     │
         │                │
    ┌────▼──────────────┐ │
    │ SurahDetailScreen │ │
    │ - Verses         │ │
    │ - Memorize       │ │
    │ - Favorite       │ │
    └──────────────────┘ │
                         │
              ┌──────────▼──────────┐
              │ FlashcardScreen     │
              │ - Study Mode        │
              │ - Flip Card         │
              │ - Progress          │
              └─────────────────────┘

Plus: ProgressScreen, FavoritesScreen, SettingsScreen
```

---

## 🎨 Component Design

### Surah Card Component

```
┌────────────────────────────────┐
│ 1          الفاتحة      ▶      │
│ Al-Fatiha                      │
│ 7 verses • Meccan              │
└────────────────────────────────┘

Elements:
- Circle badge with number
- Arabic name (large, bold)
- English name
- Verse count + revelation type
- Arrow indicator
```

### Verse Card Component

```
┌──────────────────────────────────┐
│ Verse 1    ❤  ✓                 │
│                                  │
│ [Arabic Text - Right Aligned]    │
│                                  │
│ Transliteration:                 │
│ [Phonetic Text]                  │
│                                  │
│ Translation:                     │
│ [English Text]                   │
│                                  │
│ ✓ Memorized (if marked)         │
└──────────────────────────────────┘
```

### Progress Bar Component

```
Elements:
- Background: Light gray
- Foreground: Color-coded
  • Red: 0%
  • Orange: <50%
  • Yellow: <100%
  • Green: 100%
- Border radius: 8px
- Height: 8px

Example: ████░░░ 75%
```

---

## 📐 Typography System

```
Display:     32px, Bold, #1F3A5F (Surah names)
Headline:    24px, Bold, #1F3A5F (Screen titles)
Title:       18px, Bold, #333333 (Verse numbers)
Body Large:  16px, Regular, #333333 (Main content)
Body Small:  14px, Regular, #666666 (Secondary)
Caption:     12px, Regular, #999999 (Hints/Labels)
```

---

## 🎭 Icon Usage

```
Home Tab:          📖 (menu_book)
Flashcard Tab:     🎴 (layers)
Settings Tab:      ⚙️ (settings)
Favorite:          ❤️ (favorite)
Memorized:         ✓ (check_circle)
Not Memorized:     ◯ (check_circle_outline)
Search:            🔍 (search)
Navigation Back:   ◀ (arrow_back_ios)
Menu:              ⋮ (more_vert)
```

---

## 🎬 Animation Details

### Card Tap

- Ripple effect
- Slight scale-down
- Navigation slide transition

### Flashcard Flip

- Smooth rotation (200ms)
- Card elevation increase
- Content fade

### Progress Bar Fill

- Linear animation (500ms)
- Easing: ease-out
- Color gradient

### Navigation Tab Switch

- Fade transition
- Icon color change
- Bottom bar animation

---

## 📱 Responsive Design

### Screen Sizes Supported

- **Small Phone:** 4.5" (320x480)
- **Medium Phone:** 5.5" (410x820)
- **Large Phone:** 6.5" (412x915)
- **Tablet:** 7"+ (600x800+)
- **Landscape:** Any width

### Adaptive Elements

- Padding scales with screen width
- Font sizes adjust for readability
- Card layouts stack properly
- Navigation adapts to orientation

---

## ♿ Accessibility Features

```
✓ Sufficient color contrast
✓ Text scaling support
✓ Large touch targets (48x48dp minimum)
✓ Icon labels/tooltips
✓ Semantic widget structure
✓ Screen reader support (platform default)
✓ Gesture alternatives
```

---

## 🌟 Polish Details

### Shadows & Elevation

- Cards: 2dp elevation
- FAB: 6dp elevation
- AppBar: 0dp (flat)
- Modals: 8dp elevation

### Border Radius

- Cards: 12px
- Buttons: 8px
- Chips: 20px
- Dialogs: 16px

### Spacing Standards

- Padding: 16px (default)
- Margin: 12px (items)
- Gap: 8px (inline)
- Divider: 1px height

---

## 🎨 Theme Consistency

All screens follow:

- ✓ Consistent color palette
- ✓ Standard typography
- ✓ Unified spacing
- ✓ Common icons
- ✓ Matching animations
- ✓ Cohesive brand identity

---

**Design System Complete! 🎨✨**

For implementation details, see IMPLEMENTATION_GUIDE.md
