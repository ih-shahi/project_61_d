import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:attendance_manager/services/db_service.dart';
import 'package:attendance_manager/models/student.dart';
import 'package:attendance_manager/models/attendance.dart';
import 'package:attendance_manager/utils/responsive.dart';
import 'package:attendance_manager/utils/format.dart';

class AttendanceFlowPage extends StatefulWidget {
  final String sectionId;

  const AttendanceFlowPage({
    super.key,
    required this.sectionId,
  });

  @override
  State<AttendanceFlowPage> createState() => _AttendanceFlowPageState();
}

class _AttendanceFlowPageState extends State<AttendanceFlowPage> {
  final DbService _dbService = DbService();
  List<Student> _students = [];
  AttendanceSession? _session;
  Map<String, StudentAttendanceStats> _studentStats = {};
  int _currentIndex = 0;
  bool _isLoading = false;
  bool _isCreatingSession = false;
  Map<String, String?> _attendanceMarks = {};

  @override
  void initState() {
    super.initState();
    _initializeAttendance();
  }

  Future<void> _initializeAttendance() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load students
      final students = await _dbService.getStudents(widget.sectionId);
      if (students.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No students found in this section'),
              backgroundColor: Colors.orange,
            ),
          );
          context.pop();
        }
        return;
      }

      // Load student stats
      final Map<String, StudentAttendanceStats> stats = {};
      for (final student in students) {
        try {
          final stat = await _dbService.getStudentAttendanceStats(student.id);
          stats[student.id] = stat;
        } catch (e) {
          // If stats loading fails, create empty stats
          stats[student.id] = StudentAttendanceStats(
            studentId: student.id,
            studentName: student.name,
            studentCode: student.studentCode,
            totalSessions: 0,
            presentCount: 0,
            absentCount: 0,
          );
        }
      }

      setState(() {
        _students = students;
        _studentStats = stats;
        _isLoading = false;
      });

      // Create attendance session
      await _createSession();
    } catch (error) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error initializing attendance: $error'),
            backgroundColor: Colors.red,
          ),
        );
        context.pop();
      }
    }
  }

  Future<void> _createSession() async {
    setState(() {
      _isCreatingSession = true;
    });

    try {
      // Get all batches and find the one containing our section
      final batches = await _dbService.getBatches();
      String? batchId;
      
      for (final batch in batches) {
        final sections = await _dbService.getSections(batch.id);
        final section = sections.where((s) => s.id == widget.sectionId).firstOrNull;
        if (section != null) {
          batchId = batch.id;
          break;
        }
      }
      
      if (batchId == null) {
        throw Exception('Could not find batch for this section');
      }
      
      final session = await _dbService.createAttendanceSession(
        batchId: batchId,
        sectionId: widget.sectionId,
      );
      
      setState(() {
        _session = session;
        _isCreatingSession = false;
      });
    } catch (error) {
      setState(() {
        _isCreatingSession = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating session: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _markAttendance(String? status) async {
    if (_session == null || _currentIndex >= _students.length) return;

    final student = _students[_currentIndex];
    
    try {
      await _dbService.addAttendanceEntry(
        sessionId: _session!.id,
        studentId: student.id,
        status: status,
      );

      setState(() {
        _attendanceMarks[student.id] = status;
      });

      // Move to next student or show summary
      if (_currentIndex < _students.length - 1) {
        setState(() {
          _currentIndex++;
        });
      } else {
        _showSummary();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error marking attendance: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showSummary() {
    final presentCount = _attendanceMarks.values.where((status) => status == 'P').length;
    final absentCount = _attendanceMarks.values.where((status) => status == 'A').length;
    final passCount = _attendanceMarks.values.where((status) => status == null).length;
    final totalMarked = presentCount + absentCount;
    final attendanceRatio = totalMarked > 0 ? (presentCount / totalMarked) * 100 : 0.0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Attendance Summary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total Students: ${_students.length}'),
            const SizedBox(height: 8),
            Text('Present: $presentCount', style: const TextStyle(color: Colors.green)),
            Text('Absent: $absentCount', style: const TextStyle(color: Colors.red)),
            Text('Pass: $passCount', style: const TextStyle(color: Colors.orange)),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              'Attendance Ratio: ${FormatHelper.formatPercentage(attendanceRatio)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.go('/');
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _previousStudent() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  void _skipToStudent(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_students.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Attendance')),
        body: const Center(
          child: Text('No students found'),
        ),
      );
    }

    if (_isCreatingSession) {
      return Scaffold(
        appBar: AppBar(title: const Text('Attendance')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Creating attendance session...'),
            ],
          ),
        ),
      );
    }

    final currentStudent = _students[_currentIndex];
    final stats = _studentStats[currentStudent.id];
    final progress = (_currentIndex + 1) / _students.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Attendance (${_currentIndex + 1}/${_students.length})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () => _showStudentList(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
          ),
          
          Expanded(
            child: Center(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveHelper.getMaxContentWidth(context),
                ),
                padding: ResponsiveHelper.getContentPadding(context),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Student info card
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundColor: Theme.of(context).primaryColor,
                              child: Text(
                                currentStudent.name.substring(0, 1).toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              currentStudent.name,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ID: ${currentStudent.studentCode}',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                            if (stats != null) ...[
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  Column(
                                    children: [
                                      Text(
                                        'Overall %',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        FormatHelper.formatPercentage(stats.attendancePercentage),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      Text(
                                        'Last Status',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        stats.lastStatus != null
                                            ? FormatHelper.getAttendanceStatusEmoji(stats.lastStatus)
                                            : '➖',
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _markAttendance('P'),
                            icon: const Icon(Icons.check),
                            label: const Text('Present'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _markAttendance('A'),
                            icon: const Icon(Icons.close),
                            label: const Text('Absent'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _markAttendance(null),
                            icon: const Icon(Icons.remove),
                            label: const Text('Pass'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Navigation buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: _currentIndex > 0 ? _previousStudent : null,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Previous'),
                        ),
                        Text(
                          '${_currentIndex + 1} of ${_students.length}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 80), // Placeholder for symmetry
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showStudentList() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Students',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _students.length,
                itemBuilder: (context, index) {
                  final student = _students[index];
                  final isCurrentStudent = index == _currentIndex;
                  final status = _attendanceMarks[student.id];
                  
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isCurrentStudent
                          ? Theme.of(context).primaryColor
                          : Colors.grey[300],
                      child: Text(
                        (index + 1).toString(),
                        style: TextStyle(
                          color: isCurrentStudent ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(student.name),
                    subtitle: Text(student.studentCode),
                    trailing: status != null
                        ? Text(
                            FormatHelper.getAttendanceStatusEmoji(status),
                            style: const TextStyle(fontSize: 20),
                          )
                        : null,
                    selected: isCurrentStudent,
                    onTap: () {
                      Navigator.of(context).pop();
                      _skipToStudent(index);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
