//lib/features/schedule/data/schedule_repository_impl.dart
import 'package:human_id/core/data/object_repository.dart';
import 'package:human_id/core/domain/object.dart';
import 'package:human_id/core/domain/relation.dart' as relation;
import 'package:collection/collection.dart';

class ScheduleRepositoryImpl implements ObjectRepository<ObjectEntity> {
  final List<ObjectEntity> _objects = [
    ObjectEntity(
      id: '1',
      type: 'Building',
      attributes: {'name': 'Rathaus'},
      subObjects: [
        ObjectEntity(
          id: '1-1',
          type: 'Shift',
          attributes: {'name': 'Pforte Schicht'},
          subObjects: [
            ObjectEntity(
              id: 'E1',
              type: 'Employee',
              attributes: {'name': 'Kalle'},
            ),
            ObjectEntity(
              id: 'E2',
              type: 'Employee',
              attributes: {'name': 'Youssuf'},
            ),
          ],
        ),
        ObjectEntity(
          id: '1-2',
          type: 'Shift',
          attributes: {'name': 'Hintereingang Schicht'},
          subObjects: [
            ObjectEntity(
              id: 'E3',
              type: 'Employee',
              attributes: {'name': 'Pikachu'},
            ),
          ],
        ),
      ],
    ),
    ObjectEntity(
      id: '2',
      type: 'Building',
      attributes: {'name': 'Krankenhaus'},
      subObjects: [
        ObjectEntity(
          id: '2-1',
          type: 'Shift',
          attributes: {'name': 'Notaufnahme Schicht'},
          subObjects: [],
        ),
      ],
    ),
  ];

  @override
  Future<List<ObjectEntity>> getObjectsByType(String type) async {
    return _objects.where((obj) => obj.type == type).toList();
  }

  @override
  Future<ObjectEntity?> getObjectById(String id) async {
    return _objects.firstWhereOrNull((obj) => obj.id == id);
  }

  @override
  Future<void> addObject(ObjectEntity object) async {
    _objects.add(object);
  }

  @override
  Future<void> addSubObject(String parentObjectId, ObjectEntity subObject) async {
    final parent = await getObjectById(parentObjectId);
    if (parent != null) {
      parent.subObjects.add(subObject);
    } else {
      throw Exception('Parent object not found');
    }
  }

  @override
  Future<void> updateObject(ObjectEntity object) async {
    final index = _objects.indexWhere((obj) => obj.id == object.id);
    if (index != -1) {
      _objects[index] = object;
    } else {
      throw Exception('Object not found');
    }
  }

  @override
  Future<void> deleteObject(String objectId) async {
    _objects.removeWhere((obj) => obj.id == objectId);
  }

  @override
  Future<void> assignRelation(String objectId, String relatedObjectId, String relationType) async {
    final object = await getObjectById(objectId);
    if (object != null) {
      object.relations.add(relation.ObjectRelation(relatedObjectId: relatedObjectId, relationType: relationType));
    } else {
      throw Exception('Object not found');
    }
  }
}
