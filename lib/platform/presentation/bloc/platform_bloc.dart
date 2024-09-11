import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/platform/presentation/bloc/platform_event.dart';
import 'package:human_id/platform/presentation/bloc/platform_state.dart';
import 'package:human_id/platform/data/platform_repository.dart';

class PlatformBloc extends Bloc<PlatformEvent, PlatformState> {
  final PlatformRepository repository;

  PlatformBloc({required this.repository}) : super(PlatformLoading()) {
    // Handle SubscribeAppEvent
    on<SubscribeAppEvent>((event, emit) async {
      try {
        print('Subscribing to app: ${event.appName}');
        var platform = await repository.subscribeApp(event.appName);
        emit(PlatformLoaded(platform));
      } catch (e) {
        print('Error during subscription: $e');
        emit(PlatformError(message: e.toString()));
      }
    });

    // Handle UnsubscribeAppEvent (only once)
    on<UnsubscribeAppEvent>((event, emit) async {
      try {
        print('Unsubscribing from app: ${event.appName}');
        var platform = await repository.unsubscribeApp(event.appName);
        emit(PlatformLoaded(platform));
      } catch (e) {
        print('Error during unsubscription: $e');
        emit(PlatformError(message: e.toString()));
      }
    });

    // Handle LoadPlatformEvent
    on<LoadPlatformEvent>((event, emit) async {
      try {
        var platform = await repository.loadPlatform();
        emit(PlatformLoaded(platform));
      } catch (e) {
        emit(PlatformError(message: e.toString()));
      }
    });
  }
}
