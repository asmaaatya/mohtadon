import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PrayerAlertMode { fullAzan, preAlert, silent, off }

class PrayerSettingsState extends Equatable {
  const PrayerSettingsState({
    this.prayerModes = const {
      'fajr': PrayerAlertMode.fullAzan,
      'dhuhr': PrayerAlertMode.fullAzan,
      'asr': PrayerAlertMode.fullAzan,
      'maghrib': PrayerAlertMode.fullAzan,
      'isha': PrayerAlertMode.fullAzan,
    },
    this.travelAutoUpdate = true,
    this.travelNotice,
  });

  factory PrayerSettingsState.fromJson(Map<String, dynamic> json) {
    final rawModes = json['prayerModes'] as Map<String, dynamic>? ?? const {};
    final parsedModes = <String, PrayerAlertMode>{};
    for (final key in prayerKeys) {
      final rawIdx = (rawModes[key] as num?)?.toInt() ?? 0;
      parsedModes[key] = PrayerAlertMode
          .values[rawIdx.clamp(0, PrayerAlertMode.values.length - 1)];
    }
    return PrayerSettingsState(
      prayerModes: parsedModes,
      travelAutoUpdate: json['travelAutoUpdate'] != false,
    );
  }

  static const List<String> prayerKeys = [
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  ];

  final Map<String, PrayerAlertMode> prayerModes;
  final bool travelAutoUpdate;
  final String? travelNotice;

  PrayerAlertMode modeFor(String key) =>
      prayerModes[key] ?? PrayerAlertMode.fullAzan;

  bool get anyEnabled =>
      prayerModes.values.any((m) => m != PrayerAlertMode.off);

  Map<String, dynamic> toJson() => {
    'prayerModes': {
      for (final entry in prayerModes.entries) entry.key: entry.value.index,
    },
    'travelAutoUpdate': travelAutoUpdate,
  };

  PrayerSettingsState copyWith({
    Map<String, PrayerAlertMode>? prayerModes,
    bool? travelAutoUpdate,
    String? travelNotice,
    bool clearTravelNotice = false,
  }) {
    return PrayerSettingsState(
      prayerModes: prayerModes ?? this.prayerModes,
      travelAutoUpdate: travelAutoUpdate ?? this.travelAutoUpdate,
      travelNotice: clearTravelNotice
          ? null
          : (travelNotice ?? this.travelNotice),
    );
  }

  @override
  List<Object?> get props => [prayerModes, travelAutoUpdate, travelNotice];
}

class PrayerSettingsService {
  static const String _prefKey = 'prayer_settings_v1';

  final ValueNotifier<PrayerSettingsState> state = ValueNotifier(
    const PrayerSettingsState(),
  );

  bool _loaded = false;

  static String modeLabel(PrayerAlertMode mode) {
    return switch (mode) {
      PrayerAlertMode.fullAzan => 'أذان كامل',
      PrayerAlertMode.preAlert => 'أذان + قبل بـ 10 د',
      PrayerAlertMode.silent => 'تنبيه صامت',
      PrayerAlertMode.off => 'إيقاف',
    };
  }

  static String prayerArabicName(String key) {
    return switch (key) {
      'fajr' => 'الفجر',
      'dhuhr' => 'الظهر',
      'asr' => 'العصر',
      'maghrib' => 'المغرب',
      'isha' => 'العشاء',
      _ => key,
    };
  }

  Future<void> init() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        state.value = PrayerSettingsState.fromJson(decoded);
      } catch (_) {
        state.value = const PrayerSettingsState();
      }
    }
    _loaded = true;
  }

  Future<void> setPrayerMode(String prayerKey, PrayerAlertMode mode) async {
    final updated = Map<String, PrayerAlertMode>.from(state.value.prayerModes);
    updated[prayerKey] = mode;
    await _persist(state.value.copyWith(prayerModes: updated));
  }

  Future<void> cyclePrayerMode(String prayerKey) async {
    final current = state.value.modeFor(prayerKey);
    final modes = PrayerAlertMode.values;
    final next = modes[(current.index + 1) % modes.length];
    await setPrayerMode(prayerKey, next);
  }

  Future<void> applyPresetWorkMode() async {
    await _persist(
      state.value.copyWith(
        prayerModes: const {
          'fajr': PrayerAlertMode.preAlert,
          'dhuhr': PrayerAlertMode.silent,
          'asr': PrayerAlertMode.silent,
          'maghrib': PrayerAlertMode.fullAzan,
          'isha': PrayerAlertMode.fullAzan,
        },
      ),
    );
  }

  Future<void> applyPresetAll(PrayerAlertMode mode) async {
    await _persist(
      state.value.copyWith(
        prayerModes: {
          for (final key in PrayerSettingsState.prayerKeys) key: mode,
        },
      ),
    );
  }

  Future<void> setTravelAutoUpdate(bool enabled) async {
    await _persist(state.value.copyWith(travelAutoUpdate: enabled));
  }

  void setTravelNotice(String message) {
    state.value = state.value.copyWith(travelNotice: message);
  }

  void clearTravelNotice() {
    state.value = state.value.copyWith(clearTravelNotice: true);
  }

  Future<void> _persist(PrayerSettingsState next) async {
    state.value = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, jsonEncode(next.toJson()));
  }
}
