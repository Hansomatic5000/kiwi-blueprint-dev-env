import 'package:human_id/data/repositories/model.dart';

class ScheduleRepository {
  final List<ObjectEntity> _objects = [
    ObjectEntity(
      id: '1',
      name: 'Rathaus Wedding',
      subObjects: [
        ObjectEntity(id: '1-1', name: 'Hintereingang', shifts: [
          Shift(
            id: '1',  // Erste Schicht für Teilprojekt 1-1
            objectId: '1-1',
            startTime: DateTime(2024, 8, 29, 06, 00),
            endTime: DateTime(2024, 8, 29, 15, 00),
            employeeIds: ['1', '2'],
          ),
          Shift(
            id: '2',  // Zweite Schicht für Teilprojekt 1-1 (geänderte ID)
            objectId: '1-1',
            startTime: DateTime(2024, 8, 29, 15, 00),
            endTime: DateTime(2024, 8, 29, 23, 00),
            employeeIds: ['4', '6'],
          ),
        ]),
        ObjectEntity(id: '1-2', name: 'Pforte', shifts: [
          Shift(
            id: '3',
            objectId: '1-2',
            startTime: DateTime(2024, 8, 29, 11, 00),
            endTime: DateTime(2024, 8, 29, 21, 00),
            employeeIds: ['3'],
          ),
        ]),
      ],
    ),
    ObjectEntity(
      id: '2',
      name: 'Objekt 2',
      subObjects: [
        ObjectEntity(id: '2-1', name: 'Teilprojekt 2-1'),
        ObjectEntity(id: '2-2', name: 'Teilprojekt 2-2'),
      ],
    ),
    ObjectEntity(
      id: '3',
      name: 'Objekt 3',
      subObjects: [
        ObjectEntity(id: '3-1', name: 'Teilprojekt 3-1'),
        ObjectEntity(id: '3-2', name: 'Teilprojekt 3-2'),
        ObjectEntity(id: '3-3', name: 'Teilprojekt 3-3'),
      ],
    ),
    ObjectEntity(
      id: '4',
      name: 'Objekt 4',
      subObjects: [
        ObjectEntity(id: '4-1', name: 'Teilprojekt 4-1'),
      ],
    ),
    ObjectEntity(
      id: '5',
      name: 'Objekt 5',
      subObjects: [
        ObjectEntity(id: '5-1', name: 'Teilprojekt 5-1'),
        ObjectEntity(id: '5-2', name: 'Teilprojekt 5-2'),
      ],
    ),
  ];

  final List<Employee> _employees = [
    Employee(id: '1', name: 'Kalle'),
    Employee(id: '2', name: 'Youssuf'),
    Employee(id: '3', name: 'Pikachu'),
    Employee(id: '4', name: 'Mitarbeiter 4'),
    Employee(id: '6', name: 'Mitarbeiter 6'),
  ];

  List<ObjectEntity> get objects => _objects;
  List<Employee> get employees => _employees;

  Future<List<ObjectEntity>> loadObjects() async {
    print('Loading objects from repository'); // Debugging
    return _objects;
  }

  Future<List<Employee>> loadEmployees() async {
    print('Loading employees from repository'); // Debugging
    return _employees;
  }

  Future<void> addShift(Shift shift) async {
    print('Adding shift: $shift'); // Debugging
    final object = _objects.expand((obj) => obj.subObjects).firstWhere((subObj) => subObj.id == shift.objectId);
    object.shifts.add(shift);
    print('Shift added, current shifts: ${object.shifts}'); // Debugging
  }

  Future<void> updateShift(Shift shift) async {
    print('Updating shift: $shift'); // Debugging
    final object = _objects.expand((obj) => obj.subObjects).firstWhere((subObj) => subObj.id == shift.objectId);
    final index = object.shifts.indexWhere((s) => s.id == shift.id);
    if (index != -1) {
      object.shifts[index] = shift;
      print('Shift updated, current shifts: ${object.shifts}'); // Debugging
    }
  }

  Future<void> deleteShift(String shiftId) async {
    print('Deleting shift with ID: $shiftId'); // Debugging
    final object = _objects
        .expand((obj) => obj.subObjects)
        .firstWhere((subObj) => subObj.shifts.any((shift) => shift.id == shiftId));
    object.shifts.removeWhere((shift) => shift.id == shiftId);
    print('Shift deleted, current shifts: ${object.shifts}'); // Debugging
  }

  Future<void> assignEmployee(String shiftId, String employeeId) async {
    print('Assigning employee $employeeId to shift $shiftId'); // Debugging
    final object = _objects
        .expand((obj) => obj.subObjects)
        .firstWhere((subObj) => subObj.shifts.any((shift) => shift.id == shiftId));
    final shift = object.shifts.firstWhere((shift) => shift.id == shiftId);
    shift.employeeIds.add(employeeId);
    print('Employee assigned, current shift: $shift'); // Debugging
  }

  Future<void> addObject(ObjectEntity object) async {
    print('Adding object: $object'); // Debugging
    _objects.add(object);
    print('Object added, current objects: $_objects'); // Debugging
  }

  Future<void> addSubObject(String parentObjectId, ObjectEntity subObject) async {
    print('Adding subObject: $subObject to parentObject: $parentObjectId'); // Debugging
    final parentObject = _objects.firstWhere((object) => object.id == parentObjectId);
    parentObject.subObjects.add(subObject);
    print('SubObject added, current subObjects: ${parentObject.subObjects}'); // Debugging
  }
}
