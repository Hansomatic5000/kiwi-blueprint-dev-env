import 'package:get_it/get_it.dart';
import 'package:human_id/core/data/object_repository_impl.dart';
import 'package:human_id/core/data/object_repository.dart';
import 'package:human_id/core/domain/object.dart';
import 'package:human_id/platform/data/concrete_platform_repository.dart';
import 'package:human_id/platform/data/platform_repository_impl.dart';
import 'package:human_id/features/schedule/data/schedule_repository_impl.dart';


final GetIt getIt = GetIt.instance;


void setupServiceLocator() {
  // Registrierung des ScheduleRepositoryImpl
  getIt.registerLazySingleton<ObjectRepository<ObjectEntity>>(
        () => ScheduleRepositoryImpl(),
  );

  // Registrierung des PlatformRepositoryImpl
  getIt.registerLazySingleton<PlatformRepositoryImpl>(
        () => PlatformRepositoryImpl(),
  );
}
