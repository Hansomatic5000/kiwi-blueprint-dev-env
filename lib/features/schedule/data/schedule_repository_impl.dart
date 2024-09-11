import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/infrastructure/data_transfer_objects/object_dto.dart';

class ScheduleRepositoryImpl implements ObjectRepository {
  final FirebaseFirestore firestore;

  ScheduleRepositoryImpl(this.firestore);

  @override
  Future<List<ObjectEntity>> getObjectsByType(String type) async {
    var snapshot = await firestore.collection('objects').where('type', isEqualTo: type).get();
    var objects = snapshot.docs.map((doc) => ObjectDTO.fromFirestore(doc).toEntity()).toList();
    print('Loaded objects from Firestore: ${objects.map((o) => o.id)}');
    return objects;
  }

  @override
  Future<ObjectEntity?> getObjectById(String id) async {
    var doc = await firestore.collection('objects').doc(id).get();
    if (doc.exists) {
      print('Document fetched by ID $id: ${doc.data()}');
      return ObjectDTO.fromFirestore(doc).toEntity();
    }
    print('No document found by ID $id');
    return null;
  }

  @override
  Future<void> addObject(ObjectEntity object) async {
    print('Adding object to Firestore: ${object.id}');
    await firestore.collection('objects').doc(object.id).set(ObjectDTO.fromEntity(object).toFirestore());
  }

  @override
  Future<void> addSubObject(String parentObjectId, ObjectEntity subObject) async {
    var parentDoc = await firestore.collection('objects').doc(parentObjectId).get();
    if (parentDoc.exists) {
      print('Adding sub-object under parent object ID $parentObjectId: ${subObject.id}');
      var subObjectsList = List<Map<String, dynamic>>.from(parentDoc.data()?['subObjects'] ?? []);
      subObjectsList.add(ObjectDTO.fromEntity(subObject).toFirestore());
      await firestore.collection('objects').doc(parentObjectId).update({'subObjects': subObjectsList});
    } else {
      print('Parent object not found by ID $parentObjectId');
      throw Exception("Parent object not found");
    }
  }

  @override
  Future<void> updateObject(ObjectEntity object) async {
    print('Updating object in Firestore: ${object.id}');
    await firestore.collection('objects').doc(object.id).update(ObjectDTO.fromEntity(object).toFirestore());
  }

  @override
  Future<void> deleteObject(String objectId) async {
    print('Deleting object from Firestore: $objectId');
    await firestore.collection('objects').doc(objectId).delete();
  }

  @override
  Future<void> assignRelation(String objectId, String relatedObjectId, String relationType) async {
    print('Assigning relation in object $objectId to $relatedObjectId with type $relationType');
    await firestore.collection('objects').doc(objectId).update({
      'relations': FieldValue.arrayUnion([{'relatedObjectId': relatedObjectId, 'relationType': relationType}])
    });
  }
}