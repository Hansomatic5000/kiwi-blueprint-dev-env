import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/core/data/repositories/object_repository_impl.dart';
import 'package:human_id/features/schedule/data/schedule_repository.dart';
import 'package:human_id/features/schedule/data/schedule_dto.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/infrastructure/data_transfer_objects/object_dto.dart';

class ScheduleRepositoryImpl extends ObjectRepositoryImpl implements ScheduleRepository {
  ScheduleRepositoryImpl(FirebaseFirestore firestore) : super(firestore);

  @override
  Future<List<ObjectEntity>> getShiftsByObject(String objectId) async {
    try {
      var startTime = DateTime.now();
      var snapshot = await firestore.collection('shifts').where('objectRef', isEqualTo: firestore.doc('objects/$objectId')).get();
      var shifts = snapshot.docs.map((doc) {
        var data = doc.data() as Map<String, dynamic>;
        DateTime shiftStartTime = (data['startTime'] as Timestamp).toDate();
        DateTime shiftEndTime = (data['endTime'] as Timestamp).toDate();
        print('Shift ID: ${doc.id} - Name: ${data['name']} - Start Time: $shiftStartTime - End Time: $shiftEndTime');
        return ObjectEntity(
          id: doc.id,
          type: 'Shift',
          attributes: {
            'name': data['name'],
            'startTime': shiftStartTime,
            'endTime': shiftEndTime,
          },
          subObjects: [],
          relations: [],
        );
      }).toList();
      var duration = DateTime.now().difference(startTime);
      print('Loaded ${shifts.length} shifts for object ID: $objectId in ${duration.inMilliseconds}ms');
      return shifts;
    } catch (e) {
      print('Error loading shifts for object ID: $objectId - $e');
      rethrow;  // Re-throw the error after logging it
    }
  }

  @override
  Future<List<ObjectEntity>> getAllObjects() async {
    try {
      var startTime = DateTime.now();
      var snapshot = await firestore.collection('objects').get();
      var objects = snapshot.docs.map((doc) {
        var data = doc.data() as Map<String, dynamic>? ?? {};
        print('Object ID: ${doc.id} - Name: ${data['name']}');
        // Hier wird der Name korrekt in attributes gespeichert
        return ObjectEntity(
          id: doc.id,
          type: data['type'] ?? 'unknown',
          attributes: {
            'name': data['name'] ?? 'Unbenannt',  // Setze den Namen hier
          },
          subObjects: [],
        );
      }).toList();
      var duration = DateTime.now().difference(startTime);
      print('Loaded ${objects.length} objects in ${duration.inMilliseconds}ms');
      return objects;
    } catch (e) {
      print('Error loading objects: $e');
      rethrow;
    }
  }

  @override
  Future<List<ObjectEntity>> getEmployeesByShift(String shiftId) async {
    print('Fetching employees for shift ID: $shiftId');
    var snapshot = await firestore.collection('employees')
        .where('shifts', arrayContains: firestore.doc('shifts/$shiftId'))
        .get();

    print('Employees data loaded: ${snapshot.docs.length} documents found');
    var employees = snapshot.docs.map((doc) {
      var data = doc.data();
      print('Processing employee document: $data');
      return ScheduleDTO.fromFirestore(doc).toEntity();
    }).toList();
    return employees;
  }

  @override
  Future<void> addShift(ObjectEntity shift) async {
    var scheduleDTO = ScheduleDTO(
        objectDTO: ObjectDTO.fromEntity(shift),
        startTime: shift.attributes['startTime'] as Timestamp?,
        endTime: shift.attributes['endTime'] as Timestamp?
    );
    await firestore.collection('shifts').doc(shift.id).set(scheduleDTO.toFirestore());
    print('Shift added: ${shift.id} with details: ${scheduleDTO.toFirestore()}');
  }

  @override
  Future<void> updateShift(ObjectEntity shift) async {
    var scheduleDTO = ScheduleDTO(
        objectDTO: ObjectDTO.fromEntity(shift),
        startTime: shift.attributes['startTime'] as Timestamp?,
        endTime: shift.attributes['endTime'] as Timestamp?
    );
    await firestore.collection('shifts').doc(shift.id).update(scheduleDTO.toFirestore());
    print('Shift updated: ${shift.id} with details: ${scheduleDTO.toFirestore()}');
  }

  @override
  Future<void> deleteShift(String shiftId) async {
    await firestore.collection('shifts').doc(shiftId).delete();
    print('Shift deleted: $shiftId');
  }

  @override
  Future<void> assignEmployee(String shiftId, String employeeId) async {
    var employeeRef = firestore.collection('employees').doc(employeeId);
    var employeeSnapshot = await employeeRef.get();
    if (employeeSnapshot.exists) {
      List<dynamic> shifts = List.from(employeeSnapshot.data()?['shifts'] ?? []);
      if (!shifts.contains(firestore.doc('shifts/$shiftId'))) {
        shifts.add(firestore.doc('shifts/$shiftId'));
        await employeeRef.update({'shifts': shifts});
        print('Employee assigned: $employeeId to shift: $shiftId');
      }
    }
  }
}