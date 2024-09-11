// lib/features/schedule/domain/usecases/add_object_use_case.dart
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'package:human_id/core/domain/models/object.dart';

class AddObjectUseCase {
  final ObjectRepository repository;

  AddObjectUseCase(this.repository);

  Future<void> call(ObjectEntity object) async {
    await repository.addObject(object);
  }
}
