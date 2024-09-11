//lib/platform/presentation/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/platform/presentation/bloc/platform_bloc.dart';
import 'package:human_id/platform/presentation/bloc/platform_state.dart';
import 'package:human_id/platform/presentation/bloc/platform_event.dart';
import 'package:human_id/platform/domain/app.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();

    if (_auth.currentUser == null) {
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      context.read<PlatformBloc>().add(const LoadPlatformEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _auth.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
          )
        ],
      ),
      body: BlocBuilder<PlatformBloc, PlatformState>(
        builder: (context, state) {
          if (state is PlatformLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PlatformLoaded) {
            var apps = state.platform.apps;

            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4),
              itemCount: apps.length,
              itemBuilder: (context, index) {
                final app = apps[index];
                return GestureDetector(
                  onTap: () => _navigateToApp(context, app),
                  child: Card(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(app.name, textAlign: TextAlign.center),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            if (app.isInstalled) {
                              context.read<PlatformBloc>().add(
                                  UnsubscribeAppEvent(app.name));
                            } else {
                              context.read<PlatformBloc>().add(
                                  SubscribeAppEvent(app.name));
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: app.isInstalled
                                ? Colors.red
                                : Colors.green,
                          ),
                          child: Text(app.isInstalled
                              ? 'Deinstallieren'
                              : 'Abonnieren'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else if (state is PlatformError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const Center(child: Text("Unknown state"));
        },
      ),
    );
  }

  // Navigation zur jeweiligen App basierend auf der dynamischen Konfiguration
  void _navigateToApp(BuildContext context, App app) {
    if (app.isInstalled) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              app.buildAppScreen(context), // Navigate to the app's screen
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${app.name} is not installed.')),
      );
    }
  }
}