# Mohtadon (مهتدون) — Flutter Developer Documentation

Welcome to the **Mohtadon** Flutter project. This document serves as a comprehensive onboarding guide for developers to understand the project architecture, Android-to-Flutter migration scope, theming system, API integrations, local databases/assets, navigation flow, key features, build environment, and development standards.

> **Migration Source:** Migrated from the native Android (Kotlin) repository [mohtadon-team/mohtadon](https://github.com/mohtadon-team/mohtadon) (`store_branch`). Detailed feature specifications from the original Android project are preserved in [`Mohtdon_Docs/`](Mohtdon_Docs/project_summary.md).

---

## 📖 Project Overview

**Mohtadon (مهتدون)** is a comprehensive Arabic-first (RTL) Islamic lifestyle application built with Flutter for Android and iOS. It combines offline-first Quran reading, Tafseer, Azkar, Duaa, Names of Allah, Qibla compass, Sebha, Shehada, and Hijri calendar tools with live-API prayer times, prayer tracking, local Azan alerts, Quran reciters audio streaming, Islamic radio, Hadith collections, and native Home Screen widgets.

---

## 🎨 Theme, Typography & Color System

Theme configuration is initialized centrally in `lib/main.dart` via `EssamConfig` and `AppTheme` (from `essam_shared`) with persistent Light / Dark mode toggling managed by `AppThemeCubit` (`CacheHelper.get(key: 'isDark')`):

- **Primary Brand Color**: `#178A9F` (Islamic Teal — used for headers, primary cards, progress bars, active icons, and audio controls)
- **Semantic Status Colors**:
  - `successColor`: `#00A124` (completed prayers, completed Azkar, Qibla alignment)
  - `errorColor`: `#FD5A5A` (network/API failure states)
- **Surfaces & Reading Canvas**:
  - Light scaffold background: `#FBFBFB`
  - Mushaf Light parchment canvas: `#FDF8EE` with ink `#1F1B16`
  - Mushaf Dark canvas: `#14181A` with ink `#ECE7DC`
- **Typography (`google_fonts`)**:
  - **UI & Navigation**: `GoogleFonts.cairo` (applied globally via `ThemeData.textTheme`)
  - **Quranic, Hadith, Azkar & Duaa Text**: `GoogleFonts.amiri` (high-legibility Arabic Naskh typography)
- **Responsive Scaling (`flutter_screenutil`)**:
  - Base `designSize`: `Size(375, 812)` using `.w`, `.h`, `.r`, and `.sp` tokens across screens.

---

## 🔌 API Integration & Local Data Guide

Mohtadon uses a hybrid **API + Offline Asset/SQLite** data strategy so core Islamic content works instantaneously without internet connectivity.

### 1. External REST APIs

| Feature Area | Base URL & Endpoint | Method | Key Parameters / Notes |
| :--- | :--- | :--- | :--- |
| **Daily Prayer Times** | `https://api.aladhan.com/v1/timings/{DD-MM-YYYY}` | `GET` | `latitude`, `longitude`, `method=4` (Umm Al-Qura). Timezone suffixes like `"04:23 (EET)"` are normalized via `AppConstants.cleanPrayerTime`. |
| **Quran Reciters** | `https://www.mp3quran.net/api/v3/reciters` | `GET` | `language=ar`. Returns reciters, Moshaf types, base `server` URL, and comma-separated `surah_list`. |
| **Surah Audio URL** | `{moshaf.server}/{paddedSurahId}.mp3` | Stream | Built via `MoshafModel.buildSurahAudioUrl` (e.g., `001.mp3`–`114.mp3`) using `AppConstants.surahMetaMap`. |
| **Islamic Radio** | `https://mp3quran.net/api/v3/radios?language=ar` | `GET` | Automatic fallback to `https://www.mp3quran.net/api/radio-v2/radio_ar.json`. Streams live URLs via `AudioPlayerService`. |
| **Hadith Book Chapters** | `https://www.hadithapi.com/api/{bookSlug}/chapters` | `GET` | `apiKey` (from `AppConstants.hadithApiKey`). Supports all 9 books defined in `AppConstants.hadithBooks`. |
| **Chapter Hadiths** | `https://www.hadithapi.com/api/hadiths` | `GET` | `apiKey`, `book={bookSlug}`, `chapter={chapterNumber}`, `paginate=100`. |

### 2. Local Offline Assets & SQLite Database

| Asset Path | Format / Size | Usage |
| :--- | :--- | :--- |
| `assets/quran/databases/quran.db` | SQLite (~2.6 MB) | Table `quran` (`id`, `jozz`, `sora`, `sora_name_ar`, `page`, `aya_no`, `aya_text`, `aya_text_emlaey`). Powers all 604 Mushaf pages and instant Arabic search via `QuranDatabaseService`. |
| `assets/quran/quranDetails.json` | JSON (~46 KB) | Metadata for all 114 Surahs (Arabic/English names, revelation place, verse counts, start/end page numbers). |
| `assets/quran/Quran.json` | JSON (~6.0 MB) | Full Arabic verses grouped by Surah (parsed on a background isolate via `compute` for Tafseer). |
| `assets/quran/ayat.json` | JSON (~12 KB) | Random daily Ayah displayed on the Home screen. |
| `assets/tafseer/ar_muyassar.json` | JSON (~3.0 MB) | Complete Tafseer Al-Muyassar indexed by `(sura, aya)` in memory for O(1) lookup. |
| `assets/azkar/azkar.json` | JSON (~149 KB) | 132 categorized Azkar chapters with repetition counts. |
| `assets/duaa/duaa2.json` | JSON (~123 KB) | 132 categorized Duaa entries. |
| `assets/duaa/duaa.json` | JSON (~25 KB) | Random daily Duaa displayed on the Home screen. |
| `assets/name_of_allah/names.json` | JSON (~25 KB) | 100 entries for the Names of Allah with detailed meanings. |
| `assets/png/` | PNG images | App logo, splash artwork, light/dark Islamic backgrounds, and card pattern overlay. |

### 3. Local Persistence (`SharedPreferences`)
Keys are centralized in `lib/core/constants/app_constants.dart`:
- **Location Cache**: `latitude`, `longitude` (defaults to Mecca `21.4225, 39.8262` when GPS permission is denied).
- **Prayer Tracker**: `prayer_{yyyy-MM-dd}_{fajr|dhuhr|asr|maghrib|isha}` (per-day historical persistence).
- **Quran Bookmarks & Reader State**: `saved_quran_pages_v2`, `last_quran_page`, `quran_font_size`.
- **Sebha Counter**: `sebha_count`, `sebha_total_count`.
- **Azan Notifications**: `azan_notifications_enabled`.
- **Theme Mode**: `isDark` (stored via `CacheHelper`).

---

## 🚦 Navigation Architecture

The app opens with `SplashScreen` (3-second animated splash) and routes into `MainShellScreen`, which hosts a 5-tab RTL `IndexedStack` + `NavigationBar` with a persistent `MiniAudioPlayer` docked above the bottom bar whenever a recitation or radio stream is active.

### Bottom Navigation Tabs (`MainShellScreen`)

| Tab Index | Arabic Label | Screen | Default |
| :---: | :--- | :--- | :---: |
| `0` | **الصلوات** (Track) | `PrayerTrackerScreen` | |
| `1` | **القرآن** (Quran) | `QuranOptionsScreen` | |
| `2` | **الرئيسية** (Home) | `HomeScreen` | **Default** |
| `3` | **الراديو** (Radio) | `RadioScreen` | |
| `4` | **المزيد** (More) | `MoreScreen` | |

```mermaid
flowchart TD
    AppLaunch([App Launch]) --> Splash[SplashScreen]
    Splash --> Shell[MainShellScreen - 5-Tab RTL Shell]

    Shell --> Tab0[Tab 0: PrayerTrackerScreen]
    Shell --> Tab1[Tab 1: QuranOptionsScreen]
    Shell --> Tab2[Tab 2: HomeScreen - Default]
    Shell --> Tab3[Tab 3: RadioScreen]
    Shell --> Tab4[Tab 4: MoreScreen]

    Tab1 --> QuranTabs[QuranTabsScreen: Surahs & Saved Pages]
    QuranTabs --> Mushaf[QuranMushafScreen: 604 Pages]
    Mushaf --> QSearch[QuranSearchScreen]
    Tab1 --> Reciters[RecitersScreen]
    Reciters --> RSurahs[ReciterSurahsScreen]
    RSurahs --> Player[AudioPlayerScreen]
    Tab1 --> Tafseer[TafseerSurahListScreen]

    Tab2 --> Azkar[AzkarListScreen -> AzkarDetailsScreen]
    Tab2 --> Duaa[DuaaListScreen -> DuaaDetailsScreen]
    Tab2 --> Hadith[HadithBooksScreen -> Chapters -> Hadiths]
    Tab2 --> Tafseer
    Tab2 --> Qibla[QiblaScreen]
    Tab2 -. Switch Tab .-> Tab0
    Tab2 -. Switch Tab .-> Tab4

    Tab4 --> Qibla
    Tab4 --> Names[NamesOfAllahScreen -> NameMeaningScreen]
    Tab4 --> Sebha[SebhaScreen]
    Tab4 --> Shehada[ShehadaScreen]
    Tab4 --> Hijri[HijriCalendarScreen]
    Tab4 --> External[Share App / Makkah Live / Madinah Live]

    Shell --- MiniPlayer[MiniAudioPlayer -> AudioPlayerScreen]
```

---

## 🚀 Key Features

### 1. Home Dashboard & Native Home Widgets (`lib/features/home`, `lib/core/services/home_widget_service.dart`)
- **Live Next Prayer Card**: Real-time 1-second countdown timer, next prayer time, elapsed progress bar, and `"هل صليت [الصلاة السابقة]؟"` reminder.
- **Native Widgets**: Syncs next-prayer data to Android (`NextPrayerWidgetProvider.kt`) and iOS WidgetKit (`PrayerWidget` via App Group `group.com.example.mohtadon`) using `home_widget`.
- **Today's Highlights**: Displays a random daily Duaa (`duaa.json`) and random daily Ayah (`ayat.json`).
- **Quick Services Strip**: Direct shortcuts to Azkar, Duaa, Hadith, Tafseer, Qibla, More, and Prayer Tracker.

### 2. 604-Page Quran Reader & Search (`lib/features/quran`)
- **Text-Based Mushaf**: Renders all 604 pages directly from `quran.db` with Surah title banners, Bismillah handling (excluding Al-Fatihah/At-Tawbah), Arabic-Indic verse markers `﴿١﴾`, dark mode support, persisted font size slider (`18–36`), and jump-to-page dialog.
- **Surahs & Bookmarks**: 114-Surah index with search, revelation type, verse count, start page badge, and saved page bookmarks.
- **Instant Search**: Debounced full-text Arabic search against `aya_text_emlaey` that jumps directly to the matching Mushaf page.

### 3. Reciters, Shared Audio Player & Islamic Radio (`lib/features/reciters`, `lib/features/radio`)
- **Reciters Explorer**: Expandable cards for reciters and their available Moshafs with instant search.
- **Full Audio Player**: Powered by singleton `AudioPlayerService` (`just_audio`) supporting playlists, play/pause, buffering state, next/previous surah, ±10s seek, interactive scrub bar, shuffle, repeat-one, and a persistent `MiniAudioPlayer`.
- **Islamic Radio**: Live-stream directory with active station indicator and one-tap play/pause.

### 4. Prayer Tracker & Azan Notifications (`lib/features/prayer_tracker`, `lib/core/services/azan_notification_service.dart`)
- **Weekly Calendar Strip**: Browse past/future weeks and fetch Aladhan timings for any selected day.
- **Per-Day Tracking**: Toggle completion for Fajr, Dhuhr, Asr, Maghrib, and Isha with a daily `0/5` progress bar persisted per date.
- **Local Azan Alerts**: Schedules daily local notifications for all 5 prayers via `flutter_local_notifications` + `timezone` with an in-screen toggle.

### 5. Offline Islamic Library (`azkar`, `duaa`, `tafseer`, `names_of_allah`)
- **Azkar**: 132 chapters with search, tap-to-decrement repetition counters, haptic feedback, progress bar, reset, copy, and share.
- **Duaa**: 132 searchable duaas with Amiri reading view, copy, and share.
- **Tafseer Al-Muyassar**: 114 Surahs with side-by-side Ayah + Tafseer cards parsed off the main thread.
- **Names of Allah**: 3-column Arabic grid with swipeable `PageView` meaning cards.

### 6. Hadith, Qibla Compass, Sebha, Shehada, Hijri Calendar & More
- **Hadith**: 9 canonical books → searchable chapters → Arabic hadith cards with copy/share.
- **Qibla Compass**: Spherical-trigonometry Kaaba bearing + Haversine distance calculation paired with low-pass-filtered accelerometer + magnetometer sensor fusion (`sensors_plus`) and custom-painted compass dial (`±5°` alignment haptic indicator).
- **Sebha**: Selectable dhikr phrases, configurable targets (33 / 99 / 100), circular progress ring, haptic feedback, and persisted session/lifetime counts.
- **Shehada**: Arabic and English Shahada cards with copy and share.
- **Hijri Calendar**: Interactive monthly Hijri calendar grid (`hijri` package) with month navigation and Gregorian date conversion.
- **More Hub**: Quick grid to Qibla, Names of Allah, Sebha, Shehada, Hijri Calendar, Share App, Makkah Live & Madinah Live streams (`url_launcher`), and Dark/Light theme toggle.

---

## 🏗 Architecture & Design Patterns

The project follows **Feature-First Clean Architecture** with BLoC/Cubit state management and `get_it` dependency injection:

- **Feature Modules (`lib/features/<feature>/`)**: Each feature is self-contained with a barrel export (`<feature>.dart`) and layered folders (`data/`, `domain/` where applicable, `presentation/controllers/`, `presentation/screens/`).
- **State Management**:
  - `flutter_bloc` (`Cubit` / `BaseCubit` & `BaseView` from `essam_shared`) for feature state.
  - `ValueNotifier<AppAudioState>` inside `AudioPlayerService` for cross-tab reactive audio synchronization.
- **Dependency Injection (`lib/core/services/services_locator.dart`)**:
  - Registers core singletons (`AudioPlayerService`, `QuranDatabaseService`) and feature DI modules (`SplashDI`, `HomeDI`) via `GetIt`.
- **Error Handling**:
  - `Home` & `Splash` use `essam_shared`'s `Result<T>` (`Either`-style `fold`) via `DioHelper`.
  - Feature cubits (`RecitersCubit`, `RadioCubit`, `HadithCubit`, `PrayerTrackerCubit`) catch network/parsing errors gracefully and surface Arabic retry states in the UI.

---

## 📊 Android (`store_branch`) Parity Notes

| Area | Status | Notes |
| :--- | :---: | :--- |
| All 15 Active User Features & 5-Tab Nav | ✅ Aligned | Includes working Hijri Calendar (was incomplete in Android) & per-day Prayer Tracker history. |
| 604-Page Mushaf | ℹ️ Text-based | Uses `quran.db` (~2.6 MB) instead of Android's 604 PNGs (~162 MB) for dark mode, font scaling & small APK size. |
| Azan Notification Audio | ⚠️ Partial | Currently uses default OS notification sound for daily timings (Android bundles `res/raw/azan2` + monthly WorkManager). |
| Lockscreen Media Controls | ⚠️ Partial | Playback uses `just_audio` + in-app `MiniAudioPlayer`; adding `just_audio_background` will enable lockscreen controls. |
| Android `applicationId` | ⚠️ Template | Currently `com.example.mohtadon` in `android/app/build.gradle.kts` (update to `com.mohtdon.mohtdon` before Play Store release). |

---

## 🛠 Tech Stack

- **Framework**: Flutter (`sdk: ^3.9.2`, verified on Flutter `3.41.6` / Dart `3.11.4`)
- **State & DI**: `flutter_bloc`, `equatable`, `get_it`, `essam_shared`
- **Networking**: `dio`
- **Audio**: `just_audio`
- **Local Storage & DB**: `sqflite`, `path`, `shared_preferences`
- **Location, Sensors & Calendar**: `geolocator`, `sensors_plus`, `hijri`, `intl`
- **Notifications & Widgets**: `flutter_local_notifications`, `timezone`, `home_widget`
- **UI & Sharing**: `flutter_screenutil`, `google_fonts`, `animate_do`, `share_plus`, `url_launcher`

---

## ⚙️ Build Environment & Setup

### Required Software
- **Flutter SDK**: `3.38+` (Dart `^3.9.2`)
- **JDK**: `17` (Android build targets Java 11 bytecode with core library desugaring `desugar_jdk_libs:2.1.4`)
- **Gradle**: `8.12` (configured in `android/gradle/wrapper/gradle-wrapper.properties`)

### Pinned Native Build Versions (`android/settings.gradle.kts`)
- **Android Gradle Plugin (AGP)**: `8.9.1`
- **Kotlin Gradle Plugin**: `2.1.0`
- **iOS Swift Package Manager**: Explicitly disabled in `pubspec.yaml` (`enable-swift-package-manager: false`) for CocoaPods & `PrayerWidget` extension compatibility.

### Installation & Verification
```bash
# 1. Install dependencies
flutter pub get

# 2. Format code
dart format lib test

# 3. Run static analysis
dart analyze

# 4. Run unit tests
flutter test

# 5. Launch on connected device / emulator
flutter run
```

---

## 📁 Project Structure

```text
lib/
├── main.dart                     # App bootstrap (DateFormatting, DI, HomeWidget, Azan, EssamConfig, Theme)
├── res/
│   └── assets.dart               # Static PNG asset constants
├── core/
│   ├── core.dart                 # Core barrel export
│   ├── constants/
│   │   └── app_constants.dart    # 114 Surah map, 9 Hadith books, Kaaba coords, Pref keys, time parsers
│   ├── services/
│   │   ├── audio_player_service.dart
│   │   ├── azan_notification_service.dart
│   │   ├── home_widget_service.dart
│   │   ├── location_service.dart
│   │   ├── quran_database_service.dart
│   │   └── services_locator.dart
│   └── widgets/
│       ├── mini_audio_player.dart
│       └── next_prayer_card.dart
└── features/
    ├── splash/                   # Animated splash screen -> MainShellScreen
    ├── main_shell/               # 5-tab RTL Bottom Navigation + MiniAudioPlayer
    ├── home/                     # Dashboard, NextPrayerCard, Today's Ayah & Duaa, Quick Grid
    ├── quran/                    # Options, Surahs & Saved Pages tabs, 604-page Mushaf, Search
    ├── reciters/                 # Reciters API list, Moshaf Surahs, Full AudioPlayerScreen
    ├── radio/                    # Live Islamic Radio stations
    ├── prayer_tracker/           # Weekly calendar, Aladhan timings, 5-prayer tracker, Azan toggle
    ├── azkar/                    # 132 Azkar categories + interactive repeat counter details
    ├── duaa/                     # 132 Duaa categories + reading view
    ├── hadith/                   # 9 Hadith books -> chapters -> hadiths (HadithAPI)
    ├── tafseer/                  # 114 Surahs + offline Tafseer Al-Muyassar
    ├── qibla/                    # Live sensor compass + Kaaba bearing & distance
    ├── names_of_allah/           # 100 Names grid + swipeable meanings
    ├── sebha/                    # Electronic rosary with targets & persisted counts
    ├── shehada/                  # Arabic & English Shahada
    ├── hijri_calendar/           # Interactive monthly Hijri/Gregorian calendar
    └── more/                     # Utility hub, Theme toggle, Share, Makkah/Madinah Live
```

---

## ❓ Troubleshooting & FAQs

### 1. Pre-Commit Hook Rejects Commit
This repo enforces strict naming and linting via `.githooks/pre-commit`:
- Every folder and file under `lib/` **must** be lowercase `snake_case` (zero uppercase letters).
- Run `dart format .`, `dart analyze`, and `flutter test` before committing.

### 2. Aladhan Prayer Times Failing on Android / Emulator
- Verify `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` permissions are granted (if unavailable, `LocationService` automatically falls back to cached coordinates or Mecca).
- Ensure device date/time and internet access are active (`https://api.aladhan.com`).

### 3. `quran.db` Not Found or Empty Pages
- Confirm `assets/quran/databases/` is declared under `flutter.assets` in `pubspec.yaml` and run `flutter clean && flutter pub get`.
- On first launch, `QuranDatabaseService` copies `assets/quran/databases/quran.db` into the device SQLite directory automatically.

### 4. Qibla Compass Not Rotating on Emulator
- Desktop/AVD emulators often lack magnetometer readings; the screen still displays the exact calculated Qibla angle in degrees and distance to Makkah. Test live rotation on a physical device.

---

## 📝 Development Guidelines

### Commit Messages
Follow Conventional Commits:
- `feat`: New feature (e.g., `feat: add 604-page quran mushaf reader`)
- `fix`: Bug fix (e.g., `fix: strip timezone suffix from aladhan prayer times`)
- `refactor`: Code restructuring without behavior change
- `docs`: Documentation updates

### Naming & Linting (`analysis_options.yaml`)
- **Files & Folders**: Strict `snake_case` (`lib/` checked automatically by `.githooks/pre-commit`).
- **Lints Enforced**: `prefer_single_quotes`, `always_declare_return_types`, `directives_ordering`, `sort_constructors_first`, `avoid_print`, `prefer_const_constructors`, `unawaited_futures`, `cancel_subscriptions`, `close_sinks`.
- **RTL Support**: Wrap new screens in `Directionality(textDirection: TextDirection.rtl, ...)` and use directional alignment (`AlignmentDirectional`, `EdgeInsetsDirectional`) where appropriate.

### Adding a New Feature
1. Create a lowercase folder under `lib/features/<feature_name>/` with `data/`, `presentation/controllers/`, `presentation/screens/`, and a `<feature_name>.dart` barrel file.
2. Register any shared singletons or DI modules inside `lib/core/services/services_locator.dart`.
3. Add unit/widget tests in `test/` and verify `dart analyze` & `flutter test` pass with zero issues.

---

Maintained by the **Mohtadon Mobile Team**.
