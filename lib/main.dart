//main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:human_id/platform/data/authentication_repository.dart';
import 'package:human_id/platform/presentation/bloc/login_bloc.dart';
import 'package:human_id/platform/presentation/screens/login_screen.dart';
import 'package:human_id/platform/presentation/screens/dashboard_screen.dart';
import 'package:human_id/platform/presentation/bloc/platform_bloc.dart';
import 'package:human_id/platform/data/platform_repository_impl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("Firebase erfolgreich initialisiert");
  } catch (e) {
    print("Fehler bei der Firebase-Initialisierung: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // LoginBloc Provider für Login-Funktionalität
        BlocProvider<LoginBloc>(
          create: (context) => LoginBloc(
            authenticationRepository: AuthenticationRepository(),
          ),
        ),
        // PlatformBloc Provider für Platform-Management
        BlocProvider<PlatformBloc>(
          create: (context) => PlatformBloc(
            repository: PlatformRepositoryImpl(), // Nutze dein PlatformRepositoryImpl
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
