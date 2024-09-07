// lib/features/schedule/data/schedule_repository_impl.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/infrastructure/data_transfer_objects/object_dto.dart';

class ScheduleRepositoryImpl implements ObjectRepository {
  final FirebaseFirestore firestore;

  ScheduleRepositoryImpl(this.firestore);

  @override
  Future<List<ObjectEntity>> getObjectsByType(String type) async {
    print('Fetching objects of type: $type'); // Debugging
    var snapshot = await firestore.collection('objects').where('type', isEqualTo: type).get();
    var objects = snapshot.docs.map((doc) => ObjectDTO.fromFirestore(doc).toEntity()).toList();
    print('Fetched objects: $objects'); // Debugging
    return objects;
  }

  @override
  Future<ObjectEntity?> getObjectById(String id) async {
    print('Fetching object by ID: $id'); // Debugging
    var doc = await firestore.collection('objects').doc(id).get();
    if (doc.exists) {
      print('Found object: ${doc.data()}'); // Debugging
      return ObjectDTO.fromFirestore(doc).toEntity();
    }
    print('No object found with ID: $id'); // Debugging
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
      var parentData = parentDoc.data();
      var subObjectsList = List<Map<String, dynamic>>.from(parentData?['subObjects'] ?? []);
      subObjectsList.add(ObjectDTO.fromEntity(subObject).toFirestore());
      await firestore.collection('objects').doc(parentObjectId).update({'subObjects': subObjectsList});
    } else {
      throw Exception("Parent object not found");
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
