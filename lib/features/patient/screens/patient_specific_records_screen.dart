import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:orthorec/ui/widgets/common_widgets.dart';
import 'package:orthorec/features/patient/domain/entities/patient_record.dart';
import 'package:orthorec/features/patient/domain/entities/patient.dart';
import 'package:orthorec/features/patient/data/repositories/patient_record_repository_impl.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import 'package:orthorec/ui/colors/colors.dart';

class PatientSpecificRecordsScreen extends StatefulWidget {
  final String patientId;
  final String userRole; // 'supervisor' or 'tmo'

  const PatientSpecificRecordsScreen({
    Key? key,
    required this.patientId,
    required this.userRole,
  }) : super(key: key);

  @override
  State<PatientSpecificRecordsScreen> createState() =>
      _PatientSpecificRecordsScreenState();
}

class _PatientSpecificRecordsScreenState
    extends State<PatientSpecificRecordsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedRecordType = 'X-Ray';
  List<XFile> _selectedImages = [];
  final _imagePicker = ImagePicker();
  bool _isLoading = false;
  bool _isUploading = false;
  List<PatientRecord> _records = [];
  final _repository = PatientRecordRepositoryImpl();
  String _selectedFilter = 'All';
  Patient? _patient;

  final List<String> _recordTypes = [
    'X-Ray',
    'MRI',
    'CT Scan',
    'Prescription',
    'Lab Report',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _loadPatientAndRecords();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadPatientAndRecords() async {
    setState(() {
      _isLoading = true;
    });

    try {} catch (e) {
      // If you need to show a SnackBar on init, use a post-frame callback
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error loading data: $e')));
        }
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(images);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error picking images: $e')));
    }
  }

  Future<void> _uploadRecord() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one image')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      final record = PatientRecord(
        id: const Uuid().v4(),
        patientId: widget.patientId,
        title: _titleController.text,
        uploadDate: DateTime.now(),
        uploadedBy: widget.userRole == 'supervisor' ? 'Supervisor' : 'TMO',
        imageUrls: _selectedImages.map((e) => e.path).toList(),
        recordType: _selectedRecordType,
      );

      await _repository.uploadRecord(
        record,
        _selectedImages.map((e) => e.path).toList(),
      );
      await _loadPatientAndRecords();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Record uploaded successfully')),
      );

      // Clear form
      _titleController.clear();
      _descriptionController.clear();
      setState(() {
        _selectedImages.clear();
        _selectedRecordType = 'X-Ray';
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error uploading record: $e')));
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  List<PatientRecord> _getFilteredRecords() {
    if (_selectedFilter == 'All') {
      return _records;
    }
    return _records
        .where((record) => record.recordType == _selectedFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Orthodontic Records'), elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_patient == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Orthodontic Records'), elevation: 0),
        body: const Center(child: Text('Patient not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_patient!.name), elevation: 0),
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(
            child: _getFilteredRecords().isEmpty
                ? Center(
                    child: Text(
                      'No records found',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: .6),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _getFilteredRecords().length,
                    itemBuilder: (context, index) {
                      final record = _getFilteredRecords()[index];
                      return _buildRecordCard(record);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: widget.userRole != 'patient'
          ? FloatingActionButton.extended(
              onPressed: _showUploadRecordDialog,
              label: const Text('Upload Record'),
              icon: const Icon(Icons.upload_file),
            )
          : null,
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Wrap(
          spacing: 8.0,
          children: ['All', ..._recordTypes].map((type) {
            final isSelected = _selectedFilter == type;
            return ChoiceChip(
              label: Text(type),
              selected: isSelected,
              selectedColor: AppColors.primary,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = type;
                });
              },
              labelStyle: TextStyle(
                color: isSelected ? AppColors.textLight : AppColors.textPrimary,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildRecordCard(PatientRecord record) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Scaffold(
                appBar: AppBar(
                  title: Text(record.title),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textLight,
                ),
                body: PageView.builder(
                  itemCount: record.imageUrls.length,
                  itemBuilder: (context, index) {
                    return InteractiveViewer(
                      child: Image.file(
                        File(record.imageUrls[index]),
                        fit: BoxFit.contain,
                      ),
                    );
                  },
                ),
                backgroundColor: AppColors.scaffoldBackground,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _getRecordTypeIcon(record.recordType),
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      record.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Type: ${record.recordType}',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                'Uploaded by: ${record.uploadedBy}',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                'Date: ${record.uploadDate.toLocal().toShortDateString()}',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 16),
              if (record.imageUrls.isNotEmpty)
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: record.imageUrls.length,
                    itemBuilder: (context, index) {
                      final imageUrl = record.imageUrls[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(imageUrl),
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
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

  IconData _getRecordTypeIcon(String recordType) {
    switch (recordType) {
      case 'X-Ray':
        return Icons.scatter_plot;
      case 'MRI':
        return Icons.medical_services;
      case 'CT Scan':
        return Icons.medical_information;
      case 'Prescription':
        return Icons.description;
      case 'Lab Report':
        return Icons.science;
      default:
        return Icons.folder_open;
    }
  }

  void _showUploadRecordDialog() {
    _titleController.clear();
    _descriptionController.clear();
    setState(() {
      _selectedImages.clear();
      _selectedRecordType = 'X-Ray';
    });

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Upload New Orthodontic Record'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  buildTextField(
                    'Record Title',
                    (value) => _titleController.text = value,
                    controller: _titleController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  buildTextField(
                    'Description (Optional)',
                    (value) => _descriptionController.text = value,
                    controller: _descriptionController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedRecordType,
                    decoration: const InputDecoration(
                      labelText: 'Record Type',
                      border: OutlineInputBorder(),
                    ),
                    items: _recordTypes.map((String type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedRecordType = newValue;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.image),
                    label: const Text('Select Images'),
                  ),
                  const SizedBox(height: 8),
                  _selectedImages.isNotEmpty
                      ? Wrap(
                          spacing: 8.0,
                          runSpacing: 8.0,
                          children: _selectedImages.map((image) {
                            return Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(image.path),
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedImages.remove(image);
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.textPrimary.withValues(
                                          alpha: 0.6,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: AppColors.textLight,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        )
                      : const Text('No images selected'),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _isUploading ? null : _uploadRecord,
              child: _isUploading
                  ? const CircularProgressIndicator()
                  : const Text('Upload'),
            ),
          ],
        );
      },
    );
  }
}

extension DateTimeExtension on DateTime {
  String toShortDateString() {
    return '${month.toString().padLeft(2, '0')}/${day.toString().padLeft(2, '0')}/${year.toString().substring(2)}';
  }
}
