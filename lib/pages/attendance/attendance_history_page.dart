import 'package:flutter/material.dart';
import 'package:attendance_manager/services/db_service.dart';
import 'package:attendance_manager/services/export_service.dart';
import 'package:attendance_manager/models/attendance.dart';
import 'package:attendance_manager/widgets/json_viewer.dart';
import 'package:attendance_manager/utils/responsive.dart';
import 'package:attendance_manager/utils/format.dart';

class AttendanceHistoryPage extends StatefulWidget {
  const AttendanceHistoryPage({super.key});

  @override
  State<AttendanceHistoryPage> createState() => _AttendanceHistoryPageState();
}

class _AttendanceHistoryPageState extends State<AttendanceHistoryPage> {
  final DbService _dbService = DbService();
  List<AttendanceSession> _sessions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final sessions = await _dbService.getAttendanceSessions();
      setState(() {
        _sessions = sessions;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading sessions: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _viewSessionDetails(AttendanceSession session) async {
    try {
      // Get session details with student information
      final sessionDetails = await _dbService.getAttendanceSessionWithDetails(session.id);
      
      // Get batch and section names
      final names = await _dbService.getBatchAndSectionNames(session.batchId, session.sectionId);
      
      // Prepare data for viewing
      final sessionData = {
        'session': {
          'id': session.id,
          'created_at': session.createdAt.toIso8601String(),
          'batch_name': names['batch_name'],
          'section_name': names['section_name'],
        },
        'attendance': sessionDetails.map((entry) {
          return {
            'student_id': entry['student_id'],
            'student_name': entry['students']['name'],
            'student_code': entry['students']['student_code'],
            'status': entry['status'],
            'marked_at': entry['created_at'],
          };
        }).toList(),
        'summary': _calculateSessionSummary(sessionDetails),
      };

      final jsonString = ExportService.toJsonPretty(sessionData);
      
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => JsonViewer(
              jsonString: jsonString,
              title: 'Session Details',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading session details: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _exportSessionAsJson(AttendanceSession session) async {
    try {
      // Get session details with student information
      final sessionDetails = await _dbService.getAttendanceSessionWithDetails(session.id);
      
      // Get batch and section names
      final names = await _dbService.getBatchAndSectionNames(session.batchId, session.sectionId);
      
      // Prepare data for export
      final sessionData = {
        'session': {
          'id': session.id,
          'created_at': session.createdAt.toIso8601String(),
          'batch_name': names['batch_name'],
          'section_name': names['section_name'],
        },
        'attendance': sessionDetails.map((entry) {
          return {
            'student_id': entry['student_id'],
            'student_name': entry['students']['name'],
            'student_code': entry['students']['student_code'],
            'status': entry['status'],
            'marked_at': entry['created_at'],
          };
        }).toList(),
        'summary': _calculateSessionSummary(sessionDetails),
      };

      final filename = 'attendance_session_${FormatHelper.formatDate(session.createdAt).replaceAll(' ', '_')}';
      await ExportService.exportAttendanceSessionAsJson(sessionData, filename);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session exported successfully')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error exporting session: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Map<String, dynamic> _calculateSessionSummary(List<Map<String, dynamic>> entries) {
    int presentCount = 0;
    int absentCount = 0;
    int passCount = 0;

    for (final entry in entries) {
      final status = entry['status'];
      if (status == 'P') {
        presentCount++;
      } else if (status == 'A') {
        absentCount++;
      } else {
        passCount++;
      }
    }

    final totalMarked = presentCount + absentCount;
    final attendanceRatio = totalMarked > 0 ? (presentCount / totalMarked) * 100 : 0.0;

    return {
      'total_students': entries.length,
      'present_count': presentCount,
      'absent_count': absentCount,
      'pass_count': passCount,
      'attendance_percentage': attendanceRatio,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSessions,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _sessions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No attendance sessions yet',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Take attendance to see sessions here',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _sessions.length,
                  itemBuilder: (context, index) {
                    final session = _sessions[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor,
                          child: Text(
                            (index + 1).toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          FormatHelper.formatDateTime(session.createdAt),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: FutureBuilder<Map<String, dynamic>>(
                          future: _dbService.getBatchAndSectionNames(
                            session.batchId,
                            session.sectionId,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              final names = snapshot.data!;
                              return Text('${names['batch_name']} → ${names['section_name']}');
                            }
                            return const Text('Loading...');
                          },
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            switch (value) {
                              case 'view':
                                _viewSessionDetails(session);
                                break;
                              case 'export':
                                _exportSessionAsJson(session);
                                break;
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'view',
                              child: ListTile(
                                leading: Icon(Icons.visibility),
                                title: Text('View JSON'),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'export',
                              child: ListTile(
                                leading: Icon(Icons.download),
                                title: Text('Export JSON'),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

