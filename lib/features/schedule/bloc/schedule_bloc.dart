// lib/presentation/bloc/schedule_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'schedule_event.dart';
import 'schedule_state.dart';

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  final ObjectRepository repository;

  ScheduleBloc({required this.repository}) : super(ScheduleInitial()) {
    on<LoadObjectsEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        List<ObjectEntity> objects = await repository.getObjectsByType(event.objectType);
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });

    on<AddObjectEvent>((event, emit) async {
      try {
        await repository.addObject(event.object);
        List<ObjectEntity> objects = await repository.getObjectsByType(event.object.type);
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });

    on<AssignEmployeeEvent>((event, emit) async {
      try {
        // Logic for assigning an employee to an object
        await repository.assignRelation(event.objectId, event.employeeId, 'employee');
        emit(ScheduleLoading());
        var objects = await repository.getObjectsByType('Shift');
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });
  }
}
