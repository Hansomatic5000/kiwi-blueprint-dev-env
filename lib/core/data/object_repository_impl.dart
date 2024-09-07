//lib/core/data/object_repository_impl.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/core/data/object_repository.dart';
import 'package:human_id/core/domain/object.dart';
import 'package:human_id/core/domain/relation.dart';  // Importiere die Relation Klasse

class ObjectRepositoryImpl extends ObjectRepository<ObjectEntity> {
  final FirebaseFirestore firestore;

  ObjectRepositoryImpl(this.firestore);

  @override
  Future<List<ObjectEntity>> getObjectsByType(String type) async {
    QuerySnapshot snapshot = await firestore
        .collection('objects')
        .where('type', isEqualTo: type)
        .get();
    return snapshot.docs.map((doc) => _fromMap(doc.data() as Map<String, dynamic>)).toList();
  }

  @override
  Future<ObjectEntity?> getObjectById(String id) async {
    DocumentSnapshot doc = await firestore.collection('objects').doc(id).get();
    if (doc.exists) {
      return _fromMap(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  @override
  Future<void> addObject(ObjectEntity object) async {
    await firestore.collection('objects').doc(object.id).set(_toMap(object));
  }

  @override
  Future<void> addSubObject(String parentObjectId, ObjectEntity subObject) async {
    await firestore.collection('objects').doc(parentObjectId).update({
      'subObjects': FieldValue.arrayUnion([_toMap(subObject)]),
    });
  }

  @override
  Future<void> updateObject(ObjectEntity object) async {
    await firestore.collection('objects').doc(object.id).update(_toMap(object));
  }

  @override
  Future<void> deleteObject(String objectId) async {
    await firestore.collection('objects').doc(objectId).delete();
  }

  @override
  Future<void> assignRelation(String objectId, String relatedObjectId, String relationType) async {
    await firestore.collection('objects').doc(objectId).update({
      'relations': FieldValue.arrayUnion([
        {
          'relatedObjectId': relatedObjectId,
          'relationType': relationType,
        }
      ]),
    });
  }

  ObjectEntity _fromMap(Map<String, dynamic> map) {
    return ObjectEntity(
      id: map['id'],
      type: map['type'],
      attributes: Map<String, dynamic>.from(map['attributes']),
      subObjects: (map['subObjects'] as List)
          .map((subMap) => _fromMap(subMap as Map<String, dynamic>))
          .toList(),
      relations: (map['relations'] as List)
          .map((relMap) => ObjectRelation.fromMap(relMap as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> _toMap(ObjectEntity object) {
    return {
      'id': object.id,
      'type': object.type,
      'attributes': object.attributes,
      'subObjects': object.subObjects.map((subObject) => _toMap(subObject)).toList(),
      'relations': object.relations.map((relation) => relation.toMap()).toList(),
    };
  }
}
