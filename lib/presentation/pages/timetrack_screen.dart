import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:human_id/presentation/bloc/timetrack_bloc.dart';

class TimeTrackScreen extends StatelessWidget {
  const TimeTrackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TimeTrackBloc(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Time Tracking', style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.black,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.blue),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        body: const TimeTrackView(),
      ),
    );
  }
}

class TimeTrackView extends StatelessWidget {
  const TimeTrackView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Expanded(
          child: Center(
            child: BlocBuilder<TimeTrackBloc, TimeTrackState>(
              builder: (context, state) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    if (state is ShiftRunningState)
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
                      onPressed: () {
                        final bloc = context.read<TimeTrackBloc>();
                        if (state is ShiftRunningState) {
                          bloc.add(EndShiftEvent());
                        } else {
                          bloc.add(StartShiftEvent());
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(80),
                        backgroundColor: state is ShiftRunningState ? Colors.red : Colors.white,
                        shape: const CircleBorder(),
                      ),
                      child: Text(
                        state is ShiftRunningState ? 'Ende Schicht' : 'Start Schicht',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                );
              },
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
          child: BlocBuilder<TimeTrackBloc, TimeTrackState>(
            builder: (context, state) {
              if (state is ShiftEndedState || state is ShiftHistoryState) {
                final shifts = (state is ShiftEndedState)
                    ? [state]
                    : (state as ShiftHistoryState).shifts;
                return ListView.builder(
                  itemCount: shifts.length,
                  itemBuilder: (context, index) {
                    final shift = shifts[index];
                    final startTime = shift.startTime;
                    final endTime = shift.endTime;
                    final duration = shift.duration;

                    return ListTile(
                      title: Text(
                        'Schicht am ${DateFormat('dd.MM.yyyy').format(startTime)}: Start: ${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')} - Ende: ${endTime.hour}:${endTime.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        'Arbeitszeit: ${duration.inHours}h ${duration.inMinutes.remainder(60)}m',
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  },
                );
              }
              return const Center(child: Text('Noch keine Arbeitsstunden.', style: TextStyle(color: Colors.white)));
            },
          ),
        ),
      ],
    );
  }
}
