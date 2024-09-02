import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/platform/presentation/bloc/platform_bloc.dart';
import 'package:human_id/platform/presentation/bloc/platform_state.dart';
import 'package:human_id/platform/presentation/bloc/platform_event.dart';
import 'package:human_id/platform/domain/app.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    print('DashboardScreen: initState, dispatching LoadPlatformEvent'); // Debugging
    context.read<PlatformBloc>().add(LoadPlatformEvent()); // Sicherstellen, dass das Event ausgelöst wird
  }

  @override
  Widget build(BuildContext context) {
    print('DashboardScreen: Building UI'); // Debugging
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: BlocBuilder<PlatformBloc, PlatformState>(
        builder: (context, state) {
          print('DashboardScreen: Current state in DashboardScreen: $state'); // Debugging

          if (state is PlatformLoading) {
            print('DashboardScreen: Platform is still loading...'); // Debugging
            return const Center(child: Text("Loading..."));
          } else if (state is PlatformLoaded) {
            print('DashboardScreen: PlatformLoaded with ${state.platform.apps.length} apps'); // Debugging
            var installedApps = state.platform.apps.where((app) => app.isInstalled).toList();
            print('DashboardScreen: Installed apps: $installedApps'); // Debugging

            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
              itemCount: installedApps.length,
              itemBuilder: (context, index) {
                final app = installedApps[index];
                return GestureDetector(
                  onTap: () => _navigateToApp(context, app),
                  child: Card(
                    color: app.isInstalled ? Colors.green : Colors.grey,
                    child: Center(child: Text(app.name, textAlign: TextAlign.center)),
                  ),
                );
              },
            );
          } else if (state is PlatformError) {
            print('DashboardScreen: Error loading platform: ${state.message}'); // Debugging
            return Center(child: Text('Error: ${state.message}'));
          }

          return const Center(child: Text("Unknown state"));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAvailableApps(context),
        child: const Icon(Icons.settings),
        tooltip: 'Manage Your Apps',
      ),
    );
  }

  void _navigateToApp(BuildContext context, App app) {
    print('DashboardScreen: Navigating to app: ${app.name}'); // Debugging
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => app.buildAppScreen(),
      ),
    );
  }

  void _showAvailableApps(BuildContext context) {
    print('DashboardScreen: Showing available apps'); // Debugging
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return BlocBuilder<PlatformBloc, PlatformState>(
          builder: (context, state) {
            if (state is PlatformLoaded) {
              return AlertDialog(
                title: const Text('Manage Your Apps'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: state.platform.apps.map((app) {
                    return ListTile(
                      title: Text(app.name),
                      trailing: ElevatedButton(
                        onPressed: () {
                          app.isInstalled
                              ? context.read<PlatformBloc>().add(UnsubscribeAppEvent(app.name))
                              : context.read<PlatformBloc>().add(SubscribeAppEvent(app.name));
                          Navigator.of(context).pop();
                          print('DashboardScreen: ${app.isInstalled ? 'Unsubscribed' : 'Subscribed'} ${app.name}'); // Debugging
                        },
                        child: Text(app.isInstalled ? 'Unsubscribe' : 'Subscribe'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: app.isInstalled ? Colors.red : Colors.green,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        );
      },
    );
  }
}
