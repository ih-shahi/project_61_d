import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:attendance_manager/services/db_service.dart';
import 'package:attendance_manager/services/export_service.dart';
import 'package:attendance_manager/models/student.dart';
import 'package:attendance_manager/widgets/json_viewer.dart';
import 'package:attendance_manager/widgets/csv_table_viewer.dart';
import 'package:attendance_manager/utils/responsive.dart';
import 'package:attendance_manager/utils/format.dart';

class StudentsPage extends StatefulWidget {
  final String sectionId;

  const StudentsPage({
    super.key,
    required this.sectionId,
  });

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  final DbService _dbService = DbService();
  List<Student> _students = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final students = await _dbService.getStudents(widget.sectionId);
      setState(() {
        _students = students;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading students: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showAddEditStudentDialog([Student? student]) async {
    final nameController = TextEditingController(text: student?.name ?? '');
    final codeController = TextEditingController(text: student?.studentCode ?? '');
    final notesController = TextEditingController(text: student?.notes ?? '');
    int? stars = student?.stars;
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(student == null ? 'Add Student' : 'Edit Student'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Student Name *',
                    hintText: 'Enter student name',
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: codeController,
                  decoration: const InputDecoration(
                    labelText: 'Student Code *',
                    hintText: 'e.g., S001',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    hintText: 'Any additional notes',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Stars: '),
                    const SizedBox(width: 8),
                    ...List.generate(5, (index) {
                      final starValue = index + 1;
                      return IconButton(
                        onPressed: () {
                          setState(() {
                            stars = stars == starValue ? null : starValue;
                          });
                        },
                        icon: Icon(
                          Icons.star,
                          color: stars != null && stars! >= starValue
                              ? Colors.orange
                              : Colors.grey[300],
                        ),
                      );
                    }),
                    if (stars != null)
                      IconButton(
                        onPressed: () {
                          setState(() {
                            stars = null;
                          });
                        },
                        icon: const Icon(Icons.clear, size: 16),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(student == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );

    if (result == true && 
        nameController.text.isNotEmpty && 
        codeController.text.isNotEmpty) {
      try {
        await _dbService.upsertStudent(
          id: student?.id,
          sectionId: widget.sectionId,
          name: nameController.text.trim(),
          studentCode: codeController.text.trim(),
          notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
          stars: stars,
        );
        _loadStudents();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(student == null 
                  ? 'Student added successfully' 
                  : 'Student updated successfully'),
            ),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error saving student: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteStudent(Student student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Are you sure you want to delete "${student.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _dbService.deleteStudent(student.id);
        _loadStudents();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Student deleted successfully')),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting student: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _importStudents() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'csv'],
      allowMultiple: false,
    );

    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;
      final bytes = file.bytes;
      
      if (bytes != null) {
        try {
          final content = utf8.decode(bytes);
          List<Student> studentsToImport = [];

          if (file.extension?.toLowerCase() == 'json') {
            studentsToImport = ExportService.studentsFromJsonString(content, widget.sectionId);
          } else if (file.extension?.toLowerCase() == 'csv') {
            final rows = const CsvToListConverter().convert(content);
            studentsToImport = ExportService.studentsFromCsvRows(rows, widget.sectionId);
          }

          if (studentsToImport.isNotEmpty) {
            // Show preview dialog
            final confirmed = await _showImportPreviewDialog(studentsToImport, file.extension!);
            if (confirmed == true) {
              await _processImport(studentsToImport);
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No valid students found in file'),
                  backgroundColor: Colors.orange,
                ),
              );
            }
          }
        } catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error reading file: $error'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    }
  }

  Future<bool?> _showImportPreviewDialog(List<Student> students, String fileType) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Import Preview (${students.length} students)'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              return ListTile(
                title: Text(student.name),
                subtitle: Text('Code: ${student.studentCode}'),
                trailing: student.stars != null 
                    ? Text(FormatHelper.formatStars(student.stars))
                    : null,
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  Future<void> _processImport(List<Student> students) async {
    int successCount = 0;
    int errorCount = 0;

    for (final student in students) {
      try {
        await _dbService.upsertStudent(
          id: student.id.isEmpty ? null : student.id,
          sectionId: widget.sectionId,
          name: student.name,
          studentCode: student.studentCode,
          notes: student.notes,
          stars: student.stars,
        );
        successCount++;
      } catch (error) {
        errorCount++;
      }
    }

    _loadStudents();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Import completed: $successCount successful, $errorCount failed',
          ),
          backgroundColor: errorCount > 0 ? Colors.orange : Colors.green,
        ),
      );
    }
  }

  Future<void> _exportStudents() async {
    if (_students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No students to export')),
      );
      return;
    }

    final format = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Format'),
        content: const Text('Choose export format:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('json'),
            child: const Text('JSON'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('csv'),
            child: const Text('CSV'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (format != null) {
      try {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final filename = 'students_$timestamp';
        
        if (format == 'json') {
          await ExportService.exportStudentsAsJson(_students, filename);
        } else {
          await ExportService.exportStudentsAsCsv(_students, filename);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Students exported as $format')),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error exporting: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _previewData() async {
    if (_students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No students to preview')),
      );
      return;
    }

    final format = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Preview Format'),
        content: const Text('Choose preview format:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('json'),
            child: const Text('JSON'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('csv'),
            child: const Text('CSV'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (format != null && mounted) {
      if (format == 'json') {
        final jsonData = ExportService.studentsToJsonList(_students);
        final jsonString = ExportService.toJsonPretty(jsonData);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => JsonViewer(
              jsonString: jsonString,
              title: 'Students JSON Preview',
            ),
          ),
        );
      } else {
        final rows = ExportService.studentsToCsvRows(_students);
        final csvString = ExportService.toCsv(rows);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => CsvTableViewer(
              csvString: csvString,
              title: 'Students CSV Preview',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Students'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'import':
                  _importStudents();
                  break;
                case 'export':
                  _exportStudents();
                  break;
                case 'preview':
                  _previewData();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'import',
                child: ListTile(
                  leading: Icon(Icons.upload),
                  title: Text('Import'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: ListTile(
                  leading: Icon(Icons.download),
                  title: Text('Export'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'preview',
                child: ListTile(
                  leading: Icon(Icons.preview),
                  title: Text('Preview'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _students.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No students yet',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add students individually or import from a file',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final student = _students[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        title: Text(student.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Code: ${student.studentCode}'),
                            if (student.notes?.isNotEmpty == true)
                              Text('Notes: ${student.notes}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (student.stars != null)
                              Text(
                                FormatHelper.formatStars(student.stars),
                                style: const TextStyle(fontSize: 16),
                              ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                switch (value) {
                                  case 'edit':
                                    _showAddEditStudentDialog(student);
                                    break;
                                  case 'delete':
                                    _deleteStudent(student);
                                    break;
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: ListTile(
                                    leading: Icon(Icons.edit),
                                    title: Text('Edit'),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: ListTile(
                                    leading: Icon(Icons.delete, color: Colors.red),
                                    title: Text('Delete'),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditStudentDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

