// GENERATED FILE - DO NOT EDIT

part of 'splash_cubit.dart';

class SplashState extends BaseState {
  const SplashState({
    super.pageState = PageState.init,
    super.failure,
    super.successMessage,
    super.successIcon,
  });

  @override
  SplashState copyWith({
    PageState? pageState,
    Failure? failure,
    String? successMessage,
    String? successIcon,
  }) {
    return SplashState(
      pageState: pageState ?? this.pageState,
      failure: failure ?? this.failure,
      successMessage: successMessage ?? this.successMessage,
      successIcon: successIcon ?? this.successIcon,
    );
  }

  @override
  List<Object> get props => [pageState];
}
