import 'package:flutter/material.dart';
import 'package:attendance_manager/services/db_service.dart';
import 'package:attendance_manager/models/batch.dart';
import 'package:attendance_manager/models/section.dart';
import 'package:attendance_manager/models/student.dart';
import 'package:attendance_manager/models/mark.dart';
import 'package:attendance_manager/utils/responsive.dart';
import 'package:attendance_manager/utils/format.dart';

class MarksPage extends StatefulWidget {
  const MarksPage({super.key});

  @override
  State<MarksPage> createState() => _MarksPageState();
}

class _MarksPageState extends State<MarksPage> {
  final DbService _dbService = DbService();
  List<Batch> _batches = [];
  List<Section> _sections = [];
  List<Student> _students = [];
  Batch? _selectedBatch;
  Section? _selectedSection;
  bool _isLoading = false;
  bool _isLoadingSections = false;
  bool _isLoadingStudents = false;

  @override
  void initState() {
    super.initState();
    _loadBatches();
  }

  Future<void> _loadBatches() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final batches = await _dbService.getBatches();
      setState(() {
        _batches = batches;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading batches: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadSections(Batch batch) async {
    setState(() {
      _selectedBatch = batch;
      _selectedSection = null;
      _students = [];
      _isLoadingSections = true;
    });

    try {
      final sections = await _dbService.getSections(batch.id);
      setState(() {
        _sections = sections;
        _isLoadingSections = false;
      });
    } catch (error) {
      setState(() {
        _isLoadingSections = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading sections: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadStudents(Section section) async {
    setState(() {
      _selectedSection = section;
      _isLoadingStudents = true;
    });

    try {
      final students = await _dbService.getStudents(section.id);
      setState(() {
        _students = students;
        _isLoadingStudents = false;
      });
    } catch (error) {
      setState(() {
        _isLoadingStudents = false;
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

  Future<void> _showAddMarkDialog(Student student) async {
    final titleController = TextEditingController();
    final scoreController = TextEditingController();
    final notesController = TextEditingController();
    int? stars;
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Add Mark for ${student.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    hintText: 'e.g., Quiz 1, Assignment 2',
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: scoreController,
                  decoration: const InputDecoration(
                    labelText: 'Score *',
                    hintText: 'e.g., 85, 92.5',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (result == true && 
        titleController.text.isNotEmpty && 
        scoreController.text.isNotEmpty) {
      final score = double.tryParse(scoreController.text);
      if (score != null) {
        try {
          await _dbService.addMarkRecord(
            studentId: student.id,
            title: titleController.text.trim(),
            score: score,
            notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
            stars: stars,
          );
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Mark added successfully')),
            );
          }
          
          // Refresh the student's marks by triggering a rebuild
          setState(() {});
        } catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error adding mark: $error'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please enter a valid score'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    }
  }

  Future<void> _showStudentMarks(Student student) async {
    try {
      final marks = await _dbService.getMarkRecords(student.id);
      
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('${student.name} - Marks'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: marks.isEmpty
                ? const Center(child: Text('No marks recorded'))
                : ListView.builder(
                    itemCount: marks.length,
                    itemBuilder: (context, index) {
                      final mark = marks[index];
                      return Card(
                        child: ListTile(
                          title: Text(mark.title),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Score: ${FormatHelper.formatScore(mark.score)}'),
                              if (mark.notes?.isNotEmpty == true)
                                Text('Notes: ${mark.notes}'),
                              Text(
                                'Added: ${FormatHelper.formatDateTime(mark.createdAt)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (mark.stars != null)
                                Text(
                                  FormatHelper.formatStars(mark.stars),
                                  style: const TextStyle(fontSize: 16),
                                ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Delete Mark'),
                                      content: Text('Delete "${mark.title}"?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.of(context).pop(false),
                                          child: const Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () => Navigator.of(context).pop(true),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                          ),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirmed == true) {
                                    try {
                                      await _dbService.deleteMarkRecord(mark.id);
                                      Navigator.of(context).pop(); // Close marks dialog
                                      setState(() {}); // Refresh
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Mark deleted')),
                                        );
                                      }
                                    } catch (error) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Error deleting mark: $error'),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading marks: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Marks'),
      ),
      body: Center(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: ResponsiveHelper.getMaxContentWidth(context),
          ),
          padding: ResponsiveHelper.getContentPadding(context),
          child: Column(
            children: [
              // Batch selection
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Batch',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (_batches.isEmpty)
                        const Text('No batches available')
                      else
                        DropdownButtonFormField<Batch>(
                          value: _selectedBatch,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Choose a batch',
                          ),
                          items: _batches.map((batch) {
                            return DropdownMenuItem(
                              value: batch,
                              child: Text(batch.name),
                            );
                          }).toList(),
                          onChanged: (batch) {
                            if (batch != null) {
                              _loadSections(batch);
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Section selection
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Section',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_selectedBatch == null)
                        const Text('Please select a batch first')
                      else if (_isLoadingSections)
                        const Center(child: CircularProgressIndicator())
                      else if (_sections.isEmpty)
                        const Text('No sections available in this batch')
                      else
                        DropdownButtonFormField<Section>(
                          value: _selectedSection,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Choose a section',
                          ),
                          items: _sections.map((section) {
                            return DropdownMenuItem(
                              value: section,
                              child: Text(section.name),
                            );
                          }).toList(),
                          onChanged: (section) {
                            if (section != null) {
                              _loadStudents(section);
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Students list
              Expanded(
                child: _selectedSection == null
                    ? const Center(
                        child: Text('Select batch and section to view students'),
                      )
                    : _isLoadingStudents
                        ? const Center(child: CircularProgressIndicator())
                        : _students.isEmpty
                            ? const Center(
                                child: Text('No students in this section'),
                              )
                            : ListView.builder(
                                itemCount: _students.length,
                                itemBuilder: (context, index) {
                                  final student = _students[index];
                                  return Card(
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: Theme.of(context).primaryColor,
                                        child: Text(
                                          student.name.substring(0, 1).toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      title: Text(student.name),
                                      subtitle: Text('Code: ${student.studentCode}'),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.visibility),
                                            onPressed: () => _showStudentMarks(student),
                                            tooltip: 'View Marks',
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.add),
                                            onPressed: () => _showAddMarkDialog(student),
                                            tooltip: 'Add Mark',
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

