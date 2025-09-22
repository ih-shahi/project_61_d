class AttendanceSession {
  final String id;
  final String batchId;
  final String sectionId;
  final String ownerId;
  final DateTime createdAt;

  AttendanceSession({
    required this.id,
    required this.batchId,
    required this.sectionId,
    required this.ownerId,
    required this.createdAt,
  });

  factory AttendanceSession.fromMap(Map<String, dynamic> map) {
    return AttendanceSession(
      id: map['id'] as String,
      batchId: map['batch_id'] as String,
      sectionId: map['section_id'] as String,
      ownerId: map['owner_id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'batch_id': batchId,
      'section_id': sectionId,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'batch_id': batchId,
      'section_id': sectionId,
    };
  }
}

class AttendanceEntry {
  final String id;
  final String sessionId;
  final String studentId;
  final String? status; // 'P', 'A', or null
  final String ownerId;
  final DateTime createdAt;

  AttendanceEntry({
    required this.id,
    required this.sessionId,
    required this.studentId,
    this.status,
    required this.ownerId,
    required this.createdAt,
  });

  factory AttendanceEntry.fromMap(Map<String, dynamic> map) {
    return AttendanceEntry(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      studentId: map['student_id'] as String,
      status: map['status'] as String?,
      ownerId: map['owner_id'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'student_id': studentId,
      'status': status,
      'owner_id': ownerId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'session_id': sessionId,
      'student_id': studentId,
      'status': status,
    };
  }
}

class StudentAttendanceStats {
  final String studentId;
  final String studentName;
  final String studentCode;
  final int totalSessions;
  final int presentCount;
  final int absentCount;
  final String? lastStatus;
  final DateTime? lastAttendanceDate;

  StudentAttendanceStats({
    required this.studentId,
    required this.studentName,
    required this.studentCode,
    required this.totalSessions,
    required this.presentCount,
    required this.absentCount,
    this.lastStatus,
    this.lastAttendanceDate,
  });

  double get attendancePercentage {
    if (totalSessions == 0) return 0.0;
    return (presentCount / totalSessions) * 100;
  }
}

