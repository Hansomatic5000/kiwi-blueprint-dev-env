import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  bool _isShiftRunning = false;
  DateTime? _shiftStartTime;
  final List<Map<String, dynamic>> _shifts = [];

  void _toggleShift() {
    setState(() {
      if (_isShiftRunning) {
        final shiftEndTime = DateTime.now();
        final shiftDuration = shiftEndTime.difference(_shiftStartTime!);
        _shifts.insert(0, {
          'startTime': _shiftStartTime,
          'endTime': shiftEndTime,
          'duration': shiftDuration,
        });
        _isShiftRunning = false;
      } else {
        _shiftStartTime = DateTime.now();
        _isShiftRunning = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text(
          'Arbeitszeiterfassung',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_isShiftRunning)
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.0, end: 1.0),
                        duration: const Duration(seconds: 42),
                        builder: (context, value, child) {
                          return Transform.rotate(
                            angle: value * 6.3,
                            child: SizedBox(
                              width: 180,
                              height: 180,
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.green.withOpacity(0.3)),
                                strokeWidth: 8.0,
                              ),
                            ),
                          );
                        },
                      ),
                    ElevatedButton(
                      onPressed: _toggleShift,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(80),
                        backgroundColor: _isShiftRunning ? Colors.red : Colors.black,
                        shape: const CircleBorder(),
                      ),
                      child: Text(
                        _isShiftRunning ? 'Ende Schicht' : 'Start Schicht',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const Text(
              'Arbeitsplan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            Expanded(
              flex: 2,
              child: _shifts.isEmpty
                  ? const Center(
                child: Text(
                  'Noch keine Arbeitsstunden.',
                  style: TextStyle(color: Colors.black54),
                ),
              )
                  : ListView.builder(
                itemCount: _shifts.length,
                itemBuilder: (context, index) {
                  final shift = _shifts[index];
                  final startTime = shift['startTime'] as DateTime;
                  final endTime = shift['endTime'] as DateTime;
                  final duration = shift['duration'] as Duration;

                  return ListTile(
                    title: Text(
                      'Schicht am ${DateFormat('dd.MM.yyyy').format(startTime)}: Start: ${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')} - Ende: ${endTime.hour}:${endTime.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(color: Colors.black87),
                    ),
                    subtitle: Text(
                      'Arbeitszeit: ${duration.inHours}h ${duration.inMinutes.remainder(60)}m',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
