//lib/core/presentation/bloc/object_state.dart

import 'package:equatable/equatable.dart';

abstract class ObjectState<T> extends Equatable {
  @override
  List<Object?> get props => [];
}

class ObjectsLoading<T> extends ObjectState<T> {}

class ObjectsLoaded<T> extends ObjectState<T> {
  final List<T> objects;

  ObjectsLoaded(this.objects);

  @override
  List<Object?> get props => [objects];
}

class ObjectOperationFailure<T> extends ObjectState<T> {
  final String error;

  ObjectOperationFailure(this.error);

  @override
  List<Object?> get props => [error];
}
