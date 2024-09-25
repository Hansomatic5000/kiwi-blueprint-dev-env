import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/infrastructure/data_transfer_objects/object_relation_dto.dart';

class ObjectDTO {
  final String id;
  final String type;
  final Map<String, dynamic> attributes;
  final List<ObjectDTO> subObjects;
  final List<ObjectRelationDTO> relations;  // Assuming ObjectRelationDTO is defined elsewhere

  ObjectDTO({
    required this.id,
    required this.type,
    required this.attributes,
    this.subObjects = const [],
    this.relations = const [],
  });

  factory ObjectDTO.fromFirestore(DocumentSnapshot doc) {
    var data = doc.data() as Map<String, dynamic> ?? {};
    return ObjectDTO(
      id: doc.id,
      type: data['type'] ?? '',
      attributes: {
        'name': data['name'] ?? 'Unbenannt',  // Setzt 'Unbenannt', wenn kein Name vorhanden
        ...data['attributes'] ?? {}
      },
      subObjects: (data['subObjects'] as List<dynamic>? ?? [])
          .map((e) => ObjectDTO.fromMap(e as Map<String, dynamic>))
          .toList(),
      relations: (data['relations'] as List<dynamic>? ?? [])
          .map((e) => ObjectRelationDTO.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'type': type,
      'attributes': attributes,
      'subObjects': subObjects.map((sub) => sub.toFirestore()).toList(),
      'relations': relations.map((rel) => rel.toMap()).toList(),
    };
  }

  static ObjectDTO fromMap(Map<String, dynamic> map) {
    return ObjectDTO(
      id: map['id'] ?? '',
      type: map['type'] ?? '',
      attributes: map['attributes'] ?? {},
      subObjects: (map['subObjects'] as List<dynamic>? ?? [])
          .map((e) => ObjectDTO.fromMap(e as Map<String, dynamic>))
          .toList(),
      relations: (map['relations'] as List<dynamic>? ?? [])
          .map((e) => ObjectRelationDTO.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  // Hinzufügen der fromEntity Methode
  static ObjectDTO fromEntity(ObjectEntity entity) {
    return ObjectDTO(
      id: entity.id,
      type: entity.type,
      attributes: entity.attributes,
      subObjects: entity.subObjects.map(fromEntity).toList(), // Rekursive Umwandlung für Subobjekte
      relations: entity.relations.map((rel) => ObjectRelationDTO.fromRelation(rel)).toList(),
    );
  }

  ObjectEntity toEntity() {
    return ObjectEntity(
      id: id,
      type: type,
      attributes: attributes,
      subObjects: subObjects.map((dto) => dto.toEntity()).toList(),
      relations: relations.map((dto) => dto.toRelation()).toList(),
    );
  }
}