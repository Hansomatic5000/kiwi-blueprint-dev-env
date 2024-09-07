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
    var data = doc.data() as Map<String, dynamic>?; // Sicherstellen, dass Null-Handling vorhanden ist
    print('Loading data for docId: ${doc.id}, data: $data'); // Debugging
    if (data == null) {
      throw StateError('Received null data from Firestore for document with ID: ${doc.id}');
    }
    return ObjectDTO.fromMap(data);
  }

  factory ObjectDTO.fromMap(Map<String, dynamic> map) {
    print('Converting map to ObjectDTO: $map'); // Debugging
    return ObjectDTO(
      id: map['id'] as String? ?? 'default_id', // Default-Wert, falls null
      type: map['type'] as String? ?? 'default_type',
      attributes: map['attributes'] as Map<String, dynamic>? ?? {},
      subObjects: (map['subObjects'] as List<dynamic>? ?? [])
          .map((item) => ObjectDTO.fromMap(item as Map<String, dynamic>? ?? {})) // Sicherstellen, dass item nicht null ist
          .toList(),
      relations: (map['relations'] as List<dynamic>? ?? [])
          .map((item) => ObjectRelationDTO.fromMap(item as Map<String, dynamic>? ?? {})) // Sicherstellen, dass item nicht null ist
          .toList(),
    );
  }


  Map<String, dynamic> toFirestore() {
    var data = {
      'id': id,
      'type': type,
      'attributes': attributes,
      'subObjects': subObjects.map((sub) => sub.toFirestore()).toList(),
      'relations': relations.map((rel) => rel.toMap()).toList(),
    };
    print('Converting ObjectDTO to map for Firestore: $data'); // Debugging
    return data;
  }

  ObjectEntity toEntity() {
    print('Converting ObjectDTO to ObjectEntity: $this'); // Debugging
    return ObjectEntity(
      id: id,
      type: type,
      attributes: attributes,
      subObjects: subObjects.map((dto) => dto.toEntity()).toList(),
      relations: relations.map((dto) => dto.toRelation()).toList(),
    );
  }

  static ObjectDTO fromEntity(ObjectEntity entity) {
    print('Converting ObjectEntity to ObjectDTO: $entity'); // Debugging
    return ObjectDTO(
      id: entity.id,
      type: entity.type,
      attributes: entity.attributes,
      subObjects: entity.subObjects.map((sub) => ObjectDTO.fromEntity(sub)).toList(),
      relations: entity.relations.map((rel) => ObjectRelationDTO.fromRelation(rel)).toList(),
    );
  }
}
