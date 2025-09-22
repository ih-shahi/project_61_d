import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:attendance_manager/services/db_service.dart';
import 'package:attendance_manager/models/batch.dart';
import 'package:attendance_manager/models/section.dart';
import 'package:attendance_manager/utils/responsive.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final DbService _dbService = DbService();
  List<Batch> _batches = [];
  List<Section> _sections = [];
  Batch? _selectedBatch;
  Section? _selectedSection;
  bool _isLoading = false;
  bool _isLoadingSections = false;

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

  void _startAttendance() {
    if (_selectedSection != null) {
      context.push('/attendance/flow?sectionId=${_selectedSection!.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Take Attendance'),
      ),
      body: Center(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: ResponsiveHelper.getMaxContentWidth(context),
          ),
          padding: ResponsiveHelper.getContentPadding(context),
          child: Column(
            children: [
              // Header
              Icon(
                Icons.how_to_reg,
                size: 64,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(height: 16),
              Text(
                'Select Batch and Section',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose the batch and section for attendance marking',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              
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
                        const Text('No batches available. Create one first.')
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
                            setState(() {
                              _selectedSection = section;
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ),
              
              const Spacer(),
              
              // Start button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _selectedSection != null ? _startAttendance : null,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text(
                    'Start Attendance',
                    style: TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Info text
              if (_selectedBatch != null && _selectedSection != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue[700],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Selected: ${_selectedBatch!.name} → ${_selectedSection!.name}',
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

