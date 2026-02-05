import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/platform/domain/platform.dart';
import 'package:human_id/platform/data/platform_repository.dart';
import 'package:human_id/platform/domain/app.dart';  // Import App class

class PlatformRepositoryImpl implements PlatformRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<Platform> loadPlatform() async {
    DocumentSnapshot platformDoc = await _firestore.collection('platform').doc('platformData').get();

    if (platformDoc.exists) {
      var data = platformDoc.data() as Map<String, dynamic>;
      return Platform.fromMap(data);
    }

    // If no data exists, initialize the platform with no installed apps
    List<App> availableApps = [
      App(name: 'ScheduleApp', version: '1.0', isInstalled: false),
      App(name: 'ShiftApp', version: '1.0', isInstalled: false),
      // Add more apps here as needed
    ];

    Platform initialPlatform = Platform(apps: availableApps);
    await _firestore.collection('platform').doc('platformData').set(initialPlatform.toMap());

    return initialPlatform;
  }

  @override
  Future<void> updatePlatform(Platform platform) async {
    await _firestore.collection('platform').doc('platformData').set(platform.toMap());
  }

  @override
  Future<Platform> subscribeApp(String appName) async {
    Platform platform = await loadPlatform();
    final app = platform.apps.firstWhere((app) => app.name == appName, orElse: () => throw Exception('App not found'));
    app.isInstalled = true;
    await updatePlatform(platform);
    return platform;
  }

  @override
  Future<Platform> unsubscribeApp(String appName) async {
    Platform platform = await loadPlatform();
    final app = platform.apps.firstWhere((app) => app.name == appName, orElse: () => throw Exception('App not found'));
    app.isInstalled = false;
    await updatePlatform(platform);
    return platform;
  }

  @override
  Future<Platform> updateAppOrder(List<App> reorderedApps) async {
    Platform platform = await loadPlatform();
    platform = platform.copyWith(apps: reorderedApps);
    await updatePlatform(platform);
    return platform;
  }
}
