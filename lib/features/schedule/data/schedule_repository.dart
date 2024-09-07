//lib/features/schedule/data/schedule_repository.dart

import 'package:human_id/core/domain/models/object.dart';

abstract class ScheduleRepository {
  Future<List<ObjectEntity>> getObjectsByType(String type);
  Future<ObjectEntity?> getObjectById(String id);
  Future<void> addObject(ObjectEntity object);
  Future<void> addSubObject(String parentObjectId, ObjectEntity subObject);
  Future<void> addShift(ObjectEntity shift);
  Future<void> updateShift(ObjectEntity shift);
  Future<void> deleteShift(String shiftId);
  Future<void> assignEmployee(String shiftId, String employeeId);
}

