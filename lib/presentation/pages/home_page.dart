import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/counter_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Work Shift Simulation'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            BlocBuilder<CounterBloc, CounterState>(
              builder: (context, state) {
                return Text(
                  '${state.count}',
                  style: Theme.of(context).textTheme.headlineMedium,
                );
              },
            ),
            const SizedBox(height: 20),
            BlocBuilder<CounterBloc, CounterState>(
              builder: (context, state) {
                return Text(
                  'Arbeitszeit: ${state.duration.inHours}:${state.duration.inMinutes.remainder(60).toString().padLeft(2, '0')}:${state.duration.inSeconds.remainder(60).toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.headlineMedium,
                );
              },
            ),
            const SizedBox(height: 20),
            BlocBuilder<CounterBloc, CounterState>(
              builder: (context, state) {
                return Text(
                  state.isRunning ? 'Der Timer läuft...' : 'Der Timer ist gestoppt',
                  style: TextStyle(
                    fontSize: 18,
                    color: state.isRunning ? Colors.green : Colors.red,
                  ),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          FloatingActionButton(
            heroTag: 'startShift',  // Einzigartiger Hero-Tag
            onPressed: () => context.read<CounterBloc>().add(StartTimerEvent()),
            tooltip: 'Start Shift',
            child: const Icon(Icons.play_arrow),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'stopShift',  // Einzigartiger Hero-Tag
            onPressed: () => context.read<CounterBloc>().add(StopTimerEvent()),
            tooltip: 'Stop Shift',
            child: const Icon(Icons.stop),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'increment',  // Einzigartiger Hero-Tag
            onPressed: () => context.read<CounterBloc>().add(IncrementCounterEvent()),
            tooltip: 'Increment',
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
