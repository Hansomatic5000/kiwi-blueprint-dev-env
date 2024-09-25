//lib/platform/data/platform_repository.dart
import 'package:human_id/platform/domain/platform.dart';
import 'package:human_id/platform/domain/app.dart';  // Add this import

abstract class PlatformRepository {
  Future<Platform> updateAppOrder(List<App> reorderedApps);
  Future<Platform> loadPlatform();
  Future<Platform> subscribeApp(String appName);  // Add subscribe method
  Future<Platform> unsubscribeApp(String appName); // Add unsubscribe method
}
