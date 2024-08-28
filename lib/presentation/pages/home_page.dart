import 'package:flutter/material.dart';
import 'timetrack_screen.dart';
import 'schedule_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/presentation/bloc/schedule_bloc.dart';
import 'package:human_id/data/repositories/schedule_repository.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final ScheduleRepository _scheduleRepository = ScheduleRepository();

  static const List<Map<String, dynamic>> _apps = [
    {
      'title': 'Time Tracking',
      'icon': Icons.timer,
      'screen': TimeTrackScreen(),
    },
    {
      'title': 'Calendar',
      'icon': Icons.calendar_today,
      'screen': Placeholder(),
    },
    {
      'title': 'Profile',
      'icon': Icons.person,
      'screen': Placeholder(),
    },
    {
      'title': 'Settings',
      'icon': Icons.settings,
      'screen': Placeholder(),
    },
    {
      'title': 'Schichtpläne',
      'icon': Icons.group,
      'screen': null,
    },
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Apps', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
      ),
      backgroundColor: Colors.grey[900],
      body: GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
        ),
        itemCount: _apps.length,
        itemBuilder: (context, index) {
          final app = _apps[index];

          return GestureDetector(
            onTap: () {
              if (app['screen'] == null && app['title'] == 'Schichtpläne') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BlocProvider(
                      create: (context) => ScheduleBloc(_scheduleRepository)..add(LoadObjectsEvent()),
                      child: const ScheduleScreen(),
                    ),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => app['screen']),
                );
              }
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(app['icon'], size: 48, color: Colors.white),
                  const SizedBox(height: 12),
                  Text(
                    app['title'],
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.grey[800],
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.apps), label: 'Apps'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Calendar'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.amber[800],
        unselectedItemColor: Colors.white60,
        onTap: _onItemTapped,
      ),
    );
  }
}
