//lib/platform/presentation/bloc/platform_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/platform/presentation/bloc/platform_event.dart';
import 'package:human_id/platform/presentation/bloc/platform_state.dart';
import 'package:human_id/platform/data/platform_repository.dart';

class PlatformBloc extends Bloc<PlatformEvent, PlatformState> {
  final PlatformRepository repository;

  PlatformBloc({required this.repository}) : super(PlatformLoading()) {
    on<LoadPlatformEvent>((event, emit) async {
      print('PlatformBloc: LoadPlatformEvent received');
      emit(PlatformLoading());
      try {
        var platform = await repository.loadPlatform();
        print('PlatformBloc: Platform loaded from repository: $platform');
        emit(PlatformLoaded(platform));
      } catch (e) {
        print('PlatformBloc: Error occurred while loading platform: $e');
        emit(PlatformError(message: e.toString()));
      }
    });
  }
}
