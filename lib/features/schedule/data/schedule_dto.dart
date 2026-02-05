import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/infrastructure/data_transfer_objects/object_dto.dart';

class ScheduleDTO {
  final ObjectDTO objectDTO;
  final Timestamp? startTime;
  final Timestamp? endTime;

  ScheduleDTO({
    required this.objectDTO,
    this.startTime,
    this.endTime,
  });

  factory ScheduleDTO.fromFirestore(DocumentSnapshot doc) {
    var data = doc.data() as Map<String, dynamic>? ?? {};
    print('Document data: $data');
    return ScheduleDTO(
      objectDTO: ObjectDTO.fromFirestore(doc),
      startTime: data['startTime'] as Timestamp?,
      endTime: data['endTime'] as Timestamp?,
    );
  }

  Map<String, dynamic> toFirestore() {
    var baseMap = objectDTO.toFirestore();
    baseMap.addAll({
      'startTime': startTime,
      'endTime': endTime,
    });
    print('Converting ScheduleDTO to Firestore format: $baseMap');
    return baseMap;
  }

  ObjectEntity toEntity() {
    var baseEntity = objectDTO.toEntity();
    var extendedAttributes = Map<String, dynamic>.from(baseEntity.attributes)
      ..addAll({
        'startTime': startTime?.toDate(), // Konvertiere Timestamp in DateTime
        'endTime': endTime?.toDate() // Konvertiere Timestamp in DateTime
      });
    return ObjectEntity(
      id: baseEntity.id,
      type: baseEntity.type,
      attributes: extendedAttributes,
      subObjects: baseEntity.subObjects,
      relations: baseEntity.relations,
    );
  }
}
