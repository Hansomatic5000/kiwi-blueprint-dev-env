import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/platform/presentation/bloc/platform_event.dart';
import 'package:human_id/platform/presentation/bloc/platform_state.dart';
import 'package:human_id/platform/data/platform_repository.dart';

class PlatformBloc extends Bloc<PlatformEvent, PlatformState> {
  final PlatformRepository repository;

  PlatformBloc({required this.repository}) : super(PlatformLoading()) {
    on<SubscribeAppEvent>((event, emit) async {
      try {
        var platform = await repository.subscribeApp(event.appName);
        emit(PlatformLoaded(platform));
      } catch (e) {
        emit(PlatformError(message: e.toString()));
      }
    });

    on<UnsubscribeAppEvent>((event, emit) async {
      try {
        var platform = await repository.unsubscribeApp(event.appName);
        emit(PlatformLoaded(platform));
      } catch (e) {
        emit(PlatformError(message: e.toString()));
      }
    });

    on<LoadPlatformEvent>((event, emit) async {
      try {
        var platform = await repository.loadPlatform();
        emit(PlatformLoaded(platform));
      } catch (e) {
        emit(PlatformError(message: e.toString()));
      }
    });

    on<ReorderAppsEvent>((event, emit) async {
      try {
        // Correct access to the reorderedApps property
        var platform = await repository.updateAppOrder(event.reorderedApps);
        emit(PlatformLoaded(platform));
      } catch (e) {
        emit(PlatformError(message: e.toString()));
      }
    });
  }
}
