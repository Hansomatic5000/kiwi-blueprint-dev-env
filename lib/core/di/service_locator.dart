// lib/core/di/service_locator.dart
import 'package:get_it/get_it.dart';
import 'package:human_id/core/data/repositories/object_repository_impl.dart';
import 'package:human_id/core/data/repositories/object_repository.dart';
import 'package:human_id/platform/data/platform_repository_impl.dart';
import 'package:human_id/features/schedule/data/schedule_repository_impl.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // <-- Add this import

final GetIt getIt = GetIt.instance;

void setupServiceLocator() {
  // Register the ObjectRepository implementation
  getIt.registerLazySingleton<ObjectRepository>(
        () => ObjectRepositoryImpl(FirebaseFirestore.instance),
  );

  // Register the PlatformRepository
  getIt.registerLazySingleton<PlatformRepositoryImpl>(
        () => PlatformRepositoryImpl(),
  );
}
