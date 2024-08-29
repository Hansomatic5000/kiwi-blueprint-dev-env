import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/presentation/bloc/schedule_bloc.dart';
import 'package:human_id/data/repositories/model.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  _ScheduleScreenState createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  @override
  void initState() {
    super.initState();
    // Lädt die Objekte beim Start der Seite
    BlocProvider.of<ScheduleBloc>(context).add(LoadObjectsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Objektverwaltung')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: BlocConsumer<ScheduleBloc, ScheduleState>(
          listener: (context, state) {
            if (state is ScheduleError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Fehler: ${state.error}')),
              );
            }
          },
          builder: (context, state) {
            if (state is ScheduleLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ScheduleObjectsLoaded) {
              return ListView.builder(
                itemCount: state.objects.length,
                itemBuilder: (context, index) {
                  final object = state.objects[index];

                  return ExpansionTile(
                    title: Text(object.name),
                    subtitle: Text('ID: ${object.id}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.add_business),
                          onPressed: () => _addSubObject(context, object.id),
                          tooltip: 'Teilprojekt hinzufügen',
                        ),
                        IconButton(
                          icon: const Icon(Icons.access_time),
                          onPressed: () => _addShift(context, object.id),
                          tooltip: 'Schicht hinzufügen',
                        ),
                        IconButton(
                          icon: const Icon(Icons.person_add),
                          onPressed: () => _assignEmployee(context, object.id),
                          tooltip: 'Mitarbeiter hinzufügen',
                        ),
                        const Icon(Icons.expand_more),
                      ],
                    ),
                    children: object.subObjects.map((subObject) {
                      return Container(
                        color: Colors.grey[900], // Grey 900 Hintergrund wichtig
                        child: ExpansionTile(
                          title: Text(subObject.name),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.access_time),
                                onPressed: () => _addShift(context, subObject.id),
                                tooltip: 'Schicht hinzufügen',
                              ),
                              IconButton(
                                icon: const Icon(Icons.person_add),
                                onPressed: () => _assignEmployee(context, subObject.id),
                                tooltip: 'Mitarbeiter hinzufügen',
                              ),
                              const Icon(Icons.expand_more),
                            ],
                          ),
                          children: subObject.shifts.map((shift) {
                            final employeeNames = shift.employeeIds.map((employeeId) {
                              final employee = BlocProvider.of<ScheduleBloc>(context)
                                  .repository
                                  .employees
                                  .firstWhere((emp) => emp.id == employeeId, orElse: () => Employee(id: 'unknown', name: 'Unbekannt'));
                              return employee.name;
                            }).join(', ');

                            return ListTile(
                              title: Text(
                                'Schicht von ${shift.startTime.hour}:${shift.startTime.minute} bis ${shift.endTime.hour}:${shift.endTime.minute}',
                              ),
                              subtitle: Text('Mitarbeiter: $employeeNames'),
                            );
                          }).toList(),
                        ),
                      );
                    }).toList(),
                  );
                },
              );
            } else {
              return const Center(child: Text('Keine Daten verfügbar.'));
            }
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createNewObject,
        child: const Icon(Icons.add),
        tooltip: 'Neues Objekt hinzufügen',
      ),
    );
  }

  Future<void> _createNewObject() async {
    print('Creating new object'); // Debugging
    final TextEditingController _nameController = TextEditingController();

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Neues Objekt hinzufügen'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const Text('Geben Sie den Namen des neuen Objekts ein:'),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: 'Objektname',
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Abbrechen'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Hinzufügen'),
              onPressed: () {
                if (_nameController.text.isNotEmpty) {
                  final newObject = ObjectEntity(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: _nameController.text,
                  );
                  BlocProvider.of<ScheduleBloc>(context).add(AddObjectEvent(newObject));
                  Navigator.of(context).pop(); // Dialog schließen
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _addSubObject(BuildContext context, String objectId) async {
    print('Adding subObject to objectId: $objectId'); // Debugging
    final TextEditingController _nameController = TextEditingController();

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Teilobjekt hinzufügen'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const Text('Geben Sie den Namen des Teilobjekts ein:'),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: 'Teilobjektname',
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Abbrechen'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Hinzufügen'),
              onPressed: () {
                if (_nameController.text.isNotEmpty) {
                  final newSubObject = ObjectEntity(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: _nameController.text,
                  );
                  BlocProvider.of<ScheduleBloc>(context).add(AddSubObjectEvent(objectId, newSubObject));
                  Navigator.of(context).pop(); // Dialog schließen
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _addShift(BuildContext context, String subObjectId) async {
    print('Adding shift to subObjectId: $subObjectId'); // Debugging
    TimeOfDay? startTime;
    TimeOfDay? endTime;

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Schicht hinzufügen'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Startzeit'),
                trailing: IconButton(
                  icon: const Icon(Icons.access_time),
                  onPressed: () async {
                    startTime = await showTimePicker(
                      context: context,
                      initialTime: const TimeOfDay(hour: 8, minute: 0),
                    );
                  },
                ),
              ),
              ListTile(
                title: const Text('Endzeit'),
                trailing: IconButton(
                  icon: const Icon(Icons.access_time),
                  onPressed: () async {
                    endTime = await showTimePicker(
                      context: context,
                      initialTime: const TimeOfDay(hour: 16, minute: 0),
                    );
                  },
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Abbrechen'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Hinzufügen'),
              onPressed: () {
                if (startTime != null && endTime != null) {
                  final now = DateTime.now();
                  final startDateTime = DateTime(now.year, now.month, now.day, startTime!.hour, startTime!.minute);
                  final endDateTime = DateTime(now.year, now.month, now.day, endTime!.hour, endTime!.minute);

                  final newShift = Shift(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    objectId: subObjectId,
                    startTime: startDateTime,
                    endTime: endDateTime,
                  );

                  BlocProvider.of<ScheduleBloc>(context).add(AddShiftEvent(newShift));
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _assignEmployee(BuildContext context, String subObjectId) async {
    print('Assigning employee to subObjectId: $subObjectId'); // Debugging
    final List<Employee> employees = await BlocProvider.of<ScheduleBloc>(context).repository.loadEmployees();
    List<String> selectedEmployeeIds = [];

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Mitarbeiter hinzufügen'),
          content: SingleChildScrollView(
            child: Column(
              children: employees.map((employee) {
                return CheckboxListTile(
                  title: Text(employee.name),
                  value: selectedEmployeeIds.contains(employee.id),
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        selectedEmployeeIds.add(employee.id);
                      } else {
                        selectedEmployeeIds.remove(employee.id);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Abbrechen'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Hinzufügen'),
              onPressed: () {
                for (var employeeId in selectedEmployeeIds) {
                  BlocProvider.of<ScheduleBloc>(context).add(AssignEmployeeEvent(subObjectId, employeeId));
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
