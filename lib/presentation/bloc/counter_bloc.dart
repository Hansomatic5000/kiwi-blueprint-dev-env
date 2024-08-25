import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:human_id/domain/usecases/increment_counter_usecases.dart';

final logger = Logger();

// Define the events
abstract class CounterEvent {}

class IncrementCounterEvent extends CounterEvent {}
class StartTimerEvent extends CounterEvent {}
class StopTimerEvent extends CounterEvent {}

// Define the states
class CounterState {
  final int count;
  final bool isRunning;
  final Duration duration;

  CounterState({required this.count, required this.isRunning, required this.duration});

  CounterState copyWith({int? count, bool? isRunning, Duration? duration}) {
    return CounterState(
      count: count ?? this.count,
      isRunning: isRunning ?? this.isRunning,
      duration: duration ?? this.duration,
    );
  }
}

class CounterBloc extends Bloc<CounterEvent, CounterState> {
  final IncrementCounterUseCase _incrementCounterUseCase = IncrementCounterUseCase();
  late DateTime _startTime;
  late DateTime _stopTime;

  CounterBloc() : super(CounterState(count: 0, isRunning: false, duration: Duration.zero)) {
    on<IncrementCounterEvent>((event, emit) {
      final newCount = _incrementCounterUseCase.execute(state.count);
      emit(state.copyWith(count: newCount));
    });

    on<StartTimerEvent>((event, emit) {
      _startTime = DateTime.now();
      emit(state.copyWith(isRunning: true, duration: Duration.zero));
      logger.i('Timer started');
    });

    on<StopTimerEvent>((event, emit) {
      _stopTime = DateTime.now();
      final duration = _stopTime.difference(_startTime);
      emit(state.copyWith(isRunning: false, duration: duration));
      logger.i('Timer stopped. Duration: ${duration.inSeconds} seconds');
    });
  }
}
