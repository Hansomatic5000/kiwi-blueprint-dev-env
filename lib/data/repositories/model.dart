class ObjectEntity {
  final String id;
  final String name;

  ObjectEntity({required this.id, required this.name});
}

class Shift {
  final String id;
  final String objectId;
  final DateTime startTime;
  final DateTime endTime;
  final List<String> employeeIds; // List of employee IDs assigned to this shift

  Shift({
    required this.id,
    required this.objectId,
    required this.startTime,
    required this.endTime,
    this.employeeIds = const [],
  });

  @override
  String toString() {
    return 'Shift(id: $id, objectId: $objectId, startTime: $startTime, endTime: $endTime, employeeIds: $employeeIds)';
  }
}

class Employee {
  final String id;
  final String name;

  Employee({required this.id, required this.name});

  @override
  String toString() {
    return 'Employee(id: $id, name: $name)';
  }
}
