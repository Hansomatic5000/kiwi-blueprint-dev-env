// lib/core/domain/object.dart

import 'relation.dart';  // Importiere die Relation Klasse

class ObjectEntity {
  final String id;
  final String type;
  final Map<String, dynamic> attributes;
  final List<ObjectEntity> subObjects;
  final List<ObjectRelation> relations;

  ObjectEntity({
    required this.id,
    required this.type,
    required this.attributes,
    this.subObjects = const [],
    this.relations = const [],
  });

  ObjectEntity copyWith({
    String? id,
    String? type,
    Map<String, dynamic>? attributes,
    List<ObjectEntity>? subObjects,
    List<ObjectRelation>? relations,
  }) {
    return ObjectEntity(
      id: id ?? this.id,
      type: type ?? this.type,
      attributes: attributes ?? this.attributes,
      subObjects: subObjects ?? this.subObjects,
      relations: relations ?? this.relations,
    );
  }
}

