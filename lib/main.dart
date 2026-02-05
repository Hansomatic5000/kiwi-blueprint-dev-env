import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import FirebaseFirestore
import 'package:human_id/features/schedule/data/schedule_repository_impl.dart';
import 'package:human_id/features/schedule/bloc/schedule_bloc.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:human_id/core/auth/authentication_repository.dart';
import 'package:human_id/core/auth/login_bloc.dart';
import 'package:human_id/platform/presentation/screens/login_screen.dart';
import 'package:human_id/platform/presentation/screens/dashboard_screen.dart';
import 'package:human_id/platform/presentation/bloc/platform_bloc.dart';
import 'package:human_id/platform/data/platform_repository_impl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LoginBloc>(
          create: (context) => LoginBloc(
            authenticationRepository: AuthenticationRepository(),
          ),
        ),
        BlocProvider<ScheduleBloc>(
          create: (context) => ScheduleBloc(
            repository: ScheduleRepositoryImpl(FirebaseFirestore.instance), // Pass FirebaseFirestore instance
          ),
        ),
        BlocProvider<PlatformBloc>(
          create: (context) => PlatformBloc(
            repository: PlatformRepositoryImpl(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Platform Management',
        initialRoute: FirebaseAuth.instance.currentUser == null ? '/login' : '/dashboard',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/dashboard': (context) => const DashboardScreen(),
        },
      ),
    );
  }
}
