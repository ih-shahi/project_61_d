import 'dart:convert';
import 'dart:typed_data';
import 'package:csv/csv.dart';
import 'package:file_saver/file_saver.dart';
import 'package:attendance_manager/models/student.dart';

class ExportService {
  static String toJsonPretty(dynamic data) {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(data);
  }

  static String toCsv(List<List<dynamic>> rows) {
    return const ListToCsvConverter().convert(rows);
  }

  static Future<void> saveTextFile(String filename, String extension, String content) async {
    final bytes = Uint8List.fromList(utf8.encode(content));
    
    await FileSaver.instance.saveFile(
      name: filename,
      bytes: bytes,
      ext: extension,
      mimeType: extension == 'json' ? MimeType.json : MimeType.text,
    );
  }

  static List<List<dynamic>> studentsToCsvRows(List<Student> students) {
    final rows = <List<dynamic>>[
      ['id', 'section_id', 'name', 'student_code', 'notes', 'stars']
    ];
    
    for (final student in students) {
      rows.add([
        student.id,
        student.sectionId,
        student.name,
        student.studentCode,
        student.notes ?? '',
        student.stars?.toString() ?? '',
      ]);
    }
    
    return rows;
  }

  static List<Map<String, dynamic>> studentsToJsonList(List<Student> students) {
    return students.map((student) => student.toMap()).toList();
  }

  static List<Student> studentsFromCsvRows(List<List<dynamic>> rows, String sectionId) {
    if (rows.isEmpty) return [];
    
    final headers = rows.first.map((e) => e.toString().toLowerCase()).toList();
    final students = <Student>[];
    
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      final map = <String, dynamic>{};
      
      for (int j = 0; j < headers.length && j < row.length; j++) {
        map[headers[j]] = row[j];
      }
      
      try {
        final student = Student.fromCsvMap(map, sectionId);
        students.add(student);
      } catch (e) {
        // Skip invalid rows
        continue;
      }
    }
    
    return students;
  }

  static List<Student> studentsFromJsonString(String jsonString, String sectionId) {
    try {
      final dynamic decoded = jsonDecode(jsonString);
      final List<dynamic> list;
      
      if (decoded is List) {
        list = decoded;
      } else if (decoded is Map && decoded.containsKey('students')) {
        list = decoded['students'] as List;
      } else {
        throw FormatException('Invalid JSON format');
      }
      
      final students = <Student>[];
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          try {
            final student = Student.fromMap(item);
            students.add(student);
          } catch (e) {
            // Try to parse as CSV-like map
            try {
              final student = Student.fromCsvMap(item, sectionId);
              students.add(student);
            } catch (e) {
              // Skip invalid entries
              continue;
            }
          }
        }
      }
      
      return students;
    } catch (e) {
      throw FormatException('Failed to parse JSON: $e');
    }
  }

  static Future<void> exportStudentsAsJson(List<Student> students, String filename) async {
    final jsonData = studentsToJsonList(students);
    final jsonString = toJsonPretty(jsonData);
    await saveTextFile(filename, 'json', jsonString);
  }

  static Future<void> exportStudentsAsCsv(List<Student> students, String filename) async {
    final rows = studentsToCsvRows(students);
    final csvString = toCsv(rows);
    await saveTextFile(filename, 'csv', csvString);
  }

  static Future<void> exportAttendanceSessionAsJson(
    Map<String, dynamic> sessionData,
    String filename,
  ) async {
    final jsonString = toJsonPretty(sessionData);
    await saveTextFile(filename, 'json', jsonString);
  }
}

