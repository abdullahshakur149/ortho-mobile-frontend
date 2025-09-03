import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/features/tmo/models/tmo_model.dart';
import 'package:orthorec/features/tmo/models/tmo.dart';
import 'package:orthorec/features/supervisor/domain/repositories/supervisor_repository.dart';
import 'package:orthorec/features/supervisor/data/repositories/supervisor_repository_impl.dart';
import 'package:orthorec/features/patient/domain/entities/patient.dart';
import 'package:orthorec/features/auth/models/user_model.dart';
import 'package:dio/dio.dart';
import '../widgets/assign_tmo_dialog.dart';

class AssignPatientsScreen extends StatefulWidget {
  const AssignPatientsScreen({super.key});

  @override
  State<AssignPatientsScreen> createState() => _AssignPatientsScreenState();
}

class _AssignPatientsScreenState extends State<AssignPatientsScreen>
    with SingleTickerProviderStateMixin {
  final SupervisorRepository _supervisorRepository =
      SupervisorRepositoryImpl(Dio());

  List<TMO> _assignedTMOs = [];
  List<TMO> _unassignedTMOs = [];
  List<Patient> _assignedPatients = [];
  List<Patient> _unassignedPatients = [];
  bool _isLoading = true;
  String? _error;

  late TabController _tabController;
  int _selectedPatientFilter = 0; // 0: Unassigned, 1: Assigned
  int _selectedTMOFilter = 0; // 0: Unassigned, 1: Assigned

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          // Reset filters when tab changes
          _selectedPatientFilter = 0;
          _selectedTMOFilter = 0;
        });
      }
    });
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load TMOs
      final allTMOs = await _supervisorRepository.getAvailableTMOs();

      // Load Patients
      final allPatients = await _supervisorRepository.getPatients();

      // Clear existing lists
      _unassignedTMOs.clear();
      _assignedTMOs.clear();
      _unassignedPatients.clear();
      _assignedPatients.clear();

      // Sort TMOs
      for (var tmo in allTMOs) {
        if (tmo.isAssigned) {
          _assignedTMOs.add(tmo);
        } else {
          _unassignedTMOs.add(tmo);
        }
      }

      // Sort Patients based on isAssigned field from API
      for (var patient in allPatients) {
        final isAssigned = patient.isAssigned;

        if (isAssigned) {
          _assignedPatients.add(patient);
        } else {
          _unassignedPatients.add(patient);
        }
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
          // Force UI update
          _selectedPatientFilter = _selectedPatientFilter;
          _selectedTMOFilter = _selectedTMOFilter;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleAssignment(String tmoId, String patientId) async {
    if (!mounted) return;

    try {
      if (tmoId.isEmpty || patientId.isEmpty) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid TMO or Patient ID. Please try again.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      // Find the patient
      final patient = [..._unassignedPatients, ..._assignedPatients]
          .firstWhere((p) => p.id == patientId);

      // Check if this is a reassignment
      final isReassignment =
          patient.assignedTMOId != null && patient.assignedTMOId != tmoId;
      String? oldTmoName;

      // If patient is already assigned to a different TMO, we need to handle the old assignment
      if (isReassignment) {
        // Find the old TMO and remove this patient from their assignment
        final oldTMO = _assignedTMOs.firstWhere(
          (t) => t.user.id == patient.assignedTMOId,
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

        oldTmoName = oldTMO.name;

        if (oldTMO.user.id.isNotEmpty) {
          // Check if old TMO has other patients assigned
          final otherAssignedPatients = _assignedPatients
              .where(
                  (p) => p.assignedTMOId == oldTMO.user.id && p.id != patientId)
              .toList();

          if (otherAssignedPatients.isEmpty) {
            // If no other patients, move TMO back to unassigned
            setState(() {
              _assignedTMOs.removeWhere((t) => t.user.id == oldTMO.user.id);
              _unassignedTMOs.add(TMO.fromUserAndTmoModel(
                oldTMO.user,
                oldTMO.tmoInfo,
                status: TMOStatus.free,
                isAssigned: false,
              ));
            });
          } else {
            // TMO still has other patients, keep them assigned
          }
        }
      }

      final success = await _supervisorRepository.assignPatientToTMO(
        tmoId,
        patientId,
      );

      if (!mounted) return;

      if (success) {
        // Find the TMO
        final tmo = [..._unassignedTMOs, ..._assignedTMOs]
            .firstWhere((t) => t.user.id == tmoId);

        // Update patient
        final updatedPatient = Patient(
          user: patient.user,
          patientInfo: patient.patientInfo.copyWith(assignedTMOId: tmoId),
          assignedTMOId: tmoId,
          isAssigned: true,
        );

        // Check if TMO is already assigned (has other patients)
        final existingAssignedPatients =
            _assignedPatients.where((p) => p.assignedTMOId == tmoId).toList();

        final isTMOAlreadyAssigned = existingAssignedPatients.isNotEmpty;

        // Update TMO status - keep as assigned if they already have patients
        final updatedTMO = TMO.fromUserAndTmoModel(
          tmo.user,
          tmo.tmoInfo,
          status: TMOStatus.assigned,
          assignedPatientId: patientId, // Keep track of latest patient
          assignedPatientName: patient.name, // Keep track of latest patient
          isAssigned: true,
        );

        setState(() {
          // Remove patient from both lists first
          _unassignedPatients.removeWhere((p) => p.id == patientId);
          _assignedPatients.removeWhere((p) => p.id == patientId);

          // Add patient to assigned list
          _assignedPatients.add(updatedPatient);

          // Handle TMO status
          if (!isTMOAlreadyAssigned) {
            // TMO was unassigned, move to assigned list
            _unassignedTMOs.removeWhere((t) => t.user.id == tmoId);
            _assignedTMOs.add(updatedTMO);
          } else {
            // TMO was already assigned, just update their info
            final existingTMOIndex =
                _assignedTMOs.indexWhere((t) => t.user.id == tmoId);
            if (existingTMOIndex != -1) {
              _assignedTMOs[existingTMOIndex] = updatedTMO;
            }
          }
        });

        // Show appropriate success message
        String successMessage;
        if (isReassignment) {
          successMessage =
              '${patient.name} reassigned from ${oldTmoName ?? 'previous TMO'} to ${tmo.name} successfully!';
        } else if (isTMOAlreadyAssigned) {
          successMessage =
              '${patient.name} assigned to ${tmo.name} (${existingAssignedPatients.length + 1} patients total)';
        } else {
          successMessage =
              '${patient.name} assigned to ${tmo.name} successfully!';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to assign patient. Please try again.'),
            backgroundColor: AppColors.warning,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppColors.error,
          action: SnackBarAction(
            label: 'Retry',
            textColor: AppColors.textLight,
            onPressed: () => _handleAssignment(tmoId, patientId),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorState(theme)
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: Column(
                    children: [
                      _buildHeroSection(theme),
                      _buildTabBar(theme),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildPatientsTab(theme),
                            _buildTMOsTab(theme),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeroSection(ThemeData theme) {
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
                        'Patient Assignment',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.8),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Manage TMO Assignments',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.refresh, color: AppColors.white),
                    onPressed: _loadData,
                    tooltip: 'Refresh',
                  ),
                ),
              ],
            ),
            // Enhanced search bar for more prominence
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.5),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.10),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: AppColors.primary, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      cursorColor: AppColors.primary,
                      decoration: InputDecoration(
                        hintText: _tabController.index == 0
                            ? 'Search patients by name, ID, or phone...'
                            : 'Search TMOs by name or ID...',
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary.withValues(alpha: 0.7),
                          fontSize: 15,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear,
                          color: AppColors.primary, size: 22),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      tooltip: 'Clear search',
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildTab(theme, 'Patients', 0, Icons.people),
          _buildTab(theme, 'TMOs', 1, Icons.medical_services),
        ],
      ),
    );
  }

  Widget _buildTab(ThemeData theme, String label, int index, IconData icon) {
    final isSelected = _tabController.index == index;
    return Expanded(
      child: InkWell(
        onTap: () => _tabController.animateTo(index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.onSurface.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.onSurface.withValues(alpha: 0.6),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPatientsTab(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilterChips(theme, _selectedPatientFilter, (value) {
            setState(() {
              _selectedPatientFilter = value;
            });
          }, 'Unassigned', 'Assigned'),
          const SizedBox(height: 16),
          Expanded(
            child: _buildPatientsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTMOsTab(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilterChips(theme, _selectedTMOFilter, (value) {
            setState(() {
              _selectedTMOFilter = value;
            });
          }, 'Unassigned', 'Assigned'),
          const SizedBox(height: 16),
          Expanded(
            child: _buildTMOsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(
    ThemeData theme,
    int selectedFilter,
    Function(int) onChanged,
    String unassignedLabel,
    String assignedLabel,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        ChoiceChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.person_off,
                size: 16,
                color: selectedFilter == 0
                    ? AppColors.textLight
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(unassignedLabel),
            ],
          ),
          selected: selectedFilter == 0,
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.surface,
          labelStyle: TextStyle(
            color: selectedFilter == 0
                ? AppColors.textLight
                : AppColors.textSecondary,
            fontWeight:
                selectedFilter == 0 ? FontWeight.bold : FontWeight.normal,
          ),
          onSelected: (selected) {
            if (selected) onChanged(0);
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(width: 8),
        ChoiceChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.assignment_turned_in,
                size: 16,
                color: selectedFilter == 1
                    ? AppColors.textLight
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(assignedLabel),
            ],
          ),
          selected: selectedFilter == 1,
          selectedColor: AppColors.success,
          backgroundColor: AppColors.surface,
          labelStyle: TextStyle(
            color: selectedFilter == 1
                ? AppColors.textLight
                : AppColors.textSecondary,
            fontWeight:
                selectedFilter == 1 ? FontWeight.bold : FontWeight.normal,
          ),
          onSelected: (selected) {
            if (selected) onChanged(1);
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: AppColors.error, size: 64),
          const SizedBox(height: 16),
          Text(
            'Error Loading Data',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.error,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _error!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textLight,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Patient> get _currentPatients {
    return _selectedPatientFilter == 0
        ? _unassignedPatients
        : _assignedPatients;
  }

  List<TMO> get _currentTMOs {
    return _selectedTMOFilter == 0 ? _unassignedTMOs : _assignedTMOs;
  }

  Widget _buildPatientsList() {
    final patients = _currentPatients;
    final isUnassigned = _selectedPatientFilter == 0;
    final searchText = _searchController.text.trim().toLowerCase();
    final filteredPatients = searchText.isEmpty
        ? patients
        : patients.where((p) {
            return p.name.toLowerCase().contains(searchText) ||
                p.id.toLowerCase().contains(searchText) ||
                p.user.phoneNumber.toLowerCase().contains(searchText);
          }).toList();

    return filteredPatients.isEmpty
        ? _buildEmptyState(
            icon: isUnassigned ? Icons.person_off : Icons.assignment_turned_in,
            message: isUnassigned
                ? 'No unassigned patients currently.'
                : 'No assigned patients currently.',
          )
        : ListView.separated(
            itemCount: filteredPatients.length,
            padding: EdgeInsets.zero,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) =>
                _buildPatientCard(filteredPatients[index]),
          );
  }

  Widget _buildTMOsList() {
    final tmos = _currentTMOs;
    final isUnassigned = _selectedTMOFilter == 0;
    final searchText = _searchController.text.trim().toLowerCase();
    final filteredTMOs = searchText.isEmpty
        ? tmos
        : tmos.where((t) {
            return t.name.toLowerCase().contains(searchText) ||
                t.id.toLowerCase().contains(searchText);
          }).toList();

    return filteredTMOs.isEmpty
        ? _buildEmptyState(
            icon: isUnassigned ? Icons.person_off : Icons.assignment_turned_in,
            message: isUnassigned
                ? 'No unassigned TMOs currently.'
                : 'No assigned TMOs currently.',
          )
        : ListView.separated(
            itemCount: filteredTMOs.length,
            padding: EdgeInsets.zero,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _buildTMOCard(filteredTMOs[index]),
          );
  }

  Widget _buildEmptyState({required IconData icon, required String message}) {
    return Expanded(
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 64, color: AppColors.textSecondary),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientCard(Patient patient) {
    // Get assigned TMO info directly from patient's assignedTMO data
    final assignedTMO = patient.patientInfo.assignedTMO;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => _showAssignTMODialog(patient),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: patient.isAssigned
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  patient.isAssigned ? Icons.check_circle : Icons.person,
                  color: patient.isAssigned
                      ? AppColors.success
                      : AppColors.warning,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            patient.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: patient.isAssigned
                                    ? AppColors.success.withValues(alpha: 0.1)
                                    : AppColors.warning.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                patient.isAssigned ? 'Assigned' : 'Unassigned',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: patient.isAssigned
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.cake,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        Text(
                          'Age: ${_calculateAge(patient.dateOfBirth)}',
                          style: TextStyle(
                              fontSize: 14, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.phone,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        Text(
                          patient.user.phoneNumber,
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: patient.isAssigned
                              ? AppColors.success.withValues(alpha: 0.3)
                              : AppColors.warning.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                patient.isAssigned
                                    ? Icons.medical_services
                                    : Icons.person_off,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Assignment Status',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            patient.isAssigned
                                ? assignedTMO != null
                                    ? '${assignedTMO.name} (ID: ${assignedTMO.id})'
                                    : 'TMO assigned'
                                : 'Not yet assigned to any TMO',
                            style: TextStyle(
                              color: patient.isAssigned
                                  ? AppColors.success
                                  : AppColors.warning,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                          if (patient.isAssigned) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Tap to reassign to a different TMO',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 10,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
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
    );
  }

  void _showAssignTMODialog(Patient patient) {
    final patientId = patient.id;
    print('=== Opening AssignTMODialog ===');
    print('Patient ID: $patientId');
    print('Patient Name: ${patient.name}');
    print('Current TMO ID: ${patient.assignedTMOId}');
    print('Available unassigned TMOs: ${_unassignedTMOs.length}');
    print('Assigned TMOs: ${_assignedTMOs.length}');

    // For assignment, show all TMOs (both unassigned and assigned)
    List<TMO> availableTMOs = [..._unassignedTMOs, ..._assignedTMOs];

    // Calculate patient counts for each TMO
    for (var tmo in availableTMOs) {
      final patientCount =
          _assignedPatients.where((p) => p.assignedTMOId == tmo.user.id).length;
      print('TMO ${tmo.name} has $patientCount patients assigned');
    }

    print('Total available TMOs for selection: ${availableTMOs.length}');
    print('Available TMO names:');
    for (var tmo in availableTMOs) {
      final patientCount =
          _assignedPatients.where((p) => p.assignedTMOId == tmo.user.id).length;
      print('- ${tmo.name} (ID: ${tmo.user.id}) - ${patientCount} patients');
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AssignTMODialog(
          patient: patient,
          availableTMOs: availableTMOs,
          onAssign: (tmoId, _) {
            _handleAssignment(tmoId, patient.id);
          },
          isLoading: _isLoading,
          // Pass patient counts for better UI
          tmoPatientCounts: Map.fromEntries(
            availableTMOs.map((tmo) => MapEntry(
                  tmo.user.id,
                  _assignedPatients
                      .where((p) => p.assignedTMOId == tmo.user.id)
                      .length,
                )),
          ),
        );
      },
    );
  }

  int _calculateAge(DateTime dob) {
    final currentDate = DateTime.now();
    int age = currentDate.year - dob.year;
    if (currentDate.month < dob.month ||
        (currentDate.month == dob.month && currentDate.day < dob.day)) {
      age--;
    }
    return age;
  }

  Widget _buildTMOCard(TMO tmo) {
    // Find all patients assigned to this TMO
    final assignedPatients =
        _assignedPatients.where((p) => p.assignedTMOId == tmo.user.id).toList();

    final patientCount = assignedPatients.length;
    final isAssigned = patientCount > 0;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isAssigned
                    ? AppColors.success.withValues(alpha: 0.1)
                    : AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isAssigned ? Icons.medical_services : Icons.person_outline,
                color: isAssigned ? AppColors.success : AppColors.warning,
                size: 24,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tmo.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isAssigned
                              ? AppColors.success.withValues(alpha: 0.1)
                              : AppColors.warning.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isAssigned ? 'Assigned' : 'Unassigned',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isAssigned
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ID: ${tmo.id}',
                    style:
                        TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isAssigned
                            ? AppColors.success.withValues(alpha: 0.3)
                            : AppColors.warning.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isAssigned ? Icons.people : Icons.person_off,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Patient Assignment',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (isAssigned) ...[
                          Text(
                            '$patientCount patient${patientCount > 1 ? 's' : ''} assigned',
                            style: TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...assignedPatients.take(3).map(
                                (patient) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.person,
                                        size: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          '${patient.name} (ID: ${patient.id})',
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          if (patientCount > 3)
                            Text(
                              '... and ${patientCount - 3} more',
                              style: TextStyle(
                                color: AppColors.textTertiary,
                                fontSize: 11,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ] else ...[
                          Text(
                            'Not assigned to any patients',
                            style: TextStyle(
                              color: AppColors.warning,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ],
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
}
