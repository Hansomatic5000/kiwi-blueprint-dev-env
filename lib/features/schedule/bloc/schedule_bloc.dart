import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/features/schedule/data/schedule_repository.dart'; // Adjusted import
import 'package:human_id/core/domain/models/object.dart';
import 'schedule_event.dart';
import 'schedule_state.dart';

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  final ScheduleRepository repository;

  ScheduleBloc({required this.repository}) : super(ScheduleLoading()) {
    on<LoadObjectsEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        List<ObjectEntity> objects = await repository.getObjectsByType(event.objectType);
        Map<String, List<ObjectEntity>> shiftsMap = {};
        Map<String, List<ObjectEntity>> employeesMap = {};

        for (var object in objects) {
          var shifts = await repository.getShiftsByObject(object.id);
          shiftsMap[object.id] = shifts;
          for (var shift in shifts) {
            var employees = await repository.getEmployeesByShift(shift.id);
            employeesMap[shift.id] = employees;
          }
        }

        emit(ScheduleObjectsLoaded(objects, shiftsMap, employeesMap));  // Correct constructor call
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });

    on<AddObjectEvent>((event, emit) async {
      try {
        await repository.addObject(event.object);
        List<ObjectEntity> objects = await repository.getObjectsByType(event.object.type);
        emit(ScheduleObjectsLoaded(objects, {}, {}));  // Correct constructor call
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });

    on<AddSubObjectEvent>((event, emit) async {
      try {
        await repository.addSubObject(event.parentObjectId, event.subObject);
        List<ObjectEntity> objects = await repository.getObjectsByType(event.subObject.type);
        emit(ScheduleObjectsLoaded(objects, {}, {}));  // Correct constructor call
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });
  }
}