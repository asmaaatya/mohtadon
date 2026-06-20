// GENERATED FILE - DO NOT EDIT

import '../../splash.dart';
part 'splash_state.dart';

class SplashCubit extends BaseCubit<SplashState> {
  SplashCubit(this.getSplashUseCase) : super(const SplashState());

  final GetSplashUseCase getSplashUseCase;

  Future<void> getSplash() async {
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
        (data) => emit(state.copyWith(pageState: PageState.success)),
      );
    } catch (_) {
      emit(state.copyWith(pageState: PageState.errorWithSnackBar));
    }
  }
}
