import 'package:human_id/core/domain/models/relation.dart';

class ScheduleRelation {
  final ObjectRelation baseRelation;
  final DateTime startTime;
  final DateTime endTime;

  ScheduleRelation({
    required this.baseRelation,
    required this.startTime,
    required this.endTime,
  });

  factory ScheduleRelation.fromMap(Map<String, dynamic> map) {
    return ScheduleRelation(
      baseRelation: ObjectRelation.fromMap(map),
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
    );
  }

  Map<String, dynamic> toMap() {
    var baseMap = baseRelation.toMap();
    baseMap.addAll({
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
    });
    return baseMap;
  }
}
