import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/features/schedule/data/schedule_repository.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'schedule_event.dart';
import 'schedule_state.dart';

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  final ScheduleRepository repository;

  ScheduleBloc({required this.repository}) : super(ScheduleLoading()) {
    on<LoadObjectsEvent>((event, emit) async {
      print('Loading all objects');
      emit(ScheduleLoading());
      try {
        List<ObjectEntity> objects = await repository.getAllObjects();
        Map<String, List<ObjectEntity>> shiftsMap = {};
        Map<String, List<ObjectEntity>> employeesMap = {};

        for (var object in objects) {
          print('Loading shifts for object ID: ${object.id}');
          var shifts = await repository.getShiftsByObject(object.id);
          shiftsMap[object.id] = shifts;

          for (var shift in shifts) {
            print('Loading employees for shift ID: ${shift.id}');
            var employees = await repository.getEmployeesByShift(shift.id);
            employeesMap[shift.id] = employees;
            print('Loaded ${employees.length} employees for shift ID: ${shift.id}');
          }
        }

        print('Loaded ${objects.length} objects');
        emit(ScheduleObjectsLoaded(objects, shiftsMap, employeesMap));
      } catch (e) {
        print('Error loading all objects: $e');
        emit(ScheduleError(e.toString()));
      }
    });

    on<AddObjectEvent>((event, emit) async {
      print('Füge Objekt hinzu: ${event.object}');
      try {
        await repository.addObject(event.object);
        List<ObjectEntity> objects = await repository.getObjectsByType('');  // Nutze hier ebenfalls einen leeren String oder spezifischen Standard
        print('Objekt hinzugefügt, UI mit neuer Objektliste aktualisieren');
        emit(ScheduleObjectsLoaded(objects, const {}, const {}));
      } catch (e) {
        print('Fehler beim Hinzufügen des Objekts: $e');
        emit(ScheduleError(e.toString()));
      }
    });

    on<AddSubObjectEvent>((event, emit) async {
      print('Füge Unterobjekt unter Eltern-ID: ${event.parentObjectId} mit Unterobjekt-ID: ${event.subObject.id} hinzu');
      try {
        await repository.addSubObject(event.parentObjectId, event.subObject);
        List<ObjectEntity> objects = await repository.getObjectsByType('');  // Auch hier den leeren String verwenden
        print('Unterobjekt hinzugefügt, UI aktualisieren');
        emit(ScheduleObjectsLoaded(objects, const {}, const {}));
      } catch (e) {
        print('Fehler beim Hinzufügen des Unterobjekts: $e');
        emit(ScheduleError(e.toString()));
      }
    });
  }
}
