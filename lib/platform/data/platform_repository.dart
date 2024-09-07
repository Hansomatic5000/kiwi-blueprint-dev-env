//lib/platform/data/platform_repository.dart
import 'package:human_id/platform/domain/platform.dart';

abstract class PlatformRepository {
  Future<Platform> loadPlatform();
}
