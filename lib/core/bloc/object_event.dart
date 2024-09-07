//lib/core/presentation/bloc/object_event.dart

import 'package:equatable/equatable.dart';
import 'package:human_id/core/domain/models/object.dart';

abstract class ObjectEvent<T extends ObjectEntity> extends Equatable {
  const ObjectEvent();

  @override
  List<Object?> get props => [];
}

class LoadObjectsEvent<T extends ObjectEntity> extends ObjectEvent<T> {
  final String objectType;

  const LoadObjectsEvent({required this.objectType});

  @override
  List<Object?> get props => [objectType];
}

class AddObjectEvent<T extends ObjectEntity> extends ObjectEvent<T> {
  final T object;

  const AddObjectEvent(this.object);

  @override
  List<Object?> get props => [object];
}

class AddSubObjectEvent<T extends ObjectEntity> extends ObjectEvent<T> {
  final String parentObjectId;
  final T subObject;

  const AddSubObjectEvent(this.parentObjectId, this.subObject);

  @override
  List<Object?> get props => [parentObjectId, subObject];
}
