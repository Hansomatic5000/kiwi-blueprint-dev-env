import 'package:flutter/material.dart';
import 'package:human_id/core/di/service_locator.dart';
import 'package:human_id/platform/presentation/screens/dashboard_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/core/domain/object.dart';
import 'package:human_id/core/presentation/bloc/object_bloc.dart';
import 'package:human_id/core/data/object_repository.dart';
import 'package:human_id/platform/presentation/bloc/platform_bloc.dart';
import 'package:human_id/platform/data/platform_repository_impl.dart';

void main() {
  setupServiceLocator();  // Setup DI before running the app
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ObjectBloc<ObjectEntity>>(
          create: (context) => ObjectBloc<ObjectEntity>(
            repository: getIt<ObjectRepository<ObjectEntity>>(),
          ),
        ),
        BlocProvider<PlatformBloc>(
          create: (context) => PlatformBloc(
            repository: getIt<PlatformRepositoryImpl>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Platform Management',
        home: DashboardScreen(),
      ),
    );
  }
}
