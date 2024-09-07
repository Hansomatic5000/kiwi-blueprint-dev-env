//lib/platform/domain/platform.dart

import 'app.dart';

class Platform {
  final List<App> apps;

  Platform({required this.apps});

  // Kopiermethode, um den Zustand zu aktualisieren
  Platform copyWith({List<App>? apps}) {
    return Platform(
      apps: apps ?? this.apps,
    );
  }

  // Konvertiere ein Platform-Objekt in eine Map
  Map<String, dynamic> toMap() {
    return {
      'apps': apps.map((app) => app.toMap()).toList(),
    };
  }

  // Erstelle ein Platform-Objekt aus einer Map
  factory Platform.fromMap(Map<String, dynamic> map) {
    return Platform(
      apps: (map['apps'] as List)
          .map((appData) => App.fromMap(appData as Map<String, dynamic>))
          .toList(),
    );
  }
}
