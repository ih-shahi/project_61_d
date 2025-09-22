class Section {
  final String id;
  final String batchId;
  final String name;
  final String ownerId;
  final DateTime createdAt;

  Section({
    required this.id,
    required this.batchId,
    required this.name,
    required this.ownerId,
    required this.createdAt,
  });

  factory Section.fromMap(Map<String, dynamic> map) {
    return Section(
      id: map['id'] as String,
      batchId: map['batch_id'] as String,
      name: map['name'] as String,
      ownerId: map['owner_id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'batch_id': batchId,
      'name': name,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'batch_id': batchId,
      'name': name,
    };
  }
}

