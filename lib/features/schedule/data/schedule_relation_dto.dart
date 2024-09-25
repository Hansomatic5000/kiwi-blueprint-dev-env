import 'package:cloud_firestore/cloud_firestore.dart';  // Import für Timestamp
import 'package:human_id/core/domain/models/relation.dart';
import 'package:human_id/features/schedule/domain/models/schedule_relation.dart';

class ScheduleRelationDTO {
  final String relatedObjectId;
  final String relationType;
  final Timestamp? specificTime; // Ein spezifisches Feld nur für ScheduleRelation

  ScheduleRelationDTO({
    required this.relatedObjectId,
    required this.relationType,
    this.specificTime,
  });

  factory ScheduleRelationDTO.fromMap(Map<String, dynamic> map) {
    return ScheduleRelationDTO(
      relatedObjectId: map['relatedObjectId'],
      relationType: map['relationType'],
      specificTime: map['specificTime'] != null ? Timestamp.fromMillisecondsSinceEpoch(map['specificTime']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'relatedObjectId': relatedObjectId,
      'relationType': relationType,
      'specificTime': specificTime?.millisecondsSinceEpoch,
    };
  }

  // Methode, um eine Domain-Relation zu erstellen oder zu ergänzen
  ObjectRelation toRelation() {
    return ObjectRelation(
      relatedObjectId: relatedObjectId,
      relationType: relationType,
      // hier können weitere spezifische Logik oder Felder hinzugefügt werden
    );
  }
}