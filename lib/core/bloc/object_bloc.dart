import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'object_event.dart';
import 'object_state.dart';

class ObjectBloc extends Bloc<ObjectEvent, ObjectState> {
  final ObjectRepository repository;

  ObjectBloc({required this.repository}) : super(ObjectsLoading()) {
    on<LoadObjectsEvent>((event, emit) async {
      emit(ObjectsLoading());
      try {
        final objects = await repository.getObjectsByType(event.objectType);
        emit(ObjectsLoaded(objects));
      } catch (error) {
        emit(ObjectOperationFailure(error.toString()));
      }
    });

    on<AddObjectEvent>((event, emit) async {
      try {
        await repository.addObject(event.object);
        // Laden Sie alle Objekte erneut, um die Liste zu aktualisieren
        final objects = await repository.getObjectsByType(event.object.type);
        emit(ObjectsLoaded(objects));
      } catch (error) {
        emit(ObjectOperationFailure(error.toString()));
      }
    });

    on<AddSubObjectEvent>((event, emit) async {
      try {
        await repository.addSubObject(event.parentObjectId, event.subObject);
        final objects = await repository.getObjectsByType(event.subObject.type);
        emit(ObjectsLoaded(objects));
      } catch (error) {
        emit(ObjectOperationFailure(error.toString()));
      }
    });
  }
}