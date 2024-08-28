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

class LoadShiftsForObjectEvent extends ScheduleEvent {
  final String objectId;

  LoadShiftsForObjectEvent(this.objectId);

  @override
  List<Object?> get props => [objectId];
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
      emit(ScheduleLoading());
      try {
        final objects = await repository.loadObjects();
        print('LoadObjectsEvent: Geladene Objekte: $objects');
        emit(ScheduleObjectsLoaded(objects));
      } catch (e) {
        print('LoadObjectsEvent Fehler: $e');
        emit(ScheduleError(e.toString()));
      }
    });

    on<LoadShiftsForObjectEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        final shifts = await repository.loadShiftsForObject(event.objectId);
        print('Geladene Schichten für Objekt ${event.objectId}: ${shifts.length}');
        shifts.forEach((shift) {
          print('Schicht: ${shift.id}, ObjectId: ${shift.objectId}');
        });
        emit(ScheduleLoaded(shifts));
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });

    on<AddShiftEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        await repository.addShift(event.shift);
        final shifts = await repository.loadShiftsForObject(event.shift.objectId);
        print('Nach dem Hinzufügen geladen: ${shifts.length} Schichten');
        emit(ScheduleLoaded(shifts));
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });

    on<UpdateShiftEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        print('UpdateShiftEvent: Schicht wird aktualisiert: ${event.shift}');
        await repository.updateShift(event.shift);
        final shifts = await repository.loadShiftsForObject(event.shift.objectId);
        print('UpdateShiftEvent: Aktualisierte Schichten für Objekt ${event.shift.objectId}: $shifts');
        emit(ScheduleLoaded(shifts));
      } catch (e) {
        emit(ScheduleError(e.toString()));
      }
    });

    on<DeleteShiftEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        print('DeleteShiftEvent: Schicht wird gelöscht: ${event.shiftId}');
        // Finde die Schicht anhand der shiftId und bestimme die objectId
        final shift = repository.shifts.firstWhere((shift) => shift.id == event.shiftId);
        await repository.deleteShift(event.shiftId);
        final shifts = await repository.loadShiftsForObject(shift.objectId);
        print('DeleteShiftEvent: Aktualisierte Schichten für Objekt ${shift.objectId}: $shifts');
        emit(ScheduleLoaded(shifts));
      } catch (e) {
        print('DeleteShiftEvent Fehler: $e');
        emit(ScheduleError(e.toString()));
      }
    });

    on<AssignEmployeeEvent>((event, emit) async {
      emit(ScheduleLoading());
      try {
        print('AssignEmployeeEvent: Mitarbeiter ${event.employeeId} wird Schicht ${event.shiftId} zugewiesen');
        final shift = repository.shifts.firstWhere((shift) => shift.id == event.shiftId);
        await repository.assignEmployee(event.shiftId, event.employeeId);
        final shifts = await repository.loadShiftsForObject(shift.objectId);
        print('AssignEmployeeEvent: Aktualisierte Schichten nach Zuweisung für Objekt ${shift.objectId}: $shifts');
        emit(ScheduleLoaded(shifts));
      } catch (e) {
        print('AssignEmployeeEvent Fehler: $e');
        emit(ScheduleError(e.toString()));
      }
    });
  }
}
