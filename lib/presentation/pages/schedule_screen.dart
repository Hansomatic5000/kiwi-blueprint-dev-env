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
                  return Card(
                    child: ListTile(
                      title: Text(object.name),
                      subtitle: Text('ID: ${object.id}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.add_business),
                            onPressed: () => _addSubObject(context, object.id),
                            tooltip: 'Teilobjekt hinzufügen',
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
                        ],
                      ),
                    ),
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

  void _createNewObject() {
    // Hier kannst du den Logik für das Erstellen eines neuen Objekts implementieren.
  }

  void _addSubObject(BuildContext context, String objectId) {
    // Hier kannst du den Logik für das Hinzufügen eines Teilobjekts implementieren.
  }

  void _addShift(BuildContext context, String objectId) {
    // Hier kannst du den Logik für das Hinzufügen einer Schicht implementieren.
  }

  void _assignEmployee(BuildContext context, String objectId) {
    // Hier kannst du den Logik für das Zuweisen eines Mitarbeiters implementieren.
  }
}
