// lib/features/schedule/bloc/schedule_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/core/data/object_repository.dart';
import 'package:human_id/core/domain/object.dart';
import 'package:human_id/features/schedule/bloc/schedule_event.dart';
import 'package:human_id/features/schedule/bloc/schedule_state.dart';

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  final ObjectRepository<ObjectEntity> repository;

  ScheduleBloc({required this.repository}) : super(ScheduleInitial()) {
    on<LoadObjectsEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        final objects = await repository.getObjectsByType(event.objectType);
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });

    on<AddObjectEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        await repository.addObject(event.object);
        final objects = await repository.getObjectsByType(event.object.type);
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });

    on<AddSubObjectEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        await repository.addSubObject(event.parentObjectId, event.subObject);
        final objects = await repository.getObjectsByType('Building');
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });

    on<AssignEmployeeEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        final subObject = await repository.getObjectById(event.objectId);
        if (subObject != null) {
          subObject.attributes['employeeIds'] ??= [];
          (subObject.attributes['employeeIds'] as List).add(event.employeeId);
          await repository.updateObject(subObject);
          final objects = await repository.getObjectsByType('Building');
          emit(ScheduleObjectsLoaded(objects));
        } else {
          emit(ScheduleError('SubObject not found'));
        }
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });
  }
}
