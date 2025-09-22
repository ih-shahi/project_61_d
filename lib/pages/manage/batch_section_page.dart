import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:attendance_manager/services/db_service.dart';
import 'package:attendance_manager/models/batch.dart';
import 'package:attendance_manager/models/section.dart';
import 'package:attendance_manager/utils/responsive.dart';

class BatchSectionPage extends StatefulWidget {
  const BatchSectionPage({super.key});

  @override
  State<BatchSectionPage> createState() => _BatchSectionPageState();
}

class _BatchSectionPageState extends State<BatchSectionPage> {
  final DbService _dbService = DbService();
  List<Batch> _batches = [];
  Batch? _selectedBatch;
  List<Section> _sections = [];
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

  Future<void> _showAddBatchDialog() async {
    final nameController = TextEditingController();
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Batch'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Batch Name',
            hintText: 'e.g., Class 10A',
          ),
          autofocus: true,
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
    );

    if (result == true && nameController.text.isNotEmpty) {
      try {
        await _dbService.createBatch(nameController.text.trim());
        _loadBatches();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Batch added successfully')),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error adding batch: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _showAddSectionDialog() async {
    if (_selectedBatch == null) return;
    
    final nameController = TextEditingController();
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Section to ${_selectedBatch!.name}'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Section Name',
            hintText: 'e.g., Section A',
          ),
          autofocus: true,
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
    );

    if (result == true && nameController.text.isNotEmpty) {
      try {
        await _dbService.createSection(_selectedBatch!.id, nameController.text.trim());
        _loadSections(_selectedBatch!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Section added successfully')),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error adding section: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteBatch(Batch batch) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Batch'),
        content: Text('Are you sure you want to delete "${batch.name}"? This will also delete all sections and students in this batch.'),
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
        await _dbService.deleteBatch(batch.id);
        if (_selectedBatch?.id == batch.id) {
          setState(() {
            _selectedBatch = null;
            _sections = [];
          });
        }
        _loadBatches();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Batch deleted successfully')),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting batch: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteSection(Section section) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Section'),
        content: Text('Are you sure you want to delete "${section.name}"? This will also delete all students in this section.'),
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
        await _dbService.deleteSection(section.id);
        if (_selectedBatch != null) {
          _loadSections(_selectedBatch!);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Section deleted successfully')),
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting section: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Batches & Sections'),
      ),
      body: Row(
        children: [
          // Batches panel
          Expanded(
            flex: ResponsiveHelper.isMobile(context) ? 1 : 1,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Batches',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _showAddBatchDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _batches.isEmpty
                          ? const Center(
                              child: Text('No batches yet\nTap "Add" to create one'),
                            )
                          : ListView.builder(
                              itemCount: _batches.length,
                              itemBuilder: (context, index) {
                                final batch = _batches[index];
                                final isSelected = _selectedBatch?.id == batch.id;
                                
                                return ListTile(
                                  title: Text(batch.name),
                                  selected: isSelected,
                                  selectedTileColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                  trailing: PopupMenuButton(
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: ListTile(
                                          leading: Icon(Icons.delete, color: Colors.red),
                                          title: Text('Delete'),
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                    ],
                                    onSelected: (value) {
                                      if (value == 'delete') {
                                        _deleteBatch(batch);
                                      }
                                    },
                                  ),
                                  onTap: () => _loadSections(batch),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
          
          const VerticalDivider(width: 1),
          
          // Sections panel
          Expanded(
            flex: ResponsiveHelper.isMobile(context) ? 1 : 1,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedBatch == null 
                              ? 'Sections' 
                              : 'Sections in ${_selectedBatch!.name}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _selectedBatch == null ? null : _showAddSectionDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: _selectedBatch == null
                      ? const Center(
                          child: Text('Select a batch to view sections'),
                        )
                      : _isLoadingSections
                          ? const Center(child: CircularProgressIndicator())
                          : _sections.isEmpty
                              ? const Center(
                                  child: Text('No sections yet\nTap "Add" to create one'),
                                )
                              : ListView.builder(
                                  itemCount: _sections.length,
                                  itemBuilder: (context, index) {
                                    final section = _sections[index];
                                    
                                    return ListTile(
                                      title: Text(section.name),
                                      trailing: PopupMenuButton(
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: ListTile(
                                              leading: Icon(Icons.delete, color: Colors.red),
                                              title: Text('Delete'),
                                              contentPadding: EdgeInsets.zero,
                                            ),
                                          ),
                                        ],
                                        onSelected: (value) {
                                          if (value == 'delete') {
                                            _deleteSection(section);
                                          }
                                        },
                                      ),
                                      onTap: () {
                                        context.push('/students?sectionId=${section.id}');
                                      },
                                    );
                                  },
                                ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

