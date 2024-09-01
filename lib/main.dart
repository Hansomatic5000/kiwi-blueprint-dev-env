import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/features/schedule/data/schedule_repository_impl.dart';
import 'package:human_id/platform/presentation/bloc/platform_bloc.dart' as platform_bloc;
import 'package:human_id/platform/data/platform_repository_impl.dart';
import 'package:human_id/platform/presentation/screens/dashboard_screen.dart';


void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<platform_bloc.PlatformBloc>(
          create: (context) => platform_bloc.PlatformBloc(
            repository: PlatformRepositoryImpl(),
          )..add(platform_bloc.LoadPlatformEvent()), // Initialisiere den PlatformBloc mit einem Ladeereignis
        ),
      ],
      child: MaterialApp(
        title: 'Platform Management',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: Colors.grey[200],
        ),
        home: const DashboardScreen(), // Starte mit dem Dashboard-Screen
      ),
    );
  }
}
