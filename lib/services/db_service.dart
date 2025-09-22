import 'package:attendance_manager/supabase_initializer.dart';
import 'package:attendance_manager/models/batch.dart';
import 'package:attendance_manager/models/section.dart';
import 'package:attendance_manager/models/student.dart';
import 'package:attendance_manager/models/attendance.dart';
import 'package:attendance_manager/models/mark.dart';

class DbService {
  // Batch operations
  Future<List<Batch>> getBatches() async {
    final response = await supabase
        .from('batches')
        .select()
        .order('created_at', ascending: false);
    
    return (response as List).map((item) => Batch.fromMap(item)).toList();
  }

  Future<Batch> createBatch(String name) async {
    final response = await supabase
        .from('batches')
        .insert({'name': name})
        .select()
        .single();
    
    return Batch.fromMap(response);
  }

  Future<void> deleteBatch(String batchId) async {
    await supabase.from('batches').delete().eq('id', batchId);
  }

  // Section operations
  Future<List<Section>> getSections(String batchId) async {
    final response = await supabase
        .from('sections')
        .select()
        .eq('batch_id', batchId)
        .order('created_at', ascending: false);
    
    return (response as List).map((item) => Section.fromMap(item)).toList();
  }

  Future<Section> createSection(String batchId, String name) async {
    final response = await supabase
        .from('sections')
        .insert({'batch_id': batchId, 'name': name})
        .select()
        .single();
    
    return Section.fromMap(response);
  }

  Future<void> deleteSection(String sectionId) async {
    await supabase.from('sections').delete().eq('id', sectionId);
  }

  // Student operations
  Future<List<Student>> getStudents(String sectionId) async {
    final response = await supabase
        .from('students')
        .select()
        .eq('section_id', sectionId)
        .order('name', ascending: true);
    
    return (response as List).map((item) => Student.fromMap(item)).toList();
  }

  Future<Student> createStudent({
    required String sectionId,
    required String name,
    required String studentCode,
    String? notes,
    int? stars,
  }) async {
    final response = await supabase
        .from('students')
        .insert({
          'section_id': sectionId,
          'name': name,
          'student_code': studentCode,
          'notes': notes,
          'stars': stars,
        })
        .select()
        .single();
    
    return Student.fromMap(response);
  }

  Future<Student> updateStudent({
    required String studentId,
    required String name,
    required String studentCode,
    String? notes,
    int? stars,
  }) async {
    final response = await supabase
        .from('students')
        .update({
          'name': name,
          'student_code': studentCode,
          'notes': notes,
          'stars': stars,
        })
        .eq('id', studentId)
        .select()
        .single();
    
    return Student.fromMap(response);
  }

  Future<void> deleteStudent(String studentId) async {
    await supabase.from('students').delete().eq('id', studentId);
  }

  Future<Student> upsertStudent({
    String? id,
    required String sectionId,
    required String name,
    required String studentCode,
    String? notes,
    int? stars,
  }) async {
    if (id != null && id.isNotEmpty) {
      // Update existing student
      return updateStudent(
        studentId: id,
        name: name,
        studentCode: studentCode,
        notes: notes,
        stars: stars,
      );
    } else {
      // Create new student
      return createStudent(
        sectionId: sectionId,
        name: name,
        studentCode: studentCode,
        notes: notes,
        stars: stars,
      );
    }
  }

  // Attendance operations
  Future<AttendanceSession> createAttendanceSession({
    required String batchId,
    required String sectionId,
  }) async {
    final response = await supabase
        .from('attendance_sessions')
        .insert({
          'batch_id': batchId,
          'section_id': sectionId,
        })
        .select()
        .single();
    
    return AttendanceSession.fromMap(response);
  }

  Future<AttendanceEntry> addAttendanceEntry({
    required String sessionId,
    required String studentId,
    String? status,
  }) async {
    final response = await supabase
        .from('attendance_entries')
        .insert({
          'session_id': sessionId,
          'student_id': studentId,
          'status': status,
        })
        .select()
        .single();
    
    return AttendanceEntry.fromMap(response);
  }

  Future<List<AttendanceSession>> getAttendanceSessions() async {
    final response = await supabase
        .from('attendance_sessions')
        .select()
        .order('created_at', ascending: false);
    
    return (response as List).map((item) => AttendanceSession.fromMap(item)).toList();
  }

  Future<List<Map<String, dynamic>>> getAttendanceSessionWithDetails(String sessionId) async {
    final response = await supabase
        .from('attendance_entries')
        .select('''
          *,
          students(name, student_code)
        ''')
        .eq('session_id', sessionId)
        .order('created_at', ascending: true);
    
    return List<Map<String, dynamic>>.from(response);
  }

  Future<StudentAttendanceStats> getStudentAttendanceStats(String studentId) async {
    // Get student info
    final studentResponse = await supabase
        .from('students')
        .select('name, student_code')
        .eq('id', studentId)
        .single();

    // Get attendance entries for this student
    final entriesResponse = await supabase
        .from('attendance_entries')
        .select('status, created_at')
        .eq('student_id', studentId)
        .not('status', 'is', null)
        .order('created_at', ascending: false);

    final entries = List<Map<String, dynamic>>.from(entriesResponse);
    
    int presentCount = 0;
    int absentCount = 0;
    String? lastStatus;
    DateTime? lastAttendanceDate;

    if (entries.isNotEmpty) {
      lastStatus = entries.first['status'];
      lastAttendanceDate = DateTime.parse(entries.first['created_at']);
      
      for (final entry in entries) {
        final status = entry['status'];
        if (status == 'P') {
          presentCount++;
        } else if (status == 'A') {
          absentCount++;
        }
      }
    }

    return StudentAttendanceStats(
      studentId: studentId,
      studentName: studentResponse['name'],
      studentCode: studentResponse['student_code'],
      totalSessions: presentCount + absentCount,
      presentCount: presentCount,
      absentCount: absentCount,
      lastStatus: lastStatus,
      lastAttendanceDate: lastAttendanceDate,
    );
  }

  // Mark operations
  Future<MarkRecord> addMarkRecord({
    required String studentId,
    required String title,
    required double score,
    String? notes,
    int? stars,
  }) async {
    final response = await supabase
        .from('marks')
        .insert({
          'student_id': studentId,
          'title': title,
          'score': score,
          'notes': notes,
          'stars': stars,
        })
        .select()
        .single();
    
    return MarkRecord.fromMap(response);
  }

  Future<List<MarkRecord>> getMarkRecords(String studentId) async {
    final response = await supabase
        .from('marks')
        .select()
        .eq('student_id', studentId)
        .order('created_at', ascending: false);
    
    return (response as List).map((item) => MarkRecord.fromMap(item)).toList();
  }

  Future<void> deleteMarkRecord(String markId) async {
    await supabase.from('marks').delete().eq('id', markId);
  }

  // Utility methods
  Future<Map<String, dynamic>> getBatchAndSectionNames(String batchId, String sectionId) async {
    final batchResponse = await supabase
        .from('batches')
        .select('name')
        .eq('id', batchId)
        .single();

    final sectionResponse = await supabase
        .from('sections')
        .select('name')
        .eq('id', sectionId)
        .single();

    return {
      'batch_name': batchResponse['name'],
      'section_name': sectionResponse['name'],
    };
  }
}

