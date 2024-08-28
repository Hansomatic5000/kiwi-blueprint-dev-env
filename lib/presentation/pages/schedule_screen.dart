import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/presentation/bloc/schedule_bloc.dart';
import 'package:intl/intl.dart';
import 'package:human_id/data/repositories/model.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  _ScheduleScreenState createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  DateTime selectedDate = DateTime.now();
  String? selectedObject;
  String selectedShiftStart = '';
  String selectedShiftEnd = '';
  String? selectedEmployee;

  @override
  void initState() {
    super.initState();
    // Lädt die Objekte beim Start der Seite
    BlocProvider.of<ScheduleBloc>(context).add(LoadObjectsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schichtplan')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Datumsauswahl
            Row(
              children: [
                Text(
                  'Arbeitsplan: ${DateFormat('dd.MM.yyyy').format(selectedDate)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _selectDate(context),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Objekt Dropdown
            BlocConsumer<ScheduleBloc, ScheduleState>(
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
                  return DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Objekt'),
                    items: state.objects.map((object) {
                      return DropdownMenuItem(
                        value: object.id,
                        child: Text(object.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedObject = value;
                        if (selectedObject != null) {
                          BlocProvider.of<ScheduleBloc>(context).add(LoadShiftsForObjectEvent(selectedObject!));
                        }
                      });
                    },
                    value: selectedObject,
                  );
                } else {
                  return const Center(child: Text('Keine Daten verfügbar.'));
                }
              },
            ),

            const SizedBox(height: 16),

            // Schicht hinzufügen, Mitarbeiter hinzufügen, Weitere Schicht hinzufügen
            Row(
              children: [
                ElevatedButton(
                  onPressed: selectedObject != null ? () => _selectShiftTime(context) : null,
                  child: const Text('Schicht hinzufügen'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: selectedObject != null ? () => _selectEmployee(context) : null,
                  child: const Text('Mitarbeiter hinzufügen'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: selectedObject != null &&
                  selectedShiftStart.isNotEmpty &&
                  selectedEmployee != null
                  ? () => _addMoreShift(context)
                  : null,
              child: const Text('Weitere Schicht hinzufügen'),
            ),

            const SizedBox(height: 16),

            // Bestätigen Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedObject != null &&
                    selectedShiftStart.isNotEmpty &&
                    selectedEmployee != null
                    ? () => _confirmSchedule(context)
                    : null,
                child: const Text('Bestätigen'),
              ),
            ),

            const SizedBox(height: 24),

            // Auflistung der Schichten
            Expanded(
              child: BlocBuilder<ScheduleBloc, ScheduleState>(
                builder: (context, state) {
                  print('Current State: $state');
                  if (state is ScheduleLoading) {
                    print('Loading...');
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is ScheduleLoaded) {
                    print('ScheduleLoaded with shifts: ${state.shifts}');
                    final shifts = state.shifts;
                    if (shifts.isEmpty) {
                      return const Center(child: Text('Keine Schichten verfügbar.'));
                    } else {
                      final groupedShifts = _groupShiftsByObject(shifts);
                      print('Grouped Shifts after sorting: $groupedShifts');
                      return ListView.builder(
                        itemCount: groupedShifts.keys.length,
                        itemBuilder: (context, index) {
                          final objectId = groupedShifts.keys.elementAt(index);
                          final objectShifts = groupedShifts[objectId]!;

                          return ExpansionTile(
                            title: Text('Objekt: $objectId'),
                            children: objectShifts.map((shift) {
                              return ListTile(
                                title: Text(
                                  'Schicht: ${shift.startTime.hour}:${shift.startTime.minute.toString().padLeft(2, '0')} - ${shift.endTime.hour}:${shift.endTime.minute.toString().padLeft(2, '0')}',
                                ),
                                subtitle: Text('Mitarbeiter: ${shift.employeeIds.join(', ')}'),
                              );
                            }).toList(),
                          );
                        },
                      );
                    }
                  } else if (state is ScheduleError) {
                    print('Error: ${state.error}');
                    return Center(child: Text('Fehler: ${state.error}'));
                  } else {
                    print('No data available state');
                    return const Center(child: Text('Keine Daten verfügbar.'));
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Methode zur Bestätigung der Schichtplanung
  void _confirmSchedule(BuildContext context) {
    if (selectedObject != null && selectedShiftStart.isNotEmpty && selectedEmployee != null) {
      final startTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        _parseTimeTo24HourFormat(selectedShiftStart).hour,
        _parseTimeTo24HourFormat(selectedShiftStart).minute,
      );

      final endTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        _parseTimeTo24HourFormat(selectedShiftEnd).hour,
        _parseTimeTo24HourFormat(selectedShiftEnd).minute,
      );

      final newShift = Shift(
        id: DateTime.now().toString(),
        objectId: selectedObject!,
        startTime: startTime,
        endTime: endTime,
        employeeIds: [selectedEmployee!],
      );

      // Füge die neue Schicht hinzu
      BlocProvider.of<ScheduleBloc>(context).add(AddShiftEvent(newShift));

      // Setze die Eingabefelder zurück, einschließlich des ausgewählten Objekts
      setState(() {
        selectedObject = null; // Dies stellt sicher, dass das Dropdown-Menü wieder aktiv wird
        selectedShiftStart = '';
        selectedShiftEnd = '';
        selectedEmployee = null;
      });

      // Lade alle Objekte neu, um die Dropdown-Auswahl zu aktivieren
      print("Lade Objekte nach Bestätigung");
      BlocProvider.of<ScheduleBloc>(context).add(LoadObjectsEvent());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte alle Felder ausfüllen')),
      );
    }
  }

  void _addMoreShift(BuildContext context) {
    if (selectedObject != null && selectedShiftStart.isNotEmpty && selectedEmployee != null) {
      final startTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        _parseTimeTo24HourFormat(selectedShiftStart).hour,
        _parseTimeTo24HourFormat(selectedShiftStart).minute,
      );

      final endTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        _parseTimeTo24HourFormat(selectedShiftEnd).hour,
        _parseTimeTo24HourFormat(selectedShiftEnd).minute,
      );

      final newShift = Shift(
        id: DateTime.now().toString(),
        objectId: selectedObject!,
        startTime: startTime,
        endTime: endTime,
        employeeIds: [selectedEmployee!],
      );

      // Debugging: Ausgabe der neuen Schicht
      print('Weitere Schicht: $newShift');

      // Schicht hinzufügen
      BlocProvider.of<ScheduleBloc>(context).add(AddShiftEvent(newShift));

      // Schichten für das Objekt neu laden, aber Eingabefelder nicht zurücksetzen
      print("Lade Schichten für Objekt ${newShift.objectId} nach Hinzufügen");
      BlocProvider.of<ScheduleBloc>(context).add(LoadShiftsForObjectEvent(newShift.objectId));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte alle Felder ausfüllen')),
      );
    }
  }

  // Methode zur Konvertierung der Zeit in das 24-Stunden-Format
  TimeOfDay _parseTimeTo24HourFormat(String time) {
    final parts = time.split(" ");
    final period = parts[1];
    final hoursMinutes = parts[0].split(":");
    int hours = int.parse(hoursMinutes[0]);
    final minutes = int.parse(hoursMinutes[1]);

    if (period == "PM" && hours != 12) {
      hours += 12;
    } else if (period == "AM" && hours == 12) {
      hours = 0;
    }

    return TimeOfDay(hour: hours, minute: minutes);
  }

  // Datumsauswahl
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  // Schichtzeit auswählen
  Future<void> _selectShiftTime(BuildContext context) async {
    final TimeOfDay? start = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );

    if (start != null) {
      final TimeOfDay? end = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 16, minute: 0),
      );

      if (end != null) {
        setState(() {
          selectedShiftStart = start.format(context);
          selectedShiftEnd = end.format(context);

          // Debug-Ausgabe
          print('Schichtzeit ausgewählt: $selectedShiftStart - $selectedShiftEnd');
        });
      }
    }
  }

  // Mitarbeiter auswählen
  Future<void> _selectEmployee(BuildContext context) async {
    final List<String> employees = [
      'Mitarbeiter 1',
      'Mitarbeiter 2',
      'Mitarbeiter 3'
    ];

    final String? selected = await showDialog<String>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Mitarbeiter hinzufügen'),
          children: employees.map((e) {
            return SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context, e);
              },
              child: Text(e),
            );
          }).toList(),
        );
      },
    );

    if (selected != null) {
      setState(() {
        selectedEmployee = selected;

        // Debug-Ausgabe
        print('Mitarbeiter ausgewählt: $selectedEmployee');
      });
    }
  }

  // Gruppiere Schichten nach Objekt und sortiere sie nach Startzeit
  Map<String, List<Shift>> _groupShiftsByObject(List<Shift> shifts) {
    final Map<String, List<Shift>> groupedShifts = {};

    for (var shift in shifts) {
      if (groupedShifts.containsKey(shift.objectId)) {
        groupedShifts[shift.objectId]!.add(shift);
      } else {
        groupedShifts[shift.objectId] = [shift];
      }
    }

    // Sortiere jede Liste von Schichten nach Startzeit
    groupedShifts.forEach((key, value) {
      value.sort((a, b) => a.startTime.compareTo(b.startTime));
    });

    print('Grouped Shifts after sorting: $groupedShifts');

    return groupedShifts;
  }
}
