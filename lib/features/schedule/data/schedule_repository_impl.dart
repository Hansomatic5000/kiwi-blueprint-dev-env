// lib/features/schedule/data/schedule_repository_impl.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/core/data/repositories/object_repository_impl.dart';
import 'package:human_id/features/schedule/data/schedule_repository.dart';
import 'package:human_id/infrastructure/data_transfer_objects/object_dto.dart';
import 'package:human_id/core/domain/models/object.dart';

class ScheduleRepositoryImpl extends ObjectRepositoryImpl implements ScheduleRepository {
  ScheduleRepositoryImpl(FirebaseFirestore firestore) : super(firestore);

  @override
  Future<List<ObjectEntity>> getShiftsByObject(String objectId) async {
    var snapshot = await firestore.collection('shifts').where('objectRef', isEqualTo: firestore.doc('objects/$objectId')).get();
    return snapshot.docs.map((doc) => ObjectDTO.fromFirestore(doc).toEntity()).toList();
  }

  @override
  Future<List<ObjectEntity>> getEmployeesByShift(String shiftId) async {
    var snapshot = await firestore.collection('employees').where('shifts', arrayContains: firestore.doc('shifts/$shiftId')).get();
    return snapshot.docs.map((doc) => ObjectDTO.fromFirestore(doc).toEntity()).toList();
  }

  @override
  Future<void> addShift(ObjectEntity shift) async {
    await firestore.collection('shifts').doc(shift.id).set(ObjectDTO.fromEntity(shift).toFirestore());
  }

  @override
  Future<void> updateShift(ObjectEntity shift) async {
    await firestore.collection('shifts').doc(shift.id).update(ObjectDTO.fromEntity(shift).toFirestore());
  }

  @override
  Future<void> deleteShift(String shiftId) async {
    await firestore.collection('shifts').doc(shiftId).delete();
  }

  @override
  Future<void> assignEmployee(String shiftId, String employeeId) async {
    var employeeRef = firestore.collection('employees').doc(employeeId);
    var employeeSnapshot = await employeeRef.get();
    if (employeeSnapshot.exists) {
      List<dynamic> shifts = List.from(employeeSnapshot.data()?['shifts'] ?? []);
      if (!shifts.contains(firestore.doc('shifts/$shiftId'))) {
        shifts.add(firestore.doc('shifts/$shiftId'));
        employeeRef.update({'shifts': shifts});
      }
    }
  }
}