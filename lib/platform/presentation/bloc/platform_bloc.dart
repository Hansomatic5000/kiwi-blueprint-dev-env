import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/platform/presentation/bloc/platform_event.dart';
import 'package:human_id/platform/presentation/bloc/platform_state.dart';
import 'package:human_id/platform/data/platform_repository.dart';
import 'package:human_id/platform/domain/platform.dart';
import 'package:human_id/platform/domain/app.dart';

class PlatformBloc extends Bloc<PlatformEvent, PlatformState> {
  final PlatformRepository repository;

  PlatformBloc({required this.repository}) : super(PlatformLoading()) {
    on<LoadPlatformEvent>((event, emit) async {
      print('PlatformBloc: LoadPlatformEvent received'); // Debugging
      emit(PlatformLoading()); // Sicherstellen, dass der Ladezustand korrekt gesetzt wird
      try {
        var platform = await repository.loadPlatform();
        print('PlatformBloc: Platform loaded from repository: $platform'); // Debugging
        if (platform != null) {
          emit(PlatformLoaded(platform));
          print('PlatformBloc: PlatformLoaded state emitted'); // Debugging
        } else {
          print('PlatformBloc: Platform is null, emitting PlatformError'); // Debugging
          emit(PlatformError(message: "Failed to load platform."));
        }
      } catch (e) {
        print('PlatformBloc: Error occurred while loading platform: $e'); // Debugging
        emit(PlatformError(message: e.toString()));
      }
    });

    on<SubscribeAppEvent>((event, emit) {
      if (state is PlatformLoaded) {
        final currentState = state as PlatformLoaded;
        final appIndex = currentState.platform.apps.indexWhere((app) => app.name == event.appName);
        if (appIndex != -1 && !currentState.platform.apps[appIndex].isInstalled) {
          currentState.platform.apps[appIndex].isInstalled = true;
          emit(PlatformLoaded(currentState.platform.copy()));
          print('PlatformBloc: ${event.appName} subscribed'); // Debugging
        }
      }
    });

    on<UnsubscribeAppEvent>((event, emit) {
      if (state is PlatformLoaded) {
        final currentState = state as PlatformLoaded;
        final appIndex = currentState.platform.apps.indexWhere((app) => app.name == event.appName);
        if (appIndex != -1 && currentState.platform.apps[appIndex].isInstalled) {
          currentState.platform.apps[appIndex].isInstalled = false;
          emit(PlatformLoaded(currentState.platform.copy()));
          print('PlatformBloc: ${event.appName} unsubscribed'); // Debugging
        }
      }
    });
  }
}
