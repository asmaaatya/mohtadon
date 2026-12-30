import 'package:equatable/equatable.dart';
import 'package:essam_shared/essam_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => [];
}

final class ThemeToggled extends ThemeEvent {
  const ThemeToggled();
}

final class ThemeModeSet extends ThemeEvent {
  const ThemeModeSet({required this.isDark});

  final bool isDark;

  @override
  List<Object?> get props => [isDark];
}

class ThemeState extends Equatable {
  const ThemeState({required this.isDark});

  final bool isDark;

  ThemeState copyWith({bool? isDark}) {
    return ThemeState(isDark: isDark ?? this.isDark);
  }

  @override
  List<Object?> get props => [isDark];
}

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc({required bool initialIsDark})
    : super(ThemeState(isDark: initialIsDark)) {
    on<ThemeToggled>(_onThemeToggled);
    on<ThemeModeSet>(_onThemeModeSet);
  }

  static const String _prefKey = 'isDark';

  Future<void> _onThemeToggled(
    ThemeToggled event,
    Emitter<ThemeState> emit,
  ) async {
    final next = !state.isDark;
    await _persist(next);
    emit(state.copyWith(isDark: next));
  }

  Future<void> _onThemeModeSet(
    ThemeModeSet event,
    Emitter<ThemeState> emit,
  ) async {
    if (state.isDark == event.isDark) return;
    await _persist(event.isDark);
    emit(state.copyWith(isDark: event.isDark));
  }

  Future<void> _persist(bool isDark) async {
    try {
      await CacheHelper.put(key: _prefKey, value: isDark);
    } catch (_) {
      // Ignore cache write errors in unit-test environments without CacheHelper init.
    }
  }
}
