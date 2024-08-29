import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:human_id/data/repositories/schedule_repository.dart';
import 'package:human_id/data/repositories/model.dart';  // Importiere das Modell hier

// Events
abstract class ScheduleEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadObjectsEvent extends ScheduleEvent {}

class LoadShiftsForSubObjectEvent extends ScheduleEvent {
  final String subObjectId;

  LoadShiftsForSubObjectEvent(this.subObjectId);

  @override
  List<Object?> get props => [subObjectId];
}

class LoadEmployeesEvent extends ScheduleEvent {}

class AddShiftEvent extends ScheduleEvent {
  final Shift shift;

  AddShiftEvent(this.shift);

  @override
  List<Object?> get props => [shift];
}

class UpdateShiftEvent extends ScheduleEvent {
  final Shift shift;

  UpdateShiftEvent(this.shift);

  @override
  List<Object?> get props => [shift];
}

class DeleteShiftEvent extends ScheduleEvent {
  final String shiftId;

  DeleteShiftEvent(this.shiftId);

  @override
  List<Object?> get props => [shiftId];
}

class AssignEmployeeEvent extends ScheduleEvent {
  final String shiftId;
  final String employeeId;

  AssignEmployeeEvent(this.shiftId, this.employeeId);

  @override
  List<Object?> get props => [shiftId, employeeId];
}

class AddObjectEvent extends ScheduleEvent {
  final ObjectEntity object;

  AddObjectEvent(this.object);

  @override
  List<Object?> get props => [object];
}

class AddSubObjectEvent extends ScheduleEvent {
  final String parentObjectId;
  final ObjectEntity subObject;

  AddSubObjectEvent(this.parentObjectId, this.subObject);

  @override
  List<Object?> get props => [parentObjectId, subObject];
}

// States
abstract class ScheduleState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ScheduleInitial extends ScheduleState {}

class ScheduleLoading extends ScheduleState {}

class ScheduleLoaded extends ScheduleState {
  final List<Shift> shifts;

  ScheduleLoaded(this.shifts);

  @override
  List<Object?> get props => [shifts];
}

class ScheduleObjectsLoaded extends ScheduleState {
  final List<ObjectEntity> objects;

  ScheduleObjectsLoaded(this.objects);

  @override
  List<Object?> get props => [objects];
}

class ScheduleEmployeesLoaded extends ScheduleState {
  final List<Employee> employees;

  ScheduleEmployeesLoaded(this.employees);

  @override
  List<Object?> get props => [employees];
}

class ScheduleError extends ScheduleState {
  final String error;

  ScheduleError(this.error);

  @override
  List<Object?> get props => [error];
}

// Bloc
class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  final ScheduleRepository repository;

  ScheduleBloc(this.repository) : super(ScheduleInitial()) {
    on<LoadObjectsEvent>((event, emit) async {
      print('LoadObjectsEvent triggered'); // Debugging
      emit(ScheduleLoading());
      try {
        final objects = await repository.loadObjects();
        print('Objects loaded: $objects'); // Debugging
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        print('Error loading objects: $e'); // Debugging
        emit(ScheduleError(e.toString()));
      }
    });

    on<LoadShiftsForSubObjectEvent>((event, emit) async {
      print('LoadShiftsForSubObjectEvent triggered for subObjectId: ${event.subObjectId}'); // Debugging
      emit(ScheduleLoading());
      try {
        final objects = await repository.loadObjects();
        final subObject = objects
            .expand((object) => object.subObjects)
            .firstWhere((subObj) => subObj.id == event.subObjectId);
        print('Shifts for subObject loaded: ${subObject.shifts}'); // Debugging
        emit(ScheduleLoaded(subObject.shifts));
      } catch (e) {
        print('Error loading shifts: $e'); // Debugging
        emit(ScheduleError(e.toString()));
      }
    });

    on<AddShiftEvent>((event, emit) async {
      print('AddShiftEvent triggered: ${event.shift}'); // Debugging
      emit(ScheduleLoading());
      try {
        await repository.addShift(event.shift);
        final objects = await repository.loadObjects();
        final subObject = objects
            .expand((object) => object.subObjects)
            .firstWhere((subObj) => subObj.id == event.shift.objectId);
        print('Shift added, new list of shifts: ${subObject.shifts}'); // Debugging
        emit(ScheduleLoaded(subObject.shifts));
      } catch (e) {
        print('Error adding shift: $e'); // Debugging
        emit(ScheduleError(e.toString()));
      }
    });

    on<AddObjectEvent>((event, emit) async {
      print('AddObjectEvent triggered: ${event.object}'); // Debugging
      emit(ScheduleLoading());
      try {
        await repository.addObject(event.object);
        final objects = await repository.loadObjects();
        print('Object added, new list of objects: $objects'); // Debugging
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        print('Error adding object: $e'); // Debugging
        emit(ScheduleError(e.toString()));
      }
    });

    on<AddSubObjectEvent>((event, emit) async {
      print('AddSubObjectEvent triggered: ${event.subObject} to parentObjectId: ${event.parentObjectId}'); // Debugging
      emit(ScheduleLoading());
      try {
        await repository.addSubObject(event.parentObjectId, event.subObject);
        final objects = await repository.loadObjects();
        print('SubObject added, new list of objects: $objects'); // Debugging
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        print('Error adding subObject: $e'); // Debugging
        emit(ScheduleError(e.toString()));
      }
    });

    on<UpdateShiftEvent>((event, emit) async {
      print('UpdateShiftEvent triggered: ${event.shift}'); // Debugging
      emit(ScheduleLoading());
      try {
        await repository.updateShift(event.shift);
        final objects = await repository.loadObjects();
        final subObject = objects
            .expand((object) => object.subObjects)
            .firstWhere((subObj) => subObj.id == event.shift.objectId);
        print('Shift updated, new list of shifts: ${subObject.shifts}'); // Debugging
        emit(ScheduleLoaded(subObject.shifts));
      } catch (e) {
        print('Error updating shift: $e'); // Debugging
        emit(ScheduleError(e.toString()));
      }
    });

    on<DeleteShiftEvent>((event, emit) async {
      print('DeleteShiftEvent triggered for shiftId: ${event.shiftId}'); // Debugging
      emit(ScheduleLoading());
      try {
        final objects = await repository.loadObjects();
        final subObject = objects
            .expand((object) => object.subObjects)
            .firstWhere((subObj) => subObj.shifts.any((shift) => shift.id == event.shiftId));
        await repository.deleteShift(event.shiftId);
        print('Shift deleted, new list of shifts: ${subObject.shifts}'); // Debugging
        emit(ScheduleLoaded(subObject.shifts));
      } catch (e) {
        print('Error deleting shift: $e'); // Debugging
        emit(ScheduleError(e.toString()));
      }
    });

    on<AssignEmployeeEvent>((event, emit) async {
      print('AssignEmployeeEvent triggered for shiftId: ${event.shiftId}, employeeId: ${event.employeeId}'); // Debugging
      emit(ScheduleLoading());
      try {
        final objects = await repository.loadObjects();
        final subObject = objects
            .expand((object) => object.subObjects)
            .firstWhere((subObj) => subObj.shifts.any((shift) => shift.id == event.shiftId));
        await repository.assignEmployee(event.shiftId, event.employeeId);
        print('Employee assigned, new list of shifts: ${subObject.shifts}'); // Debugging
        emit(ScheduleLoaded(subObject.shifts));
      } catch (e) {
        print('Error assigning employee: $e'); // Debugging
        emit(ScheduleError(e.toString()));
      }
    });
  }
}
