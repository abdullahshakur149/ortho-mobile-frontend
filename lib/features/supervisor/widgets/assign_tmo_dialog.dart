import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/features/tmo/models/tmo.dart';
import 'package:orthorec/features/tmo/models/tmo_model.dart';
import 'package:orthorec/features/patient/domain/entities/patient.dart';
import 'package:orthorec/features/auth/models/user_model.dart';

class AssignTMODialog extends StatefulWidget {
  final Patient patient;
  final List<TMO> availableTMOs;
  final Function(String tmoId, String patientId) onAssign;
  final bool isLoading;
  final Map<String, int>? tmoPatientCounts;

  const AssignTMODialog({
    super.key,
    required this.patient,
    required this.availableTMOs,
    required this.onAssign,
    required this.isLoading,
    this.tmoPatientCounts,
  });

  @override
  State<AssignTMODialog> createState() => _AssignTMODialogState();
}

class _AssignTMODialogState extends State<AssignTMODialog> {
  TMO? _selectedTMOForDialog;

  @override
  void initState() {
    super.initState();
    // Pre-select current TMO if patient is already assigned
    if (widget.patient.isAssigned && widget.patient.assignedTMOId != null) {
      _selectedTMOForDialog = widget.availableTMOs.firstWhere(
        (tmo) => tmo.user.id == widget.patient.assignedTMOId,
        orElse: () => widget.availableTMOs.first,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isReassignment =
        widget.patient.isAssigned && widget.patient.assignedTMOId != null;
    final currentTMO = widget.availableTMOs.firstWhere(
      (tmo) => tmo.user.id == widget.patient.assignedTMOId,
      orElse: () => TMO.fromUserAndTmoModel(
        User(
            id: '',
            name: 'Unknown',
            email: '',
            password: '',
            role: 'tmo',
            phoneNumber: '',
            isActive: true),
        TmoModel(
            tmoId: '',
            status: TMOStatus.free,
            assignedPatientId: null,
            assignedPatientName: null),
        status: TMOStatus.free,
      ),
    );

    return ConstrainedBox(
      constraints:
          BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 10,
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Text(
          isReassignment
              ? 'Reassign ${widget.patient.name}'
              : 'Assign TMO to ${widget.patient.name}',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        content: ConstrainedBox(
          constraints:
              BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Show current assignment if patient is already assigned
              if (isReassignment) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.warning,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Current Assignment',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.warning,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.patient.name} is currently assigned to ${currentTMO.name}',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              if (widget.availableTMOs.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'No available TMOs to assign currently.',
                    style: TextStyle(
                      color: AppColors.error,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              else ...[
                Text(
                  isReassignment ? 'Select new TMO:' : 'Select TMO:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<TMO>(
                  value: _selectedTMOForDialog,
                  hint:
                      Text(isReassignment ? 'Select new TMO' : 'Select a TMO'),
                  isExpanded: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.primary,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.grey400,
                        width: 1,
                      ),
                    ),
                  ),
                  items: widget.availableTMOs.map((tmo) {
                    final patientCount =
                        widget.tmoPatientCounts?[tmo.user.id] ?? 0;
                    final isCurrentlyAssigned = patientCount > 0;
                    final isCurrentTMO =
                        tmo.user.id == widget.patient.assignedTMOId;

                    return DropdownMenuItem<TMO>(
                      value: tmo,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Text(
                                            tmo.name,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              color: isCurrentTMO
                                                  ? AppColors.warning
                                                  : AppColors.textPrimary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                          Text(
                                            isCurrentlyAssigned
                                                ? '($patientCount patient${patientCount > 1 ? 's' : ''} assigned)'
                                                : '(No patients assigned)',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: isCurrentlyAssigned
                                                  ? AppColors.success
                                                  : AppColors.textSecondary,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isCurrentTMO)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.warning
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Current',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.warning,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (isCurrentlyAssigned && !isCurrentTMO)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$patientCount',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.success,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (TMO? newValue) {
                    setState(() {
                      _selectedTMOForDialog = newValue;
                    });
                  },
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.onSurface,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _handleAssign,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isReassignment ? AppColors.warning : AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 3,
            ),
            child: widget.isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.textLight),
                    ),
                  )
                : Text(isReassignment ? 'Reassign' : 'Assign'),
          ),
        ],
      ),
    );
  }

  void _handleAssign() {
    if (_selectedTMOForDialog == null ||
        _selectedTMOForDialog!.user.id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a TMO'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final patientId = widget.patient.id;
    final tmoId =
        _selectedTMOForDialog!.user.id; // Use user.id instead of id getter

    if (patientId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid patient ID. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    widget.onAssign(tmoId, patientId);
    Navigator.of(context).pop();
  }
}
