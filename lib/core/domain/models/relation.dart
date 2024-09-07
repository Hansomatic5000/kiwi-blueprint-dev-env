// lib/core/domain/relation.dart

class ObjectRelation {
  final String relatedObjectId;
  final String relationType;

  ObjectRelation({
    required this.relatedObjectId,
    required this.relationType,
  });

  factory ObjectRelation.fromMap(Map<String, dynamic> map) {
    return ObjectRelation(
      relatedObjectId: map['relatedObjectId'],
      relationType: map['relationType'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'relatedObjectId': relatedObjectId,
      'relationType': relationType,
    };
  }
}
