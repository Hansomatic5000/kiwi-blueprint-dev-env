// lib/platform/domain/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/features/schedule/presentation/screens/schedule_screen.dart';
import 'package:human_id/features/schedule/bloc/schedule_bloc.dart';
import 'package:human_id/features/schedule/data/schedule_repository_impl.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Make sure to import this

class App {
  final String name;
  final String version;
  bool isInstalled;

  App({
    required this.name,
    required this.version,
    this.isInstalled = false,
  });

  // Dynamische Konfiguration der App-spezifischen Ressourcen
  Widget buildAppScreen(BuildContext context) {
    switch (name) {
      case 'ScheduleApp':
        return BlocProvider(
          create: (context) => ScheduleBloc(
            repository: ScheduleRepositoryImpl(FirebaseFirestore.instance), // Correctly passing FirebaseFirestore.instance
          ),
          child: const ScheduleScreen(),
        );
      default:
        return Scaffold(
          appBar: AppBar(
            title: Text(name),
          ),
          body: Center(
            child: Text('Willkommen in der $name App! Version: $version'),
          ),
        );
    }
  }

  // Konvertiere die App in eine Map, um sie in Firestore zu speichern
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'version': version,
      'isInstalled': isInstalled,
    };
  }

  // Erstelle eine App aus einer Map
  factory App.fromMap(Map<String, dynamic> map) {
    return App(
      name: map['name'],
      version: map['version'],
      isInstalled: map['isInstalled'] ?? false,
    );
  }
}
