// lib/features/schedule/bloc/schedule_event.dart

import 'package:equatable/equatable.dart';
import 'package:human_id/core/domain/models/object.dart';

abstract class ScheduleEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadObjectsEvent extends ScheduleEvent {
  final String objectType;

  LoadObjectsEvent(this.objectType);

  @override
  List<Object?> get props => [];  // Keine Parameter, leere Liste
}

class AddObjectEvent extends ScheduleEvent {
  final ObjectEntity object;

  AddObjectEvent(this.object);

  @override
  List<Object?> get props => [object];
}

class AddSubObjectEvent extends ScheduleEvent {
  final String parentObjectId;
  final ObjectEntity subObject;

  AddSubObjectEvent(this.parentObjectId, this.subObject);

  @override
  List<Object?> get props => [parentObjectId, subObject];
}

class AssignEmployeeEvent extends ScheduleEvent {
  final String objectId;
  final String employeeId;

  AssignEmployeeEvent(this.objectId, this.employeeId);

  @override
  List<Object?> get props => [objectId, employeeId];
}
