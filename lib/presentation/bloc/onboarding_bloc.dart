import 'package:flutter_bloc/flutter_bloc.dart';

// Onboarding Events
abstract class OnboardingEvent {}

class CompleteOnboardingEvent extends OnboardingEvent {}

// Onboarding States
abstract class OnboardingState {}

class OnboardingInitial extends OnboardingState {}

class OnboardingCompleted extends OnboardingState {}

// OnboardingBloc
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(OnboardingInitial()) {
    on<CompleteOnboardingEvent>((event, emit) {
      print("CompleteOnboardingEvent received");
      emit(OnboardingCompleted());
    });
  }
}

