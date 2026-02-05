class Tenant {
  final String id;
  final String name;
  final String description;

  Tenant({
    required this.id,
    required this.name,
    this.description = '',
  });

  // Erstelle eine Tenant aus einem Firestore DocumentSnapshot
  factory Tenant.fromFirestore(DocumentSnapshot doc) {
    var data = doc.data() as Map<String, dynamic>? ?? {};
    return Tenant(
      id: doc.id,
      name: data['name'] ?? 'Kein Name',
      description: data['description'] ?? '',
    );
  }

  // Konvertiere ein Tenant-Objekt zu einem Map für Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }

  // Erstelle eine Tenant aus einem Map
  static Tenant fromMap(Map<String, dynamic> map) {
    return Tenant(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Kein Name',
      description: map['description'] ?? '',
    );
  }
}
