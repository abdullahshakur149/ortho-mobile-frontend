import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:intl/intl.dart';
import 'package:orthorec/apis/tmo_api_service.dart';
import 'package:orthorec/apis/receptionist_api_service.dart';

class AppointmentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> appointment;

  const AppointmentDetailsScreen({super.key, required this.appointment});

  @override
  State<AppointmentDetailsScreen> createState() =>
      _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen> {
  final TextEditingController _notesController = TextEditingController();
  bool _isEditingNotes = false;
  final TmoApiService _tmoApiService = TmoApiService();
  late BuildContext _parentContext;
  Map<String, dynamic>? _patientInfo;
  // ignore: unused_field
  bool _isPatientLoading = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _parentContext = context;
  }

  @override
  void initState() {
    super.initState();

    _notesController.text = widget.appointment['notes'] ?? '';

    // Always try to fetch latest appointment data first to get patientId
    if (widget.appointment['id'] != null) {
      _fetchLatestAppointmentData(widget.appointment['id']).then((_) {
        _fetchPatientInfoIfNeeded();
      });
    } else {
      _resolveAndSetAppointmentId().then((_) {
        _fetchPatientInfoIfNeeded();
      });
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _deleteAppointment() async {
    try {
      final appointmentId =
          widget.appointment['id'] ?? widget.appointment['_id'];
      if (appointmentId == null) {
        throw Exception('Appointment ID is missing');
      }

      final confirmed = await showDialog<bool>(
        context: _parentContext,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          title: const Text('Delete Appointment'),
          content: const Text(
            'Are you sure you want to delete this appointment? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        final success = await _tmoApiService.deleteAppointment(appointmentId);
        if (success && mounted) {
          if (!mounted) return;
          await showDialog(
            context: _parentContext,
            useRootNavigator: true,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('Success'),
              content: const Text('Appointment has been deleted successfully.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(
                        context, true); // Return true to indicate deletion
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      await showDialog(
        context: _parentContext,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: Text('Failed to delete appointment: ${e.toString()}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _updateAppointmentStatus(
    BuildContext context,
    String newStatus, {
    String? rescheduledDate,
    String? rescheduledTime,
  }) async {
    // Check if trying to mark as missed and appointment date hasn't passed
    if (newStatus.toLowerCase() == 'missed') {
      final appointmentDate = DateTime.tryParse(
        widget.appointment['date'] ?? '',
      );
      if (appointmentDate != null) {
        final now = DateTime.now();
        final appointmentDateTime = DateTime(
          appointmentDate.year,
          appointmentDate.month,
          appointmentDate.day,
        );
        final today = DateTime(now.year, now.month, now.day);

        if (appointmentDateTime.isAfter(today)) {
          if (!mounted) return;
          await showDialog(
            context: _parentContext,
            useRootNavigator: true,
            builder: (context) => AlertDialog(
              title: const Text('Cannot Mark as Missed'),
              content: const Text(
                'Cannot mark appointment as missed because the appointment date has not passed yet.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
          return;
        }
      }
    }

    // Only allow valid backend statuses
    String? backendStatus;
    switch (newStatus.toLowerCase()) {
      case 'completed':
        backendStatus = 'completed';
        break;
      case 'missed':
        backendStatus = 'missed';
        break;
      case 'rescheduled':
        backendStatus = 'rescheduled';
        break;
      case 'scheduled':
        backendStatus = 'scheduled';
        break;
      default:
        backendStatus = null;
    }
    if (backendStatus == null) {
      if (!mounted) return;
      await showDialog(
        context: _parentContext,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: const Text('Invalid status update. Please try again.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
    String? appointmentId =
        widget.appointment['id'] ?? widget.appointment['_id'];
    if (appointmentId == null) {
      if (!mounted) return;
      await showDialog(
        context: _parentContext,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: const Text(
            'Appointment ID is missing. Cannot update status.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
    try {
      await _tmoApiService.updateAppointmentStatus(
        appointmentId: appointmentId,
        status: backendStatus,
        rescheduledDate: rescheduledDate,
        rescheduledTime: rescheduledTime,
      );
      debugPrint('Appointment ID: $appointmentId');
      debugPrint('Backend Status: $backendStatus');
      if (!mounted) return;
      await showDialog(
        context: _parentContext,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          title: const Text('Success'),
          content: Text('Appointment marked as $backendStatus'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      await showDialog(
        context: _parentContext,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: const Text('Failed to update status'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      debugPrint('Error: ${e.toString()}');
    }
  }

  Future<void> _saveNotes() async {
    try {
      final result = await _tmoApiService.updateAppointmentNotes(
        appointmentId: widget.appointment['id'] ?? widget.appointment['_id'],
        notes: _notesController.text,
      );
      setState(() {
        _isEditingNotes = false;
        widget.appointment['notes'] = result['notes'];
        widget.appointment['notesUpdatedAt'] = result['notesUpdatedAt'];
      });
      if (!mounted) return;
      await showDialog(
        context: _parentContext,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          title: const Text('Success'),
          content: const Text('Notes saved successfully'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      await showDialog(
        context: _parentContext,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: Text('Failed to save notes: ${e.toString()}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _showStatusUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Appointment Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: const Text('Mark as Completed'),
              onTap: () {
                Navigator.pop(context);
                _updateAppointmentStatus(context, 'Completed');
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel, color: Colors.red),
              title: const Text('Mark as Missed'),
              onTap: () {
                Navigator.pop(context);
                _updateAppointmentStatus(context, 'Missed');
              },
            ),
            ListTile(
              leading: const Icon(Icons.event_repeat, color: Colors.blue),
              title: const Text('Mark as Rescheduled'),
              onTap: () {
                Navigator.pop(context);
                _showRescheduleDialog(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showRescheduleDialog(BuildContext context) {
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Reschedule Appointment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Select New Date'),
                subtitle: Text(
                  DateFormat('MMMM dd, yyyy').format(selectedDate),
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() {
                      selectedDate = date;
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Select New Time'),
                subtitle: Text(selectedTime.format(context)),
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: selectedTime,
                  );
                  if (time != null) {
                    setState(() {
                      selectedTime = time;
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _updateAppointmentStatus(
                  context,
                  'Rescheduled',
                  rescheduledDate:
                      DateFormat('yyyy-MM-dd').format(selectedDate),
                  rescheduledTime: selectedTime.format(context),
                );
              },
              child: const Text('Reschedule'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _resolveAndSetAppointmentId() async {
    try {
      debugPrint('Resolving appointment ID for:');
      debugPrint('date: \\${widget.appointment['date']}');
      debugPrint('time: \\${widget.appointment['time']}');
      debugPrint('patientName: \\${widget.appointment['patientName']}');
      debugPrint('reason: \\${widget.appointment['reason']}');
      final appointments = await _tmoApiService.getAppointments();
      debugPrint('Fetched appointments:');
      for (final apt in appointments) {
        debugPrint(
          'apt: date=\\${apt['date']}, time=\\${apt['time']}, patientName=\\${apt['patientName']}, reason=\\${apt['reason']}, id=\\${apt['id'] ?? apt['_id']}',
        );
      }
      final match = appointments.firstWhere(
        (apt) =>
            apt['date'] == widget.appointment['date'] &&
            apt['time'] == widget.appointment['time'] &&
            apt['patientName'] == widget.appointment['patientName'] &&
            apt['reason'] == widget.appointment['reason'],
        orElse: () => {},
      );
      debugPrint('Match found: \\${match.toString()}');
      if (match.isNotEmpty && (match['id'] != null)) {
        // Now fetch the details to get the real ID
        final details = await _tmoApiService.getAppointmentDetails(match['id']);
        if (details['id'] != null) {
          setState(() {
            widget.appointment['id'] = details['id'];
          });
          debugPrint('Set appointment id to: \\${widget.appointment['id']}');
        } else {
          debugPrint('Details fetch did not return an id.');
        }
      } else {
        debugPrint('No matching appointment found.');
      }
    } catch (e) {
      debugPrint('Failed to resolve appointment ID: \\${e.toString()}');
    }
  }

  Future<void> _fetchLatestAppointmentData(String appointmentId) async {
    try {
      final api = ReceptionistApiService();
      final data = await api.getDetailedAppointmentInfo(appointmentId);
      if (!mounted) return;
      setState(() {
        widget.appointment.clear();
        widget.appointment.addAll(data);
        _notesController.text = widget.appointment['notes'] ?? '';
      });
    } catch (e) {
      // Optionally show a snackbar or ignore
    }
  }

  Future<void> _fetchPatientInfoIfNeeded() async {
    debugPrint('=== _fetchPatientInfoIfNeeded called ===');
    debugPrint('_patientInfo already exists: ${_patientInfo != null}');

    if (_patientInfo != null) {
      debugPrint('Patient info already loaded, returning early');
      return;
    }

    String? patientId = widget.appointment['patientId']?.toString();
    final patient = widget.appointment['patient'];

    debugPrint('Initial patientId: $patientId');
    debugPrint('Initial patient data: $patient');

    // Try to get patientId from patient object if not directly available
    if (patientId == null && patient is Map) {
      patientId = patient['id']?.toString() ?? patient['_id']?.toString();
      debugPrint('Extracted patientId from patient object: $patientId');
    }

    // If we have a patientId, try to fetch from assigned patients first (like TMO dashboard)
    if (patientId != null) {
      debugPrint(
          'Found patientId: $patientId - FETCHING FROM ASSIGNED PATIENTS');
      setState(() => _isPatientLoading = true);
      try {
        // Fetch all assigned patients like in TMO dashboard
        final patientsData = await _tmoApiService.getAssignedPatients();
        debugPrint('Fetched ${patientsData.length} assigned patients');

        // Find the specific patient by ID
        final patientData = patientsData.firstWhere(
          (p) {
            final patientMap = p['patient'];
            if (patientMap == null) return false;
            final pId =
                patientMap['_id']?.toString() ?? patientMap['id']?.toString();
            return pId == patientId;
          },
          orElse: () => {},
        );

        if (patientData.isNotEmpty) {
          debugPrint('Found patient in assigned patients: $patientData');
          final patientMap = patientData['patient'];
          if (patientMap != null) {
            setState(() {
              _patientInfo = {
                'name': patientMap['fullName'] ??
                    patientMap['name'] ??
                    'Unknown Patient',
                'phoneNumber': patientMap['phoneNumber'] ?? 'N/A',
                'email': patientMap['email'] ?? 'N/A',
                'gender': patientMap['gender'] ?? 'N/A',
                'dateOfBirth':
                    patientMap['dateOfBirth'] ?? patientMap['dob'] ?? 'N/A',
                'address': patientMap['address'] ?? 'N/A',
              };
            });
            debugPrint(
                'Set patient info from assigned patients: $_patientInfo');
            setState(() => _isPatientLoading = false);
            return;
          }
        }

        debugPrint(
            'Patient not found in assigned patients, trying direct API call');
        // Fallback to direct API call
        final data = await _tmoApiService.getPatientDetails(patientId);
        debugPrint('Direct API response: $data');
        setState(() {
          _patientInfo = data;
        });
        debugPrint('Fetched patient info from direct API: $_patientInfo');
        setState(() => _isPatientLoading = false);
        return;
      } catch (e) {
        debugPrint('Error fetching patient info: ${e.toString()}');
        // Continue to fallback below
      } finally {
        setState(() => _isPatientLoading = false);
      }
    }

    // Fallback to basic appointment data
    debugPrint('Using fallback to basic appointment data');
    final basicPatientInfo = {
      'name': widget.appointment['patientName']?.toString(),
      'phoneNumber': widget.appointment['phoneNumber']?.toString(),
      'email': widget.appointment['email']?.toString(),
      'gender': widget.appointment['gender']?.toString(),
      'dateOfBirth': widget.appointment['dateOfBirth']?.toString(),
    };

    if (basicPatientInfo.values.any((value) => value != null)) {
      debugPrint(
          'Using basic patient info from appointment: $basicPatientInfo');
      setState(() {
        _patientInfo = basicPatientInfo;
      });
    } else {
      debugPrint('No patient info available at all');
      setState(() {
        _patientInfo = null;
      });
    }
  }

  static Color _getStatusColor(String? status) {
    if (status == null) {
      return AppColors.grey; // Default color for null status
    }
    switch (status.toLowerCase()) {
      case 'scheduled':
        return AppColors.blue;
      case 'completed':
        return AppColors.green;
      case 'missed':
        return AppColors.deepOrange;
      case 'rescheduled':
        return AppColors.blueAccent;
      default:
        return AppColors.grey;
    }
  }

  String? _formatDate(dynamic dateValue) {
    if (dateValue == null) return null;

    DateTime? date;
    if (dateValue is DateTime) {
      date = dateValue;
    } else if (dateValue is String) {
      date = DateTime.tryParse(dateValue);
    }

    return date != null ? DateFormat('MMM dd, yyyy').format(date) : null;
  }

  Widget _buildTMOInfoCard(ThemeData theme) {
    final tmo = widget.appointment['tmo'] ?? {};
    if (tmo == null || tmo.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.medical_services,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TMO Information',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Medical Officer Details',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow(theme, 'Name', tmo['name']?.toString() ?? 'N/A'),
            _buildInfoRow(
              theme,
              'Specialization',
              tmo['specialization']?.toString() ?? 'N/A',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreatedByCard(ThemeData theme) {
    final createdBy = widget.appointment['createdBy'] ?? {};
    if (createdBy == null || createdBy.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.person_add,
                    color: AppColors.secondary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Created By',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Appointment Creator',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow(
              theme,
              'Name',
              createdBy['name']?.toString() ?? 'N/A',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Column(
        children: [
          // Hero Section
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primary.withValues(alpha: 0.8),
                  AppColors.secondary,
                ],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withValues(alpha: 0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.onPrimary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: AppColors.onPrimary,
                              size: 20,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Appointment Details',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.onPrimary,
                                  fontSize: 20,
                                ),
                              ),
                              Text(
                                'View and manage appointment information',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.onPrimary
                                      .withValues(alpha: 0.8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.onPrimary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.calendar_today,
                            color: AppColors.onPrimary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Status and Time Display
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.onPrimary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.onPrimary.withValues(alpha: 0.15),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                widget.appointment['status'] as String?,
                              ).withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              widget.appointment['status']
                                  .toString()
                                  .toUpperCase(),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.onPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    widget.appointment['time']?.toString() ??
                                        'No time specified',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.onPrimary,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _formatDate(widget.appointment['date']) ??
                                        'No date specified',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.onPrimary,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'Appointment Time',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.onPrimary
                                      .withValues(alpha: 0.7),
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Content Section
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAppointmentInfoCard(theme),
                  const SizedBox(height: 16),
                  _buildTMOInfoCard(theme),
                  const SizedBox(height: 16),
                  _buildCreatedByCard(theme),
                  const SizedBox(height: 16),
                  _buildNotesCard(theme),
                  const SizedBox(height: 24),
                  _buildActionButtons(context, theme),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentInfoCard(ThemeData theme) {
    final dateValue = widget.appointment['date'];
    DateTime? date;
    if (dateValue is DateTime) {
      date = dateValue;
    } else if (dateValue is String) {
      date = DateTime.tryParse(dateValue);
    }
    final formattedDate =
        date != null ? DateFormat('MMMM dd, yyyy').format(date) : 'N/A';

    // Get patient name and ID
    String patientName = 'Unknown Patient';
    String patientId = 'N/A';

    // Try to get patient name from multiple sources
    if (_patientInfo != null && _patientInfo is Map) {
      patientName =
          (_patientInfo as Map)['name']?.toString() ?? 'Unknown Patient';
    } else {
      patientName =
          widget.appointment['patientName']?.toString() ?? 'Unknown Patient';
    }

    // Get patient ID
    patientId = widget.appointment['patientId']?.toString() ??
        widget.appointment['patient']?['_id']?.toString() ??
        widget.appointment['patient']?['id']?.toString() ??
        'N/A';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Appointment Information',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Schedule and details',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow(theme, 'Patient Name', patientName),
            _buildInfoRow(theme, 'Patient ID', patientId),
            _buildInfoRow(
              theme,
              'Status',
              widget.appointment['status'].toString().toUpperCase(),
            ),
            _buildInfoRow(theme, 'Date', formattedDate),
            _buildInfoRow(theme, 'Time', widget.appointment['time'] ?? 'N/A'),
            _buildInfoRow(
              theme,
              'Reason',
              widget.appointment['reason'] ?? 'No reason provided',
            ),
            _buildInfoRow(
              theme,
              'Created At',
              widget.appointment['createdAt']?.toString() ?? 'N/A',
            ),
            if (widget.appointment['rescheduledDate'] != null)
              _buildInfoRow(
                theme,
                'Rescheduled Date',
                widget.appointment['rescheduledDate'].toString(),
              ),
            if (widget.appointment['rescheduledTime'] != null)
              _buildInfoRow(
                theme,
                'Rescheduled Time',
                widget.appointment['rescheduledTime'].toString(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesCard(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Appointment Notes',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Medical notes and observations',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!_isEditingNotes)
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.edit,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _isEditingNotes = true;
                        });
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (_isEditingNotes) ...[
              TextField(
                controller: _notesController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Enter appointment notes...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.inputBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isEditingNotes = false;
                        _notesController.text =
                            widget.appointment['notes'] ?? '';
                      });
                    },
                    style: TextButton.styleFrom(
                      foregroundColor:
                          AppColors.onSurface.withValues(alpha: 0.6),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _saveNotes,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Save Notes'),
                  ),
                ],
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.inputBorder.withValues(alpha: 0.3)),
                ),
                child: Text(
                  widget.appointment['notes'] ?? 'No notes available',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              if (widget.appointment['notesUpdatedAt'] != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 16,
                      color: AppColors.onSurface.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Last updated: ${DateFormat('MMM dd, yyyy h:mm a').format(DateTime.parse(widget.appointment['notesUpdatedAt']))}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurface.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Update Status Section
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Update Status',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Change appointment status',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showStatusUpdateDialog(context),
              icon: const Icon(Icons.update),
              label: const Text('Update Appointment Status'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ),

          // Delete Button Section
          const SizedBox(height: 5),
          const Divider(),
          const SizedBox(height: 5),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _deleteAppointment,
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              label: const Text(
                'Delete Appointment',
                style: TextStyle(color: Colors.red),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Colors.red, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
