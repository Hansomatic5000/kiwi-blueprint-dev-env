// lib/core/data/repositories/object_repository.dart
import 'package:human_id/core/domain/models/object.dart';

abstract class ObjectRepository {
  Future<List<ObjectEntity>> getObjectsByType(String type);
  Future<ObjectEntity?> getObjectById(String id);
  Future<void> addObject(ObjectEntity object);
  Future<void> addSubObject(String parentObjectId, ObjectEntity subObject);
  Future<void> updateObject(ObjectEntity object);
  Future<void> deleteObject(String objectId);
  Future<void> assignRelation(String objectId, String relatedObjectId, String relationType);
}
