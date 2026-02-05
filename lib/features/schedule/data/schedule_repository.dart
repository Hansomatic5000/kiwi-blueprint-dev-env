import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/core/data/repositories/object_repository.dart';

abstract class ScheduleRepository extends ObjectRepository {
  Future<List<ObjectEntity>> getShiftsByObject(String objectId);
  Future<List<ObjectEntity>> getEmployeesByShift(String shiftId);
  Future<void> addShift(ObjectEntity shift);
  Future<void> updateShift(ObjectEntity shift);
  Future<void> deleteShift(String shiftId);
  Future<void> assignEmployee(String shiftId, String employeeId);
  Future<List<ObjectEntity>> getAllObjects();  // Hinzufügen dieser Methode
}
