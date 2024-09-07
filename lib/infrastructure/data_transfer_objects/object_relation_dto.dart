import 'package:human_id/core/domain/models/relation.dart';  // Import the domain relation entity

class ObjectRelationDTO {
  final String relatedObjectId;
  final String relationType;

  ObjectRelationDTO({
    required this.relatedObjectId,
    required this.relationType,
  });

  factory ObjectRelationDTO.fromMap(Map<String, dynamic> map) {
    return ObjectRelationDTO(
      relatedObjectId: map['relatedObjectId'] as String,
      relationType: map['relationType'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'relatedObjectId': relatedObjectId,
      'relationType': relationType,
    };
  }

  ObjectRelation toRelation() {
    return ObjectRelation(
      relatedObjectId: relatedObjectId,
      relationType: relationType,
    );
  }

  static ObjectRelationDTO fromRelation(ObjectRelation relation) {
    return ObjectRelationDTO(
      relatedObjectId: relation.relatedObjectId,
      relationType: relation.relationType,
    );
  }
}
