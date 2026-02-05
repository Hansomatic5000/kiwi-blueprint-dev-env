// lib/features/schedule/domain/models/schedule_entity.dart
import 'package:human_id/core/domain/models/object.dart';

class ScheduleEntity {
  final String id;
  final String name;
  final List<String> employeeIds;

  ScheduleEntity({
    required this.id,
    required this.name,
    this.employeeIds = const [],
  });

  // Diese Methode bleibt für Shift-Objekte
  ObjectEntity toShiftObject() {
    return ObjectEntity(
      id: id,
      type: 'Shift',
      attributes: {
        'name': name,
        'employeeIds': employeeIds,
      },
      subObjects: [],
      relations: [],
    );
  }

  // Neue Methode für Gebäude-Objekte
  ObjectEntity toBuildingObject() {
    return ObjectEntity(
      id: id,
      type: 'Building',  // Den Typ hier auf 'Building' setzen
      attributes: {
        'name': name,
      },
      subObjects: [],
      relations: [],
    );
  }
}
