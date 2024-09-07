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

  ScheduleObjectsLoaded(this.objects);

  @override
  List<Object?> get props => [objects];
}

class ScheduleError extends ScheduleState {
  final String error;

  ScheduleError(this.error);

  @override
  List<Object?> get props => [error];
}
