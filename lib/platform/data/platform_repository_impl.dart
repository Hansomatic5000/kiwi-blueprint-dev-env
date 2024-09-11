// lib/platform/data/platform_repository_impl.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:human_id/platform/domain/platform.dart';
import 'package:human_id/platform/data/platform_repository.dart';

class PlatformRepositoryImpl implements PlatformRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<Platform> loadPlatform() async {
    DocumentSnapshot platformDoc = await _firestore.collection('platform').doc('platformData').get();
    if (platformDoc.exists) {
      var data = platformDoc.data() as Map<String, dynamic>;
      return Platform.fromMap(data);
    }
    throw Exception("Platform data not found");
  }

  @override
  Future<void> updatePlatform(Platform platform) async {
    await _firestore.collection('platform').doc('platformData').set(platform.toMap());
  }

  @override
  Future<Platform> subscribeApp(String appName) async {
    Platform platform = await loadPlatform();
    final app = platform.apps.firstWhere((app) => app.name == appName, orElse: () => throw Exception('App not found'));
    app.isInstalled = true; // Set the app as installed
    await updatePlatform(platform);
    return platform;
  }

  @override
  Future<Platform> unsubscribeApp(String appName) async {
    Platform platform = await loadPlatform();
    final app = platform.apps.firstWhere((app) => app.name == appName, orElse: () => throw Exception('App not found'));
    app.isInstalled = false; // Set the app as uninstalled
    await updatePlatform(platform);
    return platform;
  }

}
