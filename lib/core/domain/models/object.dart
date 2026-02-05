import 'package:human_id/core/domain/models/relation.dart' as relation_model;
import 'package:human_id/core/domain/models/tenant.dart';

class ObjectEntity {
  final String id;
  final String name;  // Name hinzugefügt
  final String type;
  final Map<String, dynamic> attributes;
  final List<ObjectEntity> subObjects;
  final List<relation_model.ObjectRelation> relations;
  final Tenant tenant;  // Tenant hinzugefügt

  ObjectEntity({
    required this.id,
    required this.name,
    required this.type,
    this.attributes = const {},
    this.subObjects = const [],
    this.relations = const [],
    required this.tenant,
  });

  ObjectEntity copyWith({
    String? id,
    String? name,
    String? type,
    Map<String, dynamic>? attributes,
    List<ObjectEntity>? subObjects,
    List<relation_model.ObjectRelation>? relations,
    Tenant? tenant,
  }) {
    return ObjectEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      attributes: attributes ?? this.attributes,
      subObjects: subObjects ?? this.subObjects,
      relations: relations ?? this.relations,
      tenant: tenant ?? this.tenant,
    );
  }
}
