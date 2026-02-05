import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/platform/presentation/bloc/platform_bloc.dart';
import 'package:human_id/platform/presentation/bloc/platform_event.dart';
import 'package:human_id/platform/presentation/bloc/platform_state.dart';
import 'package:human_id/platform/domain/app.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:human_id/platform/presentation/widgets/draggable_floating_action_button.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool isAppListVisible = false;  // Manages the visibility of the app list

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
      backgroundColor: Colors.black,  // Black background
      appBar: AppBar(
        title: const Text('Dashboard', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await _auth.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          BlocBuilder<PlatformBloc, PlatformState>(
            builder: (context, state) {
              if (state is PlatformLoading) {
                return const Center(child: CircularProgressIndicator(color: Colors.orangeAccent));
              } else if (state is PlatformLoaded) {
                var apps = state.platform.apps.where((app) => app.isInstalled).toList();
                return GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: apps.length,
                  itemBuilder: (context, index) {
                    final app = apps[index];
                    return GestureDetector(
                      onTap: () => _navigateToApp(context, app),
                      child: Card(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              app.name,
                              style: const TextStyle(color: Colors.black),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8, top: 8), // Anpassen des Abstands nach rechts und unten
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black, // Schwarzer Hintergrund
                                    borderRadius: BorderRadius.circular(15), // Kreisförmige Ecken
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.close, size: 20),
                                    color: Colors.white, // Weißes Kreuz
                                    onPressed: () {
                                      context.read<PlatformBloc>().add(UnsubscribeAppEvent(app.name));
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              } else if (state is PlatformError) {
                return Center(
                  child: Text('Error: ${state.message}', style: const TextStyle(color: Colors.white)),
                );
              }
              return const Center(
                child: Text("Unknown state", style: TextStyle(color: Colors.white)),
              );
            },
          ),
          if (isAppListVisible) _buildAppList(context),
          DraggableFloatingActionButton(
            onPressed: () {
              setState(() {
                isAppListVisible = !isAppListVisible;
              });
            },
            backgroundColor: Colors.green,
            icon: Icons.settings,
          ),
        ],
      ),
    );
  }

  Widget _buildAppList(BuildContext context) {
    return BlocBuilder<PlatformBloc, PlatformState>(
      builder: (context, state) {
        if (state is PlatformLoaded) {
          var apps = state.platform.apps;

          return Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Card(
              color: Colors.grey[900],
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Apps konfigurieren', style: TextStyle(color: Colors.orangeAccent, fontSize: 18)),
                    const SizedBox(height: 10),
                    ListView.builder(
                      shrinkWrap: true,
                      itemCount: apps.length,
                      itemBuilder: (context, index) {
                        final app = apps[index];
                        return ListTile(
                          title: Text(app.name, style: const TextStyle(color: Colors.orangeAccent)),
                          trailing: Switch(
                            value: app.isInstalled,
                            onChanged: (value) {
                              if (value) {
                                context.read<PlatformBloc>().add(SubscribeAppEvent(app.name));
                              } else {
                                context.read<PlatformBloc>().add(UnsubscribeAppEvent(app.name));
                              }
                            },
                          ),
                        );
                      },
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          isAppListVisible = false;
                        });
                      },
                      child: const Text('Fertig', style: TextStyle(color: Colors.orangeAccent)),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return Container();
      },
    );
  }

  void _navigateToApp(BuildContext context, App app) {
    if (app.isInstalled) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => app.buildAppScreen(context),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${app.name} is not installed.', style: const TextStyle(color: Colors.orangeAccent))),
      );
    }
  }
}
