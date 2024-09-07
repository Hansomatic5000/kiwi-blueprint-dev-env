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
}

