import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/features/schedule/presentation/screens/schedule_screen.dart';
import 'package:human_id/features/schedule/bloc/schedule_bloc.dart';
import 'package:human_id/core/data/object_repository.dart';
import 'package:human_id/core/domain/object.dart';
import 'package:human_id/core/di/service_locator.dart';

class App {
  final String name;
  final String version;
  bool isInstalled;

  App({required this.name, required this.version, this.isInstalled = false});

  static final Map<String, Widget Function()> _appScreens = {
    'ScheduleApp': () => BlocProvider(
      create: (context) => ScheduleBloc(
        repository: getIt<ObjectRepository<ObjectEntity>>(),
      ),
      child: ScheduleScreen(),
    ),
    // Add more apps here
  };

  Widget buildAppScreen() {
    var screenBuilder = _appScreens[name];
    return screenBuilder?.call() ?? Scaffold(
      appBar: AppBar(title: Text(name)),
      body: Center(child: Text('No specific app found for $name')),
    );
  }
}
