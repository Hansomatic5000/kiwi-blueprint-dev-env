import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/core/domain/models/object.dart';
import 'package:human_id/features/schedule/bloc/schedule_bloc.dart';
import 'package:human_id/features/schedule/bloc/schedule_event.dart';
import 'package:human_id/features/schedule/bloc/schedule_state.dart';
import 'package:human_id/features/schedule/data/schedule_repository_impl.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({Key? key}) : super(key: key);

  @override
  _ScheduleScreenState createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('Initializing ScheduleScreen...');
      BlocProvider.of<ScheduleBloc>(context, listen: false).add(LoadObjectsEvent('Building'));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Schwarzer Hintergrund
      appBar: AppBar(
        title: const Text('Objektverwaltung', style: TextStyle(color: Colors.orangeAccent)),
        backgroundColor: Colors.black, // Schwarze AppBar mit orangefarbenem Text
        elevation: 0,
      ),
      body: BlocConsumer<ScheduleBloc, ScheduleState>(
        listener: (context, state) {
          if (state is ScheduleError) {
            print('Error encountered: ${state.error}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Fehler: ${state.error}')),
            );
          }
        },
        builder: (context, state) {
          print('Building UI State...');
          if (state is ScheduleLoading) {
            return const Center(child: CircularProgressIndicator(color: Colors.orangeAccent));
          }

          if (state is ScheduleObjectsLoaded) {
            print('Objects loaded: ${state.objects.length}');
            return ListView.builder(
              itemCount: state.objects.length,
              itemBuilder: (context, index) {
                final object = state.objects[index];
                print('Building tile for object: ${object.id}');
                return _buildObjectTile(object);
              },
            );
          }

          return const Center(child: Text('Unbekannter Zustand.', style: TextStyle(color: Colors.white)));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddObjectDialog(context),
        tooltip: 'Neues Objekt hinzufügen',
        backgroundColor: Colors.orangeAccent, // Komplementärfarbe für den Button
        child: const Icon(Icons.add, color: Colors.black), // Schwarze Farbe für das Icon
      ),
    );
  }

  Widget _buildObjectTile(ObjectEntity object) {
    // Zusätzliche Debug-Ausgaben, um den Prozess zu verfolgen
    print('Building tile for object: ${object.id}, Name: ${object.attributes['name']}');

    // Hier kombinieren wir alle Kinder-Widgets in einer einzigen Liste
    List<Widget> childrenTiles = object.subObjects.map(_buildSubObjectTile).toList();

    // Fügen das ListTile für Standortinformationen hinzu, wenn verfügbar
    if (object.attributes['location'] != null) {
      childrenTiles.add(
        ListTile(
          title: Text('Location: ${object.attributes['location']}', style: TextStyle(color: Colors.white)),
          subtitle: Text('City: ${object.attributes['city']}, Street: ${object.attributes['street']}', style: TextStyle(color: Colors.white70)),
        ),
      );
    }

    return Card(
      color: Colors.grey[900], // Dunkle Kartenfarbe
      margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      child: ExpansionTile(
        title: Text(object.attributes['name'] ?? 'Unbenannt', style: TextStyle(color: Colors.orangeAccent)),
        subtitle: Text('ID: ${object.id}', style: TextStyle(color: Colors.white70)),
        children: childrenTiles,  // Verwenden Sie die kombinierte Liste hier
      ),
    );
  }

  Widget _buildSubObjectTile(ObjectEntity subObject) {
    return ListTile(
      title: Text(subObject.attributes['name'] ?? 'Unbenannt', style: TextStyle(color: Colors.white)),
      subtitle: Text('Type: ${subObject.type} - ID: ${subObject.id}', style: TextStyle(color: Colors.white70)),
    );
  }

  void _showAddObjectDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900], // Dunkler Hintergrund für das Dialogfeld
          title: const Text('Neues Objekt hinzufügen', style: TextStyle(color: Colors.orangeAccent)),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(hintText: 'Name des Objekts'),
            style: const TextStyle(color: Colors.white), // Weiße Schrift für das Eingabefeld
          ),
          actions: [
            TextButton(
              child: const Text('Abbrechen', style: TextStyle(color: Colors.orangeAccent)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Hinzufügen', style: TextStyle(color: Colors.orangeAccent)),
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  print('Adding new object with name: ${nameController.text}');
                  final newObject = ObjectEntity(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    type: 'Building',
                    attributes: {'name': nameController.text},
                    subObjects: [],
                  );
                  BlocProvider.of<ScheduleBloc>(context).add(AddObjectEvent(newObject));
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