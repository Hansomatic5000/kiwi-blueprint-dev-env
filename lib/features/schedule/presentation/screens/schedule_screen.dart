import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/features/schedule/bloc/schedule_bloc.dart';
import 'package:human_id/features/schedule/bloc/schedule_event.dart';
import 'package:human_id/features/schedule/bloc/schedule_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Importiere intl für die Formatierung
import 'package:human_id/features/schedule/domain/models/schedule_entity.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  _ScheduleScreenState createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Laden aller Objekte ohne Typspezifikation
      BlocProvider.of<ScheduleBloc>(context, listen: false).add(LoadObjectsEvent(''));  // Adjusted to use empty string for all types
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Objektverwaltung', style: TextStyle(color: Colors.orangeAccent)),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: BlocConsumer<ScheduleBloc, ScheduleState>(
        listener: (context, state) {
          if (state is ScheduleError) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Fehler: ${state.error}'))
            );
          }
        },
        builder: (context, state) {
          if (state is ScheduleLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.orangeAccent));
          }
          if (state is ScheduleObjectsLoaded) {
            return ListView.builder(
              itemCount: state.objects.length,
              itemBuilder: (context, index) {
                final object = state.objects[index];
                return _buildObjectTile(object, state.shiftsMap[object.id] ?? [], state.employeesMap);
              },
            );
          }
          return const Center(child: Text('Unbekannter Zustand.', style: TextStyle(color: Colors.white)));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddObjectDialog,
        backgroundColor: Colors.orangeAccent,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }


  Widget _buildObjectTile(ObjectEntity object, List<ObjectEntity> shifts, Map<String, List<ObjectEntity>> employeesMap) {
    return Card(
      color: Colors.grey[900],
      margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      child: ExpansionTile(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(object.attributes['name'] ?? 'Unbenannt', style: const TextStyle(color: Colors.orangeAccent)),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.home, color: Colors.white),
                  onPressed: () {
                    print('Add Object Icon pressed');
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.schedule, color: Colors.white),
                  onPressed: () {
                    print('Add Shift Icon pressed');
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.person_add, color: Colors.white),
                  onPressed: () {
                    print('Add Employee Icon pressed');
                  },
                ),
              ],
            )
          ],
        ),
        subtitle: Text('ID: ${object.id}', style: const TextStyle(color: Colors.white70)),
        children: [
          ...shifts.map((shift) => _buildShiftTile(shift, employeesMap[shift.id] ?? [])),
        ],
      ),
    );
  }

  Widget _buildShiftTile(ObjectEntity shift, List<ObjectEntity> employees) {
    return ListTile(
      title: Text('${shift.attributes['name']} (${_formatTimestamp(shift.attributes['startTime'])} - ${_formatTimestamp(shift.attributes['endTime'])})', style: const TextStyle(color: Colors.white)),
      subtitle: Wrap(
        children: employees.map((e) => _buildEmployeeChip(e)).toList(),
      ),
    );
  }

  Widget _buildEmployeeChip(ObjectEntity employee) {
    return Chip(
      label: Text(employee.attributes['name'], style: const TextStyle(color: Colors.white)),
      backgroundColor: Colors.lightGreen,
      onDeleted: () {
        print('Deleting employee: ${employee.attributes['name']}');
      },
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      DateTime dateTime = timestamp.toDate();
      return DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
    } else if (timestamp is DateTime) {
      return DateFormat('yyyy-MM-dd HH:mm').format(timestamp);
    } else {
      return 'No time data';
    }
  }

  void _showAddObjectDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController typeController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Neues Objekt hinzufügen', style: TextStyle(color: Colors.orangeAccent)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(hintText: 'Name des Objekts'),
                style: const TextStyle(color: Colors.white),
              ),
              TextField(
                controller: typeController,
                decoration: const InputDecoration(hintText: 'Typ des Objekts'),
                style: const TextStyle(color: Colors.white),
              )
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Abbrechen', style: TextStyle(color: Colors.orangeAccent)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Hinzufügen', style: TextStyle(color: Colors.orangeAccent)),
              onPressed: () {
                if (nameController.text.isNotEmpty && typeController.text.isNotEmpty) {
                  // Erstellt ein ScheduleEntity mit dem Namen und der ID
                  final newScheduleObject = ScheduleEntity(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameController.text,  // Name direkt aus dem Textfeld
                  );

                  // Umwandeln von ScheduleEntity in ObjectEntity als Gebäude
                  final newObjectEntity = newScheduleObject.toBuildingObject();

                  // Füge das neue Objekt hinzu
                  BlocProvider.of<ScheduleBloc>(context).add(AddObjectEvent(newObjectEntity));

                  // Schließen des Dialogs
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }
}
