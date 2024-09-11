import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'schedule_event.dart';
import 'schedule_state.dart';

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  final ObjectRepository repository;

  ScheduleBloc({required this.repository}) : super(ScheduleLoading()) {
    on<LoadObjectsEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        List<ObjectEntity> objects = await repository.getObjectsByType(event.objectType);
        if(objects.isEmpty) {
          print("No objects found for type ${event.objectType}");
        }
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        print("Error loading objects: $e"); // Log the error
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

    on<AddSubObjectEvent>((event, emit) async {
      try {
        await repository.addSubObject(event.parentObjectId, event.subObject);
        List<ObjectEntity> objects = await repository.getObjectsByType(event.subObject.type);
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });

    on<AssignEmployeeEvent>((event, emit) async {
      try {
        await repository.assignRelation(event.objectId, event.employeeId, 'employee');
        List<ObjectEntity> objects = await repository.getObjectsByType('Shift');
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });
  }
}