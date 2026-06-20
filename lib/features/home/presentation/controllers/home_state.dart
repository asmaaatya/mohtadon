// GENERATED FILE - DO NOT EDIT

part of 'home_cubit.dart';

class HomeState extends BaseState {
  const HomeState({
    super.pageState = PageState.init,
    super.failure,
    super.successMessage,
    super.successIcon,
  });

  @override
  HomeState copyWith({
    PageState? pageState,
    Failure? failure,
    String? successMessage,
    String? successIcon,
  }) {
    return HomeState(
      pageState: pageState ?? this.pageState,
      failure: failure ?? this.failure,
      successMessage: successMessage ?? this.successMessage,
      successIcon: successIcon ?? this.successIcon,
    );
  }

  @override
  List<Object> get props => [pageState];
}
