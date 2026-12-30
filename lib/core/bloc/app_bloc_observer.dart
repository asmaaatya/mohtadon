import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Global BLoC observer providing structured debug traces for every Event,
/// Transition, and Error across the Mohtadon application.
class AppBlocObserver extends BlocObserver {
  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    if (kDebugMode && event.runtimeType.toString() != 'HomeClockTicked') {
      debugPrint('[BLoC Event] ${bloc.runtimeType} -> $event');
    }
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    if (kDebugMode &&
        transition.event.runtimeType.toString() != 'HomeClockTicked') {
      debugPrint(
        '[BLoC Transition] ${bloc.runtimeType} | '
        '${transition.event.runtimeType}',
      );
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    if (kDebugMode) {
      debugPrint('[BLoC Error] ${bloc.runtimeType}: $error');
    }
  }
}
