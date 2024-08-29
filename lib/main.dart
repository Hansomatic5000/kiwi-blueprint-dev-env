import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:human_id/presentation/bloc/counter_bloc.dart';
import 'package:human_id/presentation/bloc/home_bloc.dart';
import 'package:human_id/presentation/bloc/login_bloc.dart';
import 'package:human_id/presentation/bloc/register_bloc.dart';
import 'package:human_id/presentation/bloc/onboarding_bloc.dart';
import 'package:human_id/presentation/bloc/schedule_bloc.dart'; // Importiere ScheduleBloc
import 'package:human_id/data/repositories/schedule_repository.dart'; // Importiere ScheduleRepository
import 'package:human_id/presentation/pages/splash_screen.dart';
import 'package:human_id/presentation/pages/schedule_screen.dart'; // Importiere ScheduleScreen
import 'package:flutter/foundation.dart' show kIsWeb;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (kIsWeb) {
      // Web-spezifische Firebase-Initialisierung
      await Firebase.initializeApp(
        options: const FirebaseOptions(
            apiKey: "AIzaSyA01VUM6syPHYKVzX95M3glrayXlwF9ZeU",
            authDomain: "human-id-agency.firebaseapp.com",
            projectId: "human-id-agency",
            storageBucket: "human-id-agency.appspot.com",
            messagingSenderId: "98307099014",
            appId: "1:98307099014:web:54405b5144356c305e8407",
            measurementId: "G-KS4BWNRWE3"
        ),
      );
    } else {
      // Mobile-spezifische Firebase-Initialisierung
      await Firebase.initializeApp();
    }
  } catch (e) {
    print('Failed to initialize Firebase: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => CounterBloc()),
        BlocProvider(create: (context) => HomeBloc()),
        BlocProvider(create: (context) => LoginBloc()),
        BlocProvider(create: (context) => RegisterBloc()),
        BlocProvider(create: (context) => OnboardingBloc()),
        BlocProvider(create: (context) => ScheduleBloc(ScheduleRepository())), // ScheduleBloc hinzufügen
      ],
      child: MaterialApp(
        title: 'HumanID',
        theme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.grey,
          scaffoldBackgroundColor: Colors.black,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[800],
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          textTheme: const TextTheme(
            headlineSmall: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
            bodyLarge: TextStyle(color: Colors.white70, fontSize: 16),
            labelLarge: TextStyle(color: Colors.white),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.grey[850],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
            labelStyle: const TextStyle(color: Colors.white70),
            floatingLabelBehavior: FloatingLabelBehavior.always,
          ),
        ),
        home: const SplashScreenPage(),
        routes: {
          '/schedule': (context) => const ScheduleScreen(), // Route für ScheduleScreen hinzufügen
        },
      ),
    );
  }
}
