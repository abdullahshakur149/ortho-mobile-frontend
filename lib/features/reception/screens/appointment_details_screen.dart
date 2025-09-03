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
  final TmoApiService _tmoApiService = TmoApiService();
  final ReceptionistApiService _receptionistApiService =
      ReceptionistApiService();

  Map<String, dynamic>? _patientInfo;
  Map<String, dynamic>? _tmoInfo;
  bool _isPatientLoading = false;
  bool _isTMOLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void initState() {
    super.initState();
    _notesController.text = widget.appointment['notes'] ?? '';
    if (widget.appointment['id'] != null) {
      _fetchLatestAppointmentData(widget.appointment['id']);
    } else {
      _resolveAndSetAppointmentId();
    }
    _fetchPatientInfoIfNeeded();
    _fetchTMOInfoIfNeeded();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _resolveAndSetAppointmentId() async {
    try {
      final appointments = await _tmoApiService.getAppointments();
      final match = appointments.firstWhere(
        (apt) =>
            apt['date'] == widget.appointment['date'] &&
            apt['time'] == widget.appointment['time'] &&
            apt['patientName'] == widget.appointment['patientName'] &&
            apt['reason'] == widget.appointment['reason'],
        orElse: () => {},
      );
      if (match.isNotEmpty && (match['id'] != null)) {
        // Now fetch the details to get the real ID
        final details = await _tmoApiService.getAppointmentDetails(match['id']);
        if (details['id'] != null) {
          setState(() {
            widget.appointment['id'] = details['id'];
          });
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
    if (_patientInfo != null) return;
    String? patientId = widget.appointment['patientId']?.toString();
    final patient = widget.appointment['patient'];
    if (patientId == null && patient is Map) {
      patientId = patient['id']?.toString() ?? patient['_id']?.toString();
    }
    if (patientId == null) return;
    setState(() => _isPatientLoading = true);
    try {
      final data = await _receptionistApiService.getPatientDetails(patientId);
      setState(() {
        _patientInfo = data;
      });
    } catch (e) {
      setState(() {
        _patientInfo = null;
      });
    } finally {
      setState(() => _isPatientLoading = false);
    }
  }

  Future<void> _fetchTMOInfoIfNeeded() async {
    if (_tmoInfo != null) return;
    String? tmoId;
    final tmo = widget.appointment['tmo'];
    if (tmo is Map && tmo['id'] != null) {
      tmoId = tmo['id'].toString();
    } else if (widget.appointment['tmoId'] != null) {
      tmoId = widget.appointment['tmoId'].toString();
    } else if (_patientInfo != null && _patientInfo!['assignedTMOId'] != null) {
      tmoId = _patientInfo!['assignedTMOId'].toString();
    } else if (widget.appointment['assignedTMOId'] != null) {
      tmoId = widget.appointment['assignedTMOId'].toString();
    }
    if (tmoId == null) return;
    setState(() => _isTMOLoading = true);
    try {
      final tmoGroups = await _receptionistApiService.getTmosWithPatients();
      final tmo = tmoGroups.firstWhere(
        (t) =>
            t['tmo']?['_id']?.toString() == tmoId ||
            t['tmo']?['id']?.toString() == tmoId,
        orElse: () => <String, dynamic>{},
      );
      setState(() {
        _tmoInfo = tmo.isNotEmpty ? tmo['tmo'] : null;
      });
    } catch (e) {
      setState(() {
        _tmoInfo = null;
      });
    } finally {
      setState(() => _isTMOLoading = false);
    }
  }

  static Color _getStatusColor(String? status) {
    if (status == null) {
      return AppColors.grey; // Default color for null status
    }
    switch (status.toLowerCase()) {
      case 'scheduled':
        return AppColors.blue;
      case 'confirmed':
        return AppColors.success;
      case 'missed':
        return AppColors.deepOrange;
      case 'rescheduled':
        return AppColors.blueAccent;
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      case 'pending':
        return AppColors.warning;
      default:
        return AppColors.grey;
    }
  }

  String _formatAppointmentDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      if (date is DateTime) {
        return DateFormat('MMMM dd, yyyy').format(date);
      } else if (date is String) {
        final parsedDate = DateTime.parse(date);
        return DateFormat('MMMM dd, yyyy').format(parsedDate);
      }
    } catch (e) {
      return 'Invalid Date';
    }
    return 'N/A';
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      if (date is DateTime) {
        return DateFormat('MMM dd, yyyy').format(date);
      } else if (date is String) {
        final parsedDate = DateTime.parse(date);
        return DateFormat('MMM dd, yyyy').format(parsedDate);
      }
    } catch (e) {
      return 'Invalid Date';
    }
    return 'N/A';
  }

  String _formatDateTime(dynamic dateTime) {
    if (dateTime == null) return 'N/A';
    try {
      if (dateTime is DateTime) {
        return DateFormat('MMM dd, yyyy h:mm a').format(dateTime);
      } else if (dateTime is String) {
        final parsedDateTime = DateTime.parse(dateTime);
        return DateFormat('MMM dd, yyyy h:mm a').format(parsedDateTime);
      }
    } catch (e) {
      return 'Invalid Date/Time';
    }
    return 'N/A';
  }

  String _calculateAge(dynamic dob) {
    if (dob == null) return 'N/A';
    try {
      DateTime birthDate;
      if (dob is DateTime) {
        birthDate = dob;
      } else if (dob is String) {
        birthDate = DateTime.parse(dob);
      } else {
        return 'N/A';
      }

      final now = DateTime.now();
      int age = now.year - birthDate.year;
      if (now.month < birthDate.month ||
          (now.month == birthDate.month && now.day < birthDate.day)) {
        age--;
      }
      return '$age years';
    } catch (e) {
      return 'N/A';
    }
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
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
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
                                widget.appointment['patientName'] ??
                                    'Patient Appointment',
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
                    // Status Summary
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
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Date',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: AppColors.onPrimary
                                            .withValues(alpha: 0.7),
                                        fontSize: 10,
                                      ),
                                    ),
                                    Text(
                                      _formatAppointmentDate(
                                          widget.appointment['date']),
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: AppColors.onPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Time',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: AppColors.onPrimary
                                            .withValues(alpha: 0.7),
                                        fontSize: 10,
                                      ),
                                    ),
                                    Text(
                                      widget.appointment['time']?.toString() ??
                                          'No time',
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: AppColors.onPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color:
                                  _getStatusColor(widget.appointment['status'])
                                      .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getStatusColor(
                                        widget.appointment['status'])
                                    .withValues(alpha: 0.4),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _getStatusColor(
                                          widget.appointment['status'])
                                      .withValues(alpha: 0.2),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(
                                        widget.appointment['status']),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: _getStatusColor(
                                                widget.appointment['status'])
                                            .withValues(alpha: 0.5),
                                        blurRadius: 2,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  widget.appointment['status']
                                          ?.toString()
                                          .toUpperCase() ??
                                      'UNKNOWN',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: _getStatusColor(
                                        widget.appointment['status']),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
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
                  _buildPatientInfoCard(theme),
                  const SizedBox(height: 16),
                  _buildTMOInfoCard(theme),
                  const SizedBox(height: 16),
                  _buildCreatedByCard(theme),
                  const SizedBox(height: 16),
                  _buildNotesCard(theme),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentInfoCard(ThemeData theme) {
    return Container(
      width: double.infinity,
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
                    Icons.calendar_today,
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
                        'Appointment Information',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Schedule & Details',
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
            _buildInfoRow(theme, 'Status',
                widget.appointment['status']?.toString() ?? 'N/A'),
            _buildInfoRow(
                theme, 'Date', _formatDate(widget.appointment['date'])),
            _buildInfoRow(theme, 'Time', widget.appointment['time'] ?? 'N/A'),
            _buildInfoRow(theme, 'Reason',
                widget.appointment['reason'] ?? 'No reason provided'),
            _buildInfoRow(theme, 'Created At',
                _formatDateTime(widget.appointment['createdAt'])),
            if (widget.appointment['rescheduledDate'] != null)
              _buildInfoRow(theme, 'Rescheduled Date',
                  _formatDate(widget.appointment['rescheduledDate'])),
            if (widget.appointment['rescheduledTime'] != null)
              _buildInfoRow(theme, 'Rescheduled Time',
                  widget.appointment['rescheduledTime'].toString()),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientInfoCard(ThemeData theme) {
    if (_isPatientLoading) {
      return Container(
        width: double.infinity,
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
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    final patient = _patientInfo ?? widget.appointment['patient'];
    final patientName = (patient is Map &&
            (patient['fullName'] != null || patient['name'] != null))
        ? (patient['fullName']?.toString() ??
            patient['name']?.toString() ??
            'Unknown Patient')
        : (widget.appointment['patientName']?.toString() ?? 'Unknown Patient');
    final gender = (patient is Map && patient['gender'] != null)
        ? patient['gender'].toString()
        : (widget.appointment['gender']?.toString() ?? 'N/A');
    final contact = (patient is Map && patient['phoneNumber'] != null)
        ? patient['phoneNumber'].toString()
        : (widget.appointment['phoneNumber']?.toString() ?? 'N/A');
    final email = (patient is Map && patient['email'] != null)
        ? patient['email'].toString()
        : (widget.appointment['email']?.toString() ?? 'N/A');
    final dob = (patient is Map &&
            (patient['dateOfBirth'] != null || patient['dob'] != null))
        ? (patient['dateOfBirth']?.toString() ??
            patient['dob']?.toString() ??
            'N/A')
        : (widget.appointment['dateOfBirth']?.toString() ?? 'N/A');

    return Container(
      width: double.infinity,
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
                    Icons.person,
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
                        'Patient Information',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Personal Details',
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
            _buildInfoRow(theme, 'Name', patientName),
            _buildInfoRow(theme, 'Gender', gender),
            _buildInfoRow(theme, 'Contact', contact),
            _buildInfoRow(theme, 'Email', email),
            _buildInfoRow(theme, 'Age', _calculateAge(dob)),
            _buildInfoRow(theme, 'Date of Birth', _formatDate(dob)),
          ],
        ),
      ),
    );
  }

  Widget _buildTMOInfoCard(ThemeData theme) {
    if (_isTMOLoading) {
      return Container(
        width: double.infinity,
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
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    final tmo = _tmoInfo ?? widget.appointment['tmo'];
    final tmoName =
        (tmo is Map && (tmo['fullName'] != null || tmo['name'] != null))
            ? (tmo['fullName']?.toString() ?? tmo['name']?.toString() ?? 'N/A')
            : (widget.appointment['tmoName']?.toString() ?? 'N/A');
    final specialization = (tmo is Map && tmo['specialization'] != null)
        ? tmo['specialization'].toString()
        : (widget.appointment['tmoSpecialization']?.toString() ?? 'N/A');
    if (tmo == null ||
        (tmo is Map && tmo.isEmpty) ||
        (tmo is! Map && tmo.toString().isEmpty)) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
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
            _buildInfoRow(theme, 'Name', tmoName),
            _buildInfoRow(theme, 'Specialization', specialization),
          ],
        ),
      ),
    );
  }

  Widget _buildCreatedByCard(ThemeData theme) {
    final createdBy = widget.appointment['createdBy'] ?? {};
    if (createdBy == null ||
        (createdBy is Map && createdBy.isEmpty) ||
        (createdBy is! Map && createdBy.toString().isEmpty)) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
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
                    Icons.person_add,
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
              (createdBy is Map && createdBy['fullName'] != null)
                  ? createdBy['fullName'].toString()
                  : (createdBy is Map && createdBy['name'] != null)
                      ? createdBy['name'].toString()
                      : (createdBy?.toString() ?? 'N/A'),
            ),
            _buildInfoRow(
              theme,
              'ID',
              (createdBy is Map && createdBy['id'] != null)
                  ? createdBy['id'].toString()
                  : (createdBy is Map && createdBy['_id'] != null)
                      ? createdBy['_id'].toString()
                      : 'N/A',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesCard(ThemeData theme) {
    return Container(
      width: double.infinity,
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
                    Icons.note,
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
                        'Appointment Notes',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Medical Notes & Comments',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
}
