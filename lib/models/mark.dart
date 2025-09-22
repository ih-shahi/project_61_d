class MarkRecord {
  final String id;
  final String studentId;
  final String title;
  final double score;
  final String? notes;
  final int? stars;
  final String ownerId;
  final DateTime createdAt;

  MarkRecord({
    required this.id,
    required this.studentId,
    required this.title,
    required this.score,
    this.notes,
    this.stars,
    required this.ownerId,
    required this.createdAt,
  });

  factory MarkRecord.fromMap(Map<String, dynamic> map) {
    return MarkRecord(
      id: map['id'] as String,
      studentId: map['student_id'] as String,
      title: map['title'] as String,
      score: (map['score'] as num).toDouble(),
      notes: map['notes'] as String?,
      stars: map['stars'] as int?,
      ownerId: map['owner_id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'title': title,
      'score': score,
      'notes': notes,
      'stars': stars,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'student_id': studentId,
      'title': title,
      'score': score,
      'notes': notes,
      'stars': stars,
    };
  }
}

