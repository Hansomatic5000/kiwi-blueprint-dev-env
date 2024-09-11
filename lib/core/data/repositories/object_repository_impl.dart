import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'package:human_id/infrastructure/data_transfer_objects/object_dto.dart';

class ObjectRepositoryImpl implements ObjectRepository {
  final FirebaseFirestore firestore;

  ObjectRepositoryImpl(this.firestore);

  @override
  Future<List<ObjectEntity>> getObjectsByType(String type) async {
    print('Fetching objects by type: $type');
    var snapshot = await firestore.collection('objects').where('type', isEqualTo: type).get();
    var objects = snapshot.docs.map((doc) => ObjectDTO.fromFirestore(doc).toEntity()).toList();
    print('Fetched ${objects.length} objects of type $type');
    return objects;
  }

  @override
  Future<ObjectEntity?> getObjectById(String id) async {
    print('Fetching object by ID: $id');
    var doc = await firestore.collection('objects').doc(id).get();
    if (doc.exists) {
      print('Object found: ${doc.data()}');
      return ObjectDTO.fromFirestore(doc).toEntity();
    } else {
      print('No object found with ID: $id');
      return null;
    }
  }

  @override
  Future<void> addObject(ObjectEntity object) async {
    print('Adding object: ${object.attributes}');
    await firestore.collection('objects').doc(object.id).set(ObjectDTO.fromEntity(object).toFirestore());
    print('Object added with ID: ${object.id}');
  }

  @override
  Future<void> addSubObject(String parentObjectId, ObjectEntity subObject) async {
    print('Adding sub-object to parent ID: $parentObjectId');
    var parentDoc = await firestore.collection('objects').doc(parentObjectId).get();
    if (parentDoc.exists) {
      var subObjectsList = List<Map<String, dynamic>>.from(parentDoc.data()?['subObjects'] ?? []);
      subObjectsList.add(ObjectDTO.fromEntity(subObject).toFirestore());
      await firestore.collection('objects').doc(parentObjectId).update({'subObjects': subObjectsList});
      print('Sub-object added under parent ID $parentObjectId');
    } else {
      print('Parent object not found with ID $parentObjectId');
      throw Exception("Parent object not found");
    }
  }

  @override
  Future<void> updateObject(ObjectEntity object) async {
    print('Updating object ID: ${object.id}');
    await firestore.collection('objects').doc(object.id).update(ObjectDTO.fromEntity(object).toFirestore());
    print('Object updated with ID: ${object.id}');
  }

  @override
  Future<void> deleteObject(String objectId) async {
    print('Deleting object ID: $objectId');
    await firestore.collection('objects').doc(objectId).delete();
    print('Object deleted with ID: $objectId');
  }

  @override
  Future<void> assignRelation(String objectId, String relatedObjectId, String relationType) async {
    print('Assigning relation of type $relationType between $objectId and $relatedObjectId');
    await firestore.collection('objects').doc(objectId).update({
      'relations': FieldValue.arrayUnion([{'relatedObjectId': relatedObjectId, 'relationType': relationType}])
    });
    print('Relation assigned between $objectId and $relatedObjectId of type $relationType');
  }
}