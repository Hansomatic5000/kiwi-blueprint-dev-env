import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'object_relation_dto.dart';

class ObjectDTO {
  final String id;
  final String type;
  final Map<String, dynamic> attributes;
  final List<ObjectDTO> subObjects;
  final List<ObjectRelationDTO> relations;

  ObjectDTO({
    required this.id,
    required this.type,
    required this.attributes,
    this.subObjects = const [],
    this.relations = const [],
  });

  factory ObjectDTO.fromFirestore(DocumentSnapshot doc) {
    var data = doc.data() as Map<String, dynamic>? ?? {};
    print('Data fetched from Firestore for document ${doc.id}: $data');
    return ObjectDTO.fromMap(doc.id, data);
  }

  static ObjectDTO fromMap(String docId, Map<String, dynamic> map) {
    print('Converting Firestore data to DTO for $docId: $map');
    List<ObjectDTO> subObjects = (map['subObjects'] as List<dynamic>? ?? [])
        .map((item) => ObjectDTO.fromMap(item['id'] ?? 'sub_default', item as Map<String, dynamic>))
        .toList();

    // Zusicherung, dass Attribute explizit gesetzt werden
    Map<String, dynamic> attributes = {
      'name': map['name'],
      'location': map['location'], // Beispiel, füge hier weitere Felder hinzu
      ...map['attributes'] ?? {}
    };

    return ObjectDTO(
      id: docId,
      type: map['type'] ?? 'default_type',
      attributes: attributes,
      subObjects: subObjects,
      relations: (map['relations'] as List<dynamic>? ?? [])
          .map((item) => ObjectRelationDTO.fromMap(item as Map<String, dynamic>))
          .toList(),
    );
  }

  static ObjectDTO fromEntity(ObjectEntity entity) {
    return ObjectDTO(
      id: entity.id,
      type: entity.type,
      attributes: entity.attributes,
      subObjects: entity.subObjects.map(fromEntity).toList(),
      relations: entity.relations.map(ObjectRelationDTO.fromRelation).toList(),
    );
  }

  Map<String, dynamic> toFirestore() {
    print('Converting DTO to Firestore format for object: $id');
    return {
      'id': id,
      'type': type,
      'attributes': attributes,
      'subObjects': subObjects.map((sub) => sub.toFirestore()).toList(),
      'relations': relations.map((rel) => rel.toMap()).toList(),
    };
  }

  ObjectEntity toEntity() {
    print('Converting DTO to Entity for object: $id with attributes: $attributes');
    return ObjectEntity(
      id: id,
      type: type,
      attributes: attributes,
      subObjects: subObjects.map((dto) => dto.toEntity()).toList(),
      relations: relations.map((dto) => dto.toRelation()).toList(),
    );
  }
}