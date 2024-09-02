import 'package:human_id/platform/domain/app.dart';

class Platform {
  final String name;
  final String version;
  List<App> installedApps;

  Platform({
    required this.name,
    required this.version,
    List<App>? installedApps,
  }) : installedApps = installedApps ?? [];

  // Method to clone the Platform with the same or modified properties
  Platform copy({String? name, String? version, List<App>? installedApps}) {
    return Platform(
      name: name ?? this.name,
      version: version ?? this.version,
      installedApps: installedApps ?? List<App>.from(this.installedApps),
    );
  }

  List<App> get apps => installedApps;
}
