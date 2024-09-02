// lib/core/domain/relation.dart

class ObjectRelation {
  final String relatedObjectId;
  final String relationType;

  ObjectRelation({
    required this.relatedObjectId,
    required this.relationType,
  });
}
