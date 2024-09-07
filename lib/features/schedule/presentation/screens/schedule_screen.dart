//lib/features/schedule/presentation/screens/schedule_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/features/schedule/bloc/schedule_bloc.dart';
import 'package:human_id/features/schedule/bloc/schedule_event.dart';
import 'package:human_id/features/schedule/bloc/schedule_state.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  _ScheduleScreenState createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<ScheduleBloc>(context).add(LoadObjectsEvent('Building'));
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
              if (state.objects.isEmpty) {
                return const Center(child: Text('Keine Daten verfügbar.'));
              }
              return ListView.builder(
                itemCount: state.objects.length,
                itemBuilder: (context, index) {
                  final object = state.objects[index];
                  final isRootObject = index == 0; // Das erste Objekt ist das Hauptobjekt
                  final color = isRootObject ? Colors.blue[900]! : Colors.blue[700]!;
                  return _buildObjectTile(object, color);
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
        tooltip: 'Neues Objekt hinzufügen',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildObjectTile(ObjectEntity object, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2), // Dunklerer blauer Hintergrund für das Hauptobjekt
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: ExpansionTile(
        title: Text(
          object.attributes['name'] ?? 'Unbenannt',
          style: TextStyle(color: color),
        ),
        subtitle: Text('ID: ${object.id}', style: TextStyle(color: color)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.add_business, color: Colors.blue),
              onPressed: () => _addSubObject(context, object.id),
              tooltip: 'Teilobjekt hinzufügen',
            ),
            IconButton(
              icon: const Icon(Icons.access_time, color: Colors.orange),
              onPressed: () => _addShift(context, object.id),
              tooltip: 'Schicht hinzufügen',
            ),
            IconButton(
              icon: const Icon(Icons.person_add, color: Colors.green),
              onPressed: () => _assignEmployee(context, object.id),
              tooltip: 'Mitarbeiter hinzufügen',
            ),
            const Icon(Icons.expand_more),
          ],
        ),
        children: _buildSubObjects(object),
      ),
    );
  }

  List<Widget> _buildSubObjects(ObjectEntity object) {
    return object.subObjects.map((subObject) {
      Color subObjectColor = subObject.type == 'SubObject'
          ? Colors.purple
          : (subObject.type == 'Shift' ? Colors.orange : Colors.green);

      return ExpansionTile(
        title: Text(
          subObject.attributes['name'] ?? 'Unbenannt',
          style: TextStyle(color: subObjectColor),
        ),
        subtitle: Text('ID: ${subObject.id}', style: TextStyle(color: subObjectColor)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.add_business, color: Colors.purple),
              onPressed: () => _addSubObject(context, subObject.id),
              tooltip: 'Teilobjekt hinzufügen',
            ),
            IconButton(
              icon: const Icon(Icons.access_time, color: Colors.orange),
              onPressed: () => _addShift(context, subObject.id),
              tooltip: 'Schicht hinzufügen',
            ),
            IconButton(
              icon: const Icon(Icons.person_add, color: Colors.green),
              onPressed: () => _assignEmployee(context, subObject.id),
              tooltip: 'Mitarbeiter hinzufügen',
            ),
            const Icon(Icons.expand_more),
          ],
        ),
        children: _buildSubObjects(subObject),
      );
    }).toList();
  }

  Future<void> _createNewObject() async {
    final TextEditingController nameController = TextEditingController();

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
                  controller: nameController,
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
                if (nameController.text.isNotEmpty) {
                  final newObject = ObjectEntity(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    type: 'Building',
                    attributes: {'name': nameController.text},
                  );
                  BlocProvider.of<ScheduleBloc>(context)
                      .add(AddObjectEvent(newObject));
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _addSubObject(BuildContext context, String parentId) async {
    final TextEditingController nameController = TextEditingController();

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
                  controller: nameController,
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
                if (nameController.text.isNotEmpty) {
                  final newSubObject = ObjectEntity(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    type: 'SubObject',
                    attributes: {'name': nameController.text},
                  );
                  BlocProvider.of<ScheduleBloc>(context)
                      .add(AddSubObjectEvent(parentId, newSubObject));
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _addShift(BuildContext context, String objectId) async {
    final TextEditingController shiftController = TextEditingController();

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Schicht hinzufügen'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const Text('Geben Sie den Namen der Schicht ein:'),
                TextField(
                  controller: shiftController,
                  decoration: const InputDecoration(
                    hintText: 'Schichtname',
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
                if (shiftController.text.isNotEmpty) {
                  final newShift = ObjectEntity(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    type: 'Shift',
                    attributes: {'name': shiftController.text},
                  );
                  BlocProvider.of<ScheduleBloc>(context)
                      .add(AddSubObjectEvent(objectId, newShift));
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _assignEmployee(BuildContext context, String objectId) async {
    final TextEditingController employeeIdController = TextEditingController();

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Mitarbeiter hinzufügen'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const Text('Geben Sie die ID des Mitarbeiters ein:'),
                TextField(
                  controller: employeeIdController,
                  decoration: const InputDecoration(
                    hintText: 'Mitarbeiter-ID',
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
                if (employeeIdController.text.isNotEmpty) {
                  BlocProvider.of<ScheduleBloc>(context).add(
                    AssignEmployeeEvent(objectId, employeeIdController.text),
                  );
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
