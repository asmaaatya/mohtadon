// GENERATED FILE - DO NOT EDIT

import '../../home.dart';
part 'home_state.dart';

class HomeCubit extends BaseCubit<HomeState> {
  HomeCubit(this.getHomeUseCase) : super(const HomeState());

  final GetHomeUseCase getHomeUseCase;

  Future<void> getHome() async {
    emit(state.copyWith(pageState: PageState.loading));
    try {
      final result = await getHomeUseCase(const GetHomeRequest(id: 1));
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
