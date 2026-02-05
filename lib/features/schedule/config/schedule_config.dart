// lib/features/schedule/config/schedule_config.dart

import 'package:human_id/core/config/object_config.dart';
import 'package:human_id/core/domain/models/attribute.dart';
import 'package:human_id/core/domain/models/relation.dart';

final scheduleAttributes = [
  ObjectAttribute(name: 'date', dataType: 'DateTime', isRequired: true),
  ObjectAttribute(name: 'startTime', dataType: 'TimeOfDay', isRequired: true),
  ObjectAttribute(name: 'endTime', dataType: 'TimeOfDay', isRequired: true),
  ObjectAttribute(name: 'assignedEmployee', dataType: 'String', isRequired: true),
];

final scheduleEntityConfig = ObjectConfig(
  type: 'Schedule',
  attributes: scheduleAttributes,
  relations: [],
  rules: [],
);

final scheduleRelations = [
  ObjectRelation(relatedObjectId: 'employeeId', relationType: 'assignedTo'),
];
