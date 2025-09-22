class Batch {
  final String id;
  final String name;
  final String ownerId;
  final DateTime createdAt;

  Batch({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.createdAt,
  });

  factory Batch.fromMap(Map<String, dynamic> map) {
    return Batch(
      id: map['id'] as String,
      name: map['name'] as String,
      ownerId: map['owner_id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'name': name,
    };
  }
}

