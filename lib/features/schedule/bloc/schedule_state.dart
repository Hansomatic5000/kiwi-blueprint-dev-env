// lib/features/schedule/bloc/schedule_state.dart
import 'package:equatable/equatable.dart';
import 'package:human_id/core/domain/models/object.dart';

abstract class ScheduleState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ScheduleInitial extends ScheduleState {}

class ScheduleLoading extends ScheduleState {}

class ScheduleObjectsLoaded extends ScheduleState {
  final List<ObjectEntity> objects;
  final Map<String, List<ObjectEntity>> shiftsMap;
  final Map<String, List<ObjectEntity>> employeesMap;

  ScheduleObjectsLoaded(this.objects, this.shiftsMap, this.employeesMap);

  @override
  List<Object?> get props => [objects, shiftsMap, employeesMap];
}

class ScheduleError extends ScheduleState {
  final String error;

  ScheduleError(this.error);

  @override
  List<Object?> get props => [error];
}
