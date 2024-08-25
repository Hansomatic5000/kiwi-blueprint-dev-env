import 'package:flutter_bloc/flutter_bloc.dart';

// Events
abstract class SplashScreenEvent {}

class StartSplashScreenEvent extends SplashScreenEvent {}

// States
abstract class SplashScreenState {}

class SplashScreenInitial extends SplashScreenState {}

class SplashScreenNavigate extends SplashScreenState {}

// Bloc
class SplashScreenBloc extends Bloc<SplashScreenEvent, SplashScreenState> {
  SplashScreenBloc() : super(SplashScreenInitial()) {
    on<StartSplashScreenEvent>(_onStartSplashScreen);
  }

  void _onStartSplashScreen(
      StartSplashScreenEvent event, Emitter<SplashScreenState> emit) async {
    await Future.delayed(const Duration(seconds: 3));
    emit(SplashScreenNavigate());
  }
}
