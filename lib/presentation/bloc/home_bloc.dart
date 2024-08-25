import 'package:flutter_bloc/flutter_bloc.dart';

// Home Events
abstract class HomeEvent {}

class StartShiftEvent extends HomeEvent {}

class EndShiftEvent extends HomeEvent {}

// Home States
abstract class HomeState {}

class HomeInitial extends HomeState {}

class ShiftRunningState extends HomeState {
  final DateTime startTime;

  ShiftRunningState(this.startTime);
}

class ShiftEndedState extends HomeState {
  final DateTime startTime;
  final DateTime endTime;
  final Duration duration;

  ShiftEndedState(this.startTime, this.endTime, this.duration);
}

// HomeBloc
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  DateTime? _shiftStartTime;

  HomeBloc() : super(HomeInitial()) {
    on<StartShiftEvent>((event, emit) {
      _shiftStartTime = DateTime.now();
      emit(ShiftRunningState(_shiftStartTime!));
    });

    on<EndShiftEvent>((event, emit) {
      final shiftEndTime = DateTime.now();
      final shiftDuration = shiftEndTime.difference(_shiftStartTime!);
      emit(ShiftEndedState(_shiftStartTime!, shiftEndTime, shiftDuration));
      _shiftStartTime = null;
    });
  }
}
