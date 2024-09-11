// lib/features/schedule/domain/usecases/assign_employee_to_shift_use_case.dart
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'package:human_id/core/domain/models/object.dart';

class AssignEmployeeToShiftUseCase {
  final ObjectRepository repository;

  AssignEmployeeToShiftUseCase(this.repository);

  Future<void> call(String shiftId, String employeeId) async {
    var shift = await repository.getObjectById(shiftId);
    if (shift != null && shift.type == 'Shift') {
      List<String> employeeIds = List<String>.from(shift.attributes['employeeIds'] ?? []);
      if (!employeeIds.contains(employeeId)) {
        employeeIds.add(employeeId);
        shift.attributes['employeeIds'] = employeeIds;
        await repository.updateObject(shift);
      }
    } else {
      throw Exception("Shift not found or invalid type.");
    }
  }
}
