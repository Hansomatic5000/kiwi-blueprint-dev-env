import 'package:human_id/data/repositories/model.dart';  // Importiere das Modell hier

class ScheduleRepository {
  final List<ObjectEntity> _objects = [
    ObjectEntity(id: '1', name: 'Objekt 1', subObjects: []),
    ObjectEntity(id: '2', name: 'Objekt 2', subObjects: []),
    ObjectEntity(id: '3', name: 'Objekt 3', subObjects: []),
    ObjectEntity(id: '4', name: 'Objekt 4', subObjects: []),
    ObjectEntity(id: '5', name: 'Objekt 5', subObjects: []),
  ];

  final List<Shift> _shifts = [
    Shift(
      id: '1',
      objectId: '1',
      startTime: DateTime.now().subtract(const Duration(hours: 8)),
      endTime: DateTime.now(),
      employeeIds: ['1', '2', '3', '4', '5', '6', '7'],
    ),
    Shift(
      id: '2',
      objectId: '1',
      startTime: DateTime.now(),
      endTime: DateTime.now().add(const Duration(hours: 8)),
      employeeIds: ['1', '2', '3'],
    ),
    Shift(
      id: '3',
      objectId: '1',
      startTime: DateTime.now().add(const Duration(hours: 8)),
      endTime: DateTime.now().add(const Duration(hours: 16)),
      employeeIds: ['1', '2', '4'],
    ),
    // Dummy-Daten für andere Objekte und Schichten
  ];

  final List<Employee> _employees = [
    Employee(id: '1', name: 'Mitarbeiter 1'),
    Employee(id: '2', name: 'Mitarbeiter 2'),
    Employee(id: '3', name: 'Mitarbeiter 3'),
    Employee(id: '4', name: 'Mitarbeiter 4'),
    Employee(id: '5', name: 'Mitarbeiter 5'),
    Employee(id: '6', name: 'Mitarbeiter 6'),
    Employee(id: '7', name: 'Mitarbeiter 7'),
  ];

  // Public getter for shifts
  List<Shift> get shifts => _shifts;

  Future<List<ObjectEntity>> loadObjects() async {
    return _objects;
  }

  Future<List<Shift>> loadShiftsForObject(String objectId) async {
    final shiftsForObject = _shifts.where((shift) {
      print('Vergleich von objectId: $objectId mit shift.objectId: ${shift.objectId}');
      return shift.objectId == objectId;
    }).toList();

    print('Lade Schichten für Objekt $objectId: ${shiftsForObject.length}');
    for (var shift in shiftsForObject) {
      print('Geladene Schicht: ${shift.startTime} - ${shift.endTime} für Objekt ${shift.objectId}');
    }
    print('Schichtliste nach Hinzufügen: ${_shifts.map((s) => 'ObjectId: ${s.objectId}, Start: ${s.startTime}').toList()}');

    return shiftsForObject;
  }

  Future<List<Employee>> loadEmployees() async {
    return _employees;
  }

  Future<void> addShift(Shift shift) async {
    print('Vor dem Hinzufügen: ${_shifts.length} Schichten');
    _shifts.add(shift);
    print('Nach dem Hinzufügen: ${_shifts.length} Schichten');
    for (var s in _shifts) {
      print('Schicht in Liste: Objekt ${s.objectId}, Startzeit: ${s.startTime}');
    }
  }

  Future<void> updateShift(Shift shift) async {
    final index = _shifts.indexWhere((s) => s.id == shift.id);
    if (index != -1) {
      _shifts[index] = shift;
    }
  }

  Future<void> deleteShift(String shiftId) async {
    _shifts.removeWhere((shift) => shift.id == shiftId);
  }

  Future<void> assignEmployee(String shiftId, String employeeId) async {
    final index = _shifts.indexWhere((s) => s.id == shiftId);
    if (index != -1) {
      _shifts[index].employeeIds.add(employeeId);
    }
  }
}
