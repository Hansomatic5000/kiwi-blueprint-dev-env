//  lib/core/data/repositories/object_repository_impl.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'package:human_id/infrastructure/data_transfer_objects/object_dto.dart';

class ObjectRepositoryImpl implements ObjectRepository {
  final FirebaseFirestore firestore;

  ObjectRepositoryImpl(this.firestore);

  @override
  Future<List<ObjectEntity>> getObjectsByType(String type) async {
    var snapshot = await firestore.collection('objects').where('type', isEqualTo: type).get();
    return snapshot.docs.map((doc) => ObjectDTO.fromFirestore(doc).toEntity()).toList();
  }

  @override
  Future<ObjectEntity?> getObjectById(String id) async {
    var doc = await firestore.collection('objects').doc(id).get();
    if (doc.exists) {
      return ObjectDTO.fromFirestore(doc).toEntity();
    }
    return null;
  }

  @override
  Future<void> addObject(ObjectEntity object) async {
    await firestore.collection('objects').doc(object.id).set(ObjectDTO.fromEntity(object).toFirestore());
  }

  @override
  Future<void> addSubObject(String parentObjectId, ObjectEntity subObject) async {
    var parentDoc = await firestore.collection('objects').doc(parentObjectId).get();
    if (parentDoc.exists) {
      var subObjectsList = List<Map<String, dynamic>>.from(parentDoc.data()?['subObjects'] ?? []);
      subObjectsList.add(ObjectDTO.fromEntity(subObject).toFirestore());
      await firestore.collection('objects').doc(parentObjectId).update({'subObjects': subObjectsList});
    }
  }

  @override
  Future<void> updateObject(ObjectEntity object) async {
    await firestore.collection('objects').doc(object.id).update(ObjectDTO.fromEntity(object).toFirestore());
  }

  @override
  Future<void> deleteObject(String objectId) async {
    await firestore.collection('objects').doc(objectId).delete();
  }

  @override
  Future<void> assignRelation(String objectId, String relatedObjectId, String relationType) async {
    await firestore.collection('objects').doc(objectId).update({
      'relations': FieldValue.arrayUnion([{'relatedObjectId': relatedObjectId, 'relationType': relationType}])
    });
  }
}
