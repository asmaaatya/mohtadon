import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../splash.dart';

sealed class SplashEvent extends Equatable {
  const SplashEvent();

  @override
  List<Object?> get props => [];
}

final class SplashRequested extends SplashEvent {
  const SplashRequested();
}

class SplashState extends Equatable {
  const SplashState({this.pageState = PageState.init, this.failure});

  final PageState pageState;
  final Failure? failure;

  SplashState copyWith({PageState? pageState, Failure? failure}) {
    return SplashState(
      pageState: pageState ?? this.pageState,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [pageState, failure];
}

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc(this.getSplashUseCase) : super(const SplashState()) {
    on<SplashRequested>(_onSplashRequested);
  }

  final GetSplashUseCase getSplashUseCase;

  Future<void> _onSplashRequested(
    SplashRequested event,
    Emitter<SplashState> emit,
  ) async {
    emit(state.copyWith(pageState: PageState.loading));
    try {
      final result = await getSplashUseCase(const GetSplashRequest(id: 1));
      result.fold(
        (failure) => emit(
          state.copyWith(
            pageState: PageState.errorWithSnackBar,
            failure: failure,
          ),
        ),
        (_) => emit(state.copyWith(pageState: PageState.success)),
      );
    } catch (_) {
      emit(state.copyWith(pageState: PageState.errorWithSnackBar));
    }
  }
}
