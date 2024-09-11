// lib/features/schedule/domain/usecases/add_shift_use_case.dart
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'package:human_id/core/domain/models/object.dart';

class AddShiftUseCase {
  final ObjectRepository repository;

  AddShiftUseCase(this.repository);

  Future<void> call(ObjectEntity shift) async {
    await repository.addObject(shift);
  }
}
