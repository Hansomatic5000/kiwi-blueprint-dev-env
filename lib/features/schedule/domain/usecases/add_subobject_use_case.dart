// lib/features/schedule/domain/usecases/add_subobject_use_case.dart
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'package:human_id/core/domain/models/object.dart';

class AddSubObjectUseCase {
  final ObjectRepository repository;

  AddSubObjectUseCase(this.repository);

  Future<void> call(String parentObjectId, ObjectEntity subObject) async {
    await repository.addSubObject(parentObjectId, subObject);
  }
}
