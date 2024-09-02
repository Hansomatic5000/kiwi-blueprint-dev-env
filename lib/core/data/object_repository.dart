// lib/core/data/object_repository.dart

abstract class ObjectRepository<T> {
  Future<List<T>> getObjectsByType(String type);
  Future<T?> getObjectById(String id);
  Future<void> addObject(T object);
  Future<void> addSubObject(String parentObjectId, T subObject);
  Future<void> updateObject(T object);
  Future<void> deleteObject(String objectId);
  Future<void> assignRelation(String objectId, String relatedObjectId, String relationType);
}
