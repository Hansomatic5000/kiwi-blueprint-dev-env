//lib/core/presentation/bloc/object_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/core/domain/object.dart';
import 'package:human_id/core/data/object_repository.dart';
import 'package:human_id/core/presentation/bloc/object_event.dart';
import 'package:human_id/core/presentation/bloc/object_state.dart';

class ObjectBloc<T extends ObjectEntity> extends Bloc<ObjectEvent<T>, ObjectState<T>> {
  final ObjectRepository<T> repository;

  ObjectBloc({required this.repository}) : super(ObjectsLoading<T>()) {
    on<LoadObjectsEvent<T>>((event, emit) async {
      print('ObjectBloc: LoadObjectsEvent received for type: ${event.objectType}'); // Debugging
      emit(ObjectsLoading<T>());
      try {
        final objects = await repository.getObjectsByType(event.objectType);
        emit(ObjectsLoaded<T>(objects));
        print('ObjectBloc: ObjectsLoaded state emitted with ${objects.length} objects'); // Debugging
      } catch (error) {
        print('ObjectBloc: Error occurred while loading objects: $error'); // Debugging
        emit(ObjectOperationFailure<T>(error.toString()));
      }
    });

    on<AddObjectEvent<T>>((event, emit) async {
      print('ObjectBloc: AddObjectEvent received for object: ${event.object}'); // Debugging
      try {
        await repository.addObject(event.object);
        final objects = await repository.getObjectsByType(event.object.type);
        emit(ObjectsLoaded<T>(objects));
        print('ObjectBloc: Object added and ObjectsLoaded state emitted'); // Debugging
      } catch (error) {
        print('ObjectBloc: Error occurred while adding object: $error'); // Debugging
        emit(ObjectOperationFailure<T>(error.toString()));
      }
    });

    on<AddSubObjectEvent<T>>((event, emit) async {
      print('ObjectBloc: AddSubObjectEvent received for parent object ID: ${event.parentObjectId}'); // Debugging
      try {
        await repository.addSubObject(event.parentObjectId, event.subObject);
        final objects = await repository.getObjectsByType(event.subObject.type);
        emit(ObjectsLoaded<T>(objects));
        print('ObjectBloc: Sub-object added and ObjectsLoaded state emitted'); // Debugging
      } catch (error) {
        print('ObjectBloc: Error occurred while adding sub-object: $error'); // Debugging
        emit(ObjectOperationFailure<T>(error.toString()));
      }
    });
  }
}
