# 🕌 Mohtdon App

Mohtdon is in Islamic app is a multifunctional application designed to provide comprehensive and reliable resources for Muslim users, aiding them in improving their religious practices and deepening their understanding of Islam.

## 🚀 Features

- **Quran**: 604-page text Mushaf (`quran.db`), 114-Surah index, bookmarks, light/dark canvas, font scaling (`18–36`), and instant search.
- **Recitations & Audio**: Reciters/Moshaf browser with `just_audio` playback, seek/repeat/shuffle controls, and a docked `MiniAudioPlayer`.
- **Prayer Times & Tracker**: Weekly calendar, Aladhan timings, per-day `0/5` tracking, and local Azan notifications.
- **Qibla**: Sensor-fusion compass with Kaaba bearing, distance, and `±5°` haptic alignment.
- **Sebha**: Digital dhikr counter with `33 / 99 / 100` targets and persisted session/lifetime counts.
- **Azkar & Duaa**: 132 Azkar chapters (tap-to-decrement counters + haptics) and 132 searchable Duaas.
- **Tafseer**: Offline Tafseer Al-Muyassar across all 114 Surahs (isolate-parsed for smooth UI).
- **Hadith**: 9 canonical books with searchable chapters and Arabic cards.
- **Radio & Live TV**: Islamic Radio streams with fallback plus Makkah & Madinah Live links.
- **More & Widgets**: Names of Allah, Shehada, interactive Hijri calendar, theme toggle, and Android/iOS Home Screen widgets.

## 🏗 Architecture & Stack

- **Architecture**: Feature-First Clean Architecture using `flutter_bloc` (`BaseCubit` / `BaseView` from `essam_shared`), `get_it` DI, and `ValueNotifier<AppAudioState>` for cross-tab audio sync.
- **Data & Audio**: Hybrid API + offline assets (`dio`, `just_audio`, `sqflite`, `shared_preferences`).
- **Sensors & Alerts**: `geolocator`, `sensors_plus`, `hijri`, `flutter_local_notifications`, `timezone`, `home_widget`.
- **UI**: `flutter_screenutil`, `google_fonts` (`Cairo` & `Amiri`), `share_plus`, `url_launcher`.

## 🧭 Navigation

`SplashScreen` → `MainShellScreen` (5-tab RTL shell: **Prayer Tracker**, **Quran**, **Home** default, **Radio**, **More**) with a persistent `MiniAudioPlayer` during active playback.

## ⚙️ Setup & Verification

```bash
flutter pub get
dart format lib test
dart analyze
flutter test
flutter run
