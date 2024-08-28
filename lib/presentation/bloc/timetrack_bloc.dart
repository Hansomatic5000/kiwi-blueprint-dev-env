import 'package:flutter_bloc/flutter_bloc.dart';

abstract class TimeTrackEvent {}

class StartShiftEvent extends TimeTrackEvent {}

class EndShiftEvent extends TimeTrackEvent {}

abstract class TimeTrackState {}

class TimeTrackInitial extends TimeTrackState {}

class ShiftRunningState extends TimeTrackState {
  final DateTime startTime;

  ShiftRunningState(this.startTime);
}

class ShiftEndedState extends TimeTrackState {
  final DateTime startTime;
  final DateTime endTime;
  final Duration duration;

  ShiftEndedState(this.startTime, this.endTime, this.duration);
}

class ShiftHistoryState extends TimeTrackState {
  final List<ShiftEndedState> shifts;

  ShiftHistoryState(this.shifts);
}

class TimeTrackBloc extends Bloc<TimeTrackEvent, TimeTrackState> {
  DateTime? _shiftStartTime;
  final List<ShiftEndedState> _shiftHistory = [];

  TimeTrackBloc() : super(TimeTrackInitial()) {
    on<StartShiftEvent>((event, emit) {
      _shiftStartTime = DateTime.now();
      emit(ShiftRunningState(_shiftStartTime!));
    });

    on<EndShiftEvent>((event, emit) {
      final shiftEndTime = DateTime.now();
      final shiftDuration = shiftEndTime.difference(_shiftStartTime!);
      final endedShift = ShiftEndedState(_shiftStartTime!, shiftEndTime, shiftDuration);
      _shiftHistory.insert(0, endedShift);
      emit(ShiftHistoryState(_shiftHistory));
      _shiftStartTime = null;
    });
  }
}
