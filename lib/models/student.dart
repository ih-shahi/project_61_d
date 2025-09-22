class Student {
  final String id;
  final String sectionId;
  final String name;
  final String studentCode;
  final String? notes;
  final int? stars;
  final String ownerId;
  final DateTime createdAt;

  Student({
    required this.id,
    required this.sectionId,
    required this.name,
    required this.studentCode,
    this.notes,
    this.stars,
    required this.ownerId,
    required this.createdAt,
  });

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as String,
      sectionId: map['section_id'] as String,
      name: map['name'] as String,
      studentCode: map['student_code'] as String,
      notes: map['notes'] as String?,
      stars: map['stars'] as int?,
      ownerId: map['owner_id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'section_id': sectionId,
      'name': name,
      'student_code': studentCode,
      'notes': notes,
      'stars': stars,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'section_id': sectionId,
      'name': name,
      'student_code': studentCode,
      'notes': notes,
      'stars': stars,
    };
  }

  Map<String, dynamic> toCsvMap() {
    return {
      'id': id,
      'section_id': sectionId,
      'name': name,
      'student_code': studentCode,
      'notes': notes ?? '',
      'stars': stars?.toString() ?? '',
    };
  }

  factory Student.fromCsvMap(Map<String, dynamic> map, String defaultSectionId) {
    return Student(
      id: map['id']?.toString() ?? '',
      sectionId: map['section_id']?.toString() ?? defaultSectionId,
      name: map['name']?.toString() ?? '',
      studentCode: map['student_code']?.toString() ?? '',
      notes: map['notes']?.toString().isEmpty == true ? null : map['notes']?.toString(),
      stars: map['stars']?.toString().isEmpty == true ? null : int.tryParse(map['stars']?.toString() ?? ''),
      ownerId: '',
      createdAt: DateTime.now(),
    );
  }
}

