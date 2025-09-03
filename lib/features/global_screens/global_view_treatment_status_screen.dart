import 'package:flutter/material.dart';
import 'package:orthorec/apis/tmo_api_service.dart';
import 'package:flutter/scheduler.dart';
import 'package:orthorec/ui/colors/colors.dart';

class GlobalViewTreatmentStatusScreen extends StatefulWidget {
  final String? patientId;

  const GlobalViewTreatmentStatusScreen({Key? key, this.patientId})
      : super(key: key);

  @override
  State<GlobalViewTreatmentStatusScreen> createState() =>
      _GlobalViewTreatmentStatusScreenState();
}

class _GlobalViewTreatmentStatusScreenState
    extends State<GlobalViewTreatmentStatusScreen> {
  final _searchController = TextEditingController();

  // API patient data and loading state
  Map<String, dynamic>? _patientApiData;
  bool _isLoading = false;
  String? _error;

  // Add this list for status options
  final List<String> _statusOptions = ['Active', 'Pending', 'Discharged'];

  @override
  void initState() {
    super.initState();
    if (widget.patientId != null) {
      _fetchPatientData();
    } // else: do nothing, or you can show a message
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchPatientData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final tmoApi = TmoApiService();
      final data = await tmoApi.getPatientDetailsDetailed(widget.patientId!);
      setState(() {
        _patientApiData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading patient data: \\${e.toString()}';
        _isLoading = false;
      });
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(_error!)));
        }
      });
    }
  }

  Future<void> _updatePatientStatus(String newStatus) async {
    if (widget.patientId == null) return;
    setState(() => _isLoading = true);
    try {
      final tmoApi = TmoApiService();
      await tmoApi.updatePatientStatus(
        patientId: widget.patientId!,
        status: newStatus,
      );
      if (mounted) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Patient status updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        });
      }
      await _fetchPatientData(); // Refresh data
    } catch (e) {
      if (mounted) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error updating status: \\${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.patientId != null) {
      if (_isLoading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (_error != null) {
        return Scaffold(body: Center(child: Text(_error!)));
      }
      if (_patientApiData == null) {
        return const Scaffold(
          body: Center(child: Text('No patient data found.')),
        );
      }
      return _buildPatientViewApi(_patientApiData!);
    }
    // If no patientId, show a placeholder
    return const Scaffold(body: Center(child: Text('No patient selected.')));
  }

  Widget _buildPatientViewApi(Map<String, dynamic> patientData) {
    final personalInfo = patientData['personalInfo'] ?? {};
    final treatmentStatus = patientData['treatmentStatus'] ?? {};
    final status = _statusOptions.contains(treatmentStatus['status'])
        ? treatmentStatus['status']
        : _statusOptions.first;

    // Handle both treatment history formats - from treatmentStatus.history or directly in treatmentStatus
    List<dynamic> history = [];
    if (treatmentStatus['history'] != null) {
      history =
          treatmentStatus['history'] is List ? treatmentStatus['history'] : [];
    } else if (treatmentStatus['treatments'] != null) {
      // Alternative format where treatments are directly in treatmentStatus
      history = treatmentStatus['treatments'] is List
          ? treatmentStatus['treatments']
          : [];
    }

    // Ensure we have a list of appointments
    final appointments = patientData['appointments'] is List
        ? patientData['appointments'] as List
        : [];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchPatientData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroSection(personalInfo, status),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHistoryCard(history),
                          const SizedBox(height: 24),
                          _buildAppointmentsCard(appointments),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading
            ? null
            : () async {
                String selectedStatus = status;
                final result = await showDialog<String>(
                  context: context,
                  builder: (context) {
                    String tempStatus = selectedStatus;
                    return AlertDialog(
                      title: const Text('Update Patient Status'),
                      content: StatefulBuilder(
                        builder: (context, setState) {
                          return DropdownButtonFormField<String>(
                            value: tempStatus,
                            items: _statusOptions
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => tempStatus = val);
                            },
                          );
                        },
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, tempStatus),
                          child: const Text('Update'),
                        ),
                      ],
                    );
                  },
                );
                if (result != null && result != status) {
                  await _updatePatientStatus(result);
                }
              },
        icon: const Icon(Icons.edit, color: AppColors.textLight),
        backgroundColor: AppColors.primary,
        label: const Text(
          'Update Status',
          style: TextStyle(color: AppColors.textLight),
        ),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildHeroSection(Map<String, dynamic> personalInfo, String status) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.gradientPrimary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            20, MediaQuery.of(context).padding.top + 20, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.white),
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Back',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Treatment Progress',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.white.withValues(alpha: 0.8),
                              fontSize: 14,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        personalInfo['name'] ?? 'Unknown Patient',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(status),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildInfoChip(
                    Icons.person,
                    'Gender: ${personalInfo['gender'] ?? 'N/A'}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoChip(
                    Icons.cake,
                    'Age: ${personalInfo['dob'] != null ? _calculateAge(DateTime.parse(personalInfo['dob'])).toString() : 'N/A'}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time,
                    color: AppColors.white.withValues(alpha: 0.8),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Last updated: ${DateTime.now().toString().substring(11, 16)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.white),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.white,
                    fontSize: 12,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(List history) {
    // If history is empty, check if we have any treatment data in a different format
    if (history.isEmpty) {
      // Look for treatment data in alternative formats
      if (_patientApiData?['treatmentStatus'] is Map) {
        final treatmentStatus = _patientApiData!['treatmentStatus'];

        // Check if we have treatment data in a different format
        if (treatmentStatus['treatments'] is List &&
            (treatmentStatus['treatments'] as List).isNotEmpty) {
          history = treatmentStatus['treatments'] as List;
        }
        // If we still don't have history, try to create a history item from the main status
        else if (treatmentStatus['status'] != null) {
          history = [
            {
              'status': treatmentStatus['status'],
              'date': treatmentStatus['updatedAt'] ?? 'Recent',
              'notes': 'Current treatment status: ${treatmentStatus['status']}'
            }
          ];
        }
      }
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: AppColors.primary, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Treatment History',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (history.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.history,
                        color: AppColors.grey,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No treatment history available',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Treatment history will appear here when available',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary
                                  .withValues(alpha: 0.7),
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              ...history.map<Widget>((item) {
                // Handle different possible field names for status, date, and notes
                final histStatus = _getValueFromMap(
                    item, ['status', 'treatmentStatus'], 'Unknown');
                final histDate = _getValueFromMap(
                    item, ['date', 'createdAt', 'updatedAt'], 'No date');
                final histNotes = _getValueFromMap(
                    item,
                    ['notes', 'description', 'treatmentNotes', 'details'],
                    'No additional details available');

                return _buildHistoryItem(
                  status: histStatus.toString(),
                  date: _formatDate(histDate.toString()),
                  notes: histNotes.toString(),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  // Helper method to get a value from a map with multiple possible keys
  dynamic _getValueFromMap(
      Map map, List<String> possibleKeys, dynamic defaultValue) {
    for (var key in possibleKeys) {
      if (map[key] != null) return map[key];
    }
    return defaultValue;
  }

  // Helper method to format date strings
  String _formatDate(String dateString) {
    if (dateString.isEmpty) return 'No date';

    try {
      final date = DateTime.tryParse(dateString);
      if (date == null) return dateString; // Return original if parsing fails

      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ' +
          '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString; // Return original if any error occurs
    }
  }

  int _calculateAge(DateTime birthDate) {
    DateTime currentDate = DateTime.now();
    int age = currentDate.year - birthDate.year;
    int month1 = currentDate.month;
    int month2 = birthDate.month;
    if (month2 > month1) {
      age--;
    } else if (month1 == month2) {
      int day1 = currentDate.day;
      int day2 = birthDate.day;
      if (day2 > day1) {
        age--;
      }
    }
    return age;
  }

  Widget _buildStatusChip(String status) {
    Color statusColor;
    Color backgroundColor;

    switch (status.toLowerCase()) {
      case 'active':
        statusColor = AppColors.white;
        backgroundColor = AppColors.success;
        break;
      case 'pending':
        statusColor = AppColors.white;
        backgroundColor = AppColors.warning;
        break;
      case 'discharged':
        statusColor = AppColors.white;
        backgroundColor = AppColors.primary;
        break;
      default:
        statusColor = AppColors.white;
        backgroundColor = AppColors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem({
    required String status,
    required String date,
    required String notes,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusChip(status),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: TextStyle(color: AppColors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  notes,
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentsCard(List appointments) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today, color: AppColors.primary, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Previous Appointments',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (appointments.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_busy,
                        color: AppColors.grey,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No previous appointments available',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...appointments.map((apt) {
                final date = apt['date']?.toString() ?? '';
                final time = apt['time']?.toString() ?? '';
                final status = apt['status']?.toString() ?? '';
                final reason = apt['reason']?.toString() ?? '';
                return _buildAppointmentItem(
                  date: date,
                  time: time,
                  status: status,
                  reason: reason,
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentItem({
    required String date,
    required String time,
    required String status,
    required String reason,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.event, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      date,
                      style: TextStyle(color: AppColors.grey, fontSize: 12),
                    ),
                    if (time.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(
                        time,
                        style: TextStyle(color: AppColors.grey, fontSize: 12),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      status,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                if (reason.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    reason,
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
