import 'package:human_id/platform/domain/platform.dart';
import 'package:human_id/platform/data/platform_repository.dart';
import 'package:human_id/platform/domain/app.dart';

class PlatformRepositoryImpl implements PlatformRepository {
  @override
  Future<Platform> loadPlatform() async {
    try {
      print('PlatformRepositoryImpl: Starting to load the platform...'); // Debugging
      await Future.delayed(Duration(seconds: 2)); // Simulate a network request
      var platform = Platform(
        name: 'Beispiel-Plattform',
        version: '1.0.0',
        installedApps: [
          App(name: 'ScheduleApp', version: '1.0', isInstalled: false),
        ],
      );
      print('PlatformRepositoryImpl: Platform loaded: $platform'); // Debugging
      return platform;
    } catch (e) {
      print('PlatformRepositoryImpl: Error loading platform: $e'); // Debugging
      throw Exception('Failed to load platform');
    }
  }
}
