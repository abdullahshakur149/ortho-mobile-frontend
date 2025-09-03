import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/apis/supervisor_api_service.dart';
import 'package:orthorec/features/global_screens/view_only_tmo_dashboard_screen.dart';
import 'package:orthorec/features/global_screens/view_only_receptionist_dashboard_screen.dart';

class ManageStaffScreen extends StatefulWidget {
  const ManageStaffScreen({Key? key}) : super(key: key);

  @override
  State<ManageStaffScreen> createState() => _ManageStaffScreenState();
}

class _ManageStaffScreenState extends State<ManageStaffScreen> {
  int _selectedTabIndex = 0;
  late final SupervisorApiService _apiService;
  List<Map<String, dynamic>> _allStaff = [];
  bool _isLoading = true;
  String? _error;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showDeactivated = false;

  @override
  void initState() {
    super.initState();
    _apiService = SupervisorApiService();
    // Delay the initial fetch to ensure the widget is properly mounted
    Future.microtask(() => _fetchStaff());
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
  }

  Future<void> _fetchStaff() async {
    if (!mounted) return;

    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final staff = await _apiService.getAllStaff();

      if (!mounted) return;

      // Validate staff data
      final validatedStaff = staff.where((member) {
        return member.containsKey('_id') &&
            member.containsKey('role') &&
            member.containsKey('fullName');
      }).toList();

      setState(() {
        _allStaff = validatedStaff;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load staff members: ${e.toString()}';
        _isLoading = false;
      });

      // Show error in a snackbar for better visibility
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading staff: ${e.toString()}'),
          backgroundColor: AppColors.error,
          action: SnackBarAction(
            label: 'Retry',
            onPressed: _fetchStaff,
            textColor: AppColors.textLight,
          ),
        ),
      );
    }
  }

  List<Map<String, dynamic>> _getStaffByRole(String role) {
    final filtered = _allStaff
        .where(
      (staff) => staff['role']?.toString().toLowerCase() == role.toLowerCase(),
    )
        .where((staff) {
      // Filter by deactivated status
      final isActive = staff['isActive'] ?? true;
      if (_showDeactivated) {
        // When toggle is ON, show only deactivated accounts
        if (isActive) return false;
      } else {
        // When toggle is OFF, show only active accounts
        if (!isActive) return false;
      }

      // Filter by search query
      if (_searchQuery.isEmpty) return true;
      final query = _searchQuery.toLowerCase();
      return (staff['fullName']?.toString().toLowerCase().contains(query) ??
              false) ||
          (staff['email']?.toString().toLowerCase().contains(query) ?? false) ||
          (staff['phoneNumber']?.toString().toLowerCase().contains(query) ??
              false);
    }).toList();
    return filtered;
  }

  Future<void> _navigateToStaffDetails(Map<String, dynamic> staff) async {
    if (!mounted) return;

    try {
      setState(() {
        _isLoading = true;
      });

      if (!staff.containsKey('_id')) {
        throw Exception('Invalid staff data: missing ID');
      }

      final staffDetails = await _apiService.getStaffDetails(staff['_id']);

      if (!mounted) return;

      if (!staffDetails.containsKey('role')) {
        throw Exception('Invalid staff details: missing role');
      }

      final role = staffDetails['role'].toString().toLowerCase();

      if (role == 'tmo') {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ViewOnlyTMODashboardScreen(
              tmoId: staff['_id'],
              isViewOnly: true,
              staffDetails: staffDetails,
            ),
          ),
        );
      } else if (role == 'receptionist') {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ViewOnlyReceptionistDashboardScreen(
              receptionistId: staff['_id'],
              staffDetails: staffDetails,
            ),
          ),
        );
      } else if (role == 'faculty') {
        // For now, show a message that faculty dashboard is not implemented
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Faculty dashboard is not yet implemented'),
            backgroundColor: AppColors.warning,
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
              textColor: AppColors.white,
            ),
          ),
        );
      } else if (role == 'supervisor') {
        // For now, show a message that supervisor dashboard is not implemented
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Supervisor dashboard is not yet implemented'),
            backgroundColor: AppColors.warning,
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
              textColor: AppColors.white,
            ),
          ),
        );
      } else {
        throw Exception('Unknown staff role: $role');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load staff details: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _showStaffActionDialog(Map<String, dynamic> staff) async {
    final isActive = staff['isActive'] ?? true;
    final staffName = staff['fullName'] ?? 'Unknown';

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                isActive ? Icons.person_off : Icons.person_add,
                color: isActive ? AppColors.error : AppColors.success,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                isActive ? 'Deactivate Account' : 'Reactivate Account',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Text(
            isActive
                ? 'Are you sure you want to deactivate $staffName\'s account? They will not be able to access the system until reactivated.'
                : 'Are you sure you want to reactivate $staffName\'s account? They will be able to access the system again.',
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (isActive) {
                  _deactivateStaff(staff);
                } else {
                  _reactivateStaff(staff);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isActive ? AppColors.error : AppColors.success,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(isActive ? 'Deactivate' : 'Reactivate'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deactivateStaff(Map<String, dynamic> staff) async {
    if (!mounted) return;

    try {
      setState(() {
        _isLoading = true;
      });

      await _apiService.deleteStaff(staff['_id']);

      if (!mounted) return;

      // Update the local state to reflect the change
      setState(() {
        final index = _allStaff.indexWhere((s) => s['_id'] == staff['_id']);
        if (index != -1) {
          _allStaff[index] = {..._allStaff[index], 'isActive': false};
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('${staff['fullName']} account deactivated successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to deactivate account: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _reactivateStaff(Map<String, dynamic> staff) async {
    if (!mounted) return;

    try {
      setState(() {
        _isLoading = true;
      });

      await _apiService.reactivateStaff(staff['_id']);

      if (!mounted) return;

      // Update the local state to reflect the change
      setState(() {
        final index = _allStaff.indexWhere((s) => s['_id'] == staff['_id']);
        if (index != -1) {
          _allStaff[index] = {..._allStaff[index], 'isActive': true};
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('${staff['fullName']} account reactivated successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to reactivate account: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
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
              ? _buildErrorState()
              : RefreshIndicator(
                  onRefresh: _fetchStaff,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        _buildHeroSection(theme),
                        const SizedBox(height: 20),
                        _buildTabBar(theme),
                        const SizedBox(height: 16),
                        _buildSearchSection(),
                        const SizedBox(height: 16),
                        _buildStaffList(theme),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildStaffList(ThemeData theme) {
    return Container(
      constraints: BoxConstraints(
        minHeight: MediaQuery.of(context).size.height * 0.4,
      ),
      child: _selectedTabIndex == 0
          ? _buildTMOList(theme)
          : _selectedTabIndex == 1
              ? _buildFacultyList(theme)
              : _selectedTabIndex == 2
                  ? _buildReceptionistList(theme)
                  : _buildEmptyState(
                      icon: Icons.school,
                      message: 'Faculty list not implemented',
                    ),
    );
  }

  Widget _buildHeroSection(ThemeData theme) {
    final totalTMOs = _getStaffByRole('tmo').length;
    final totalAssistants = _getStaffByRole('receptionist').length;
    final totalSupervisors = _getStaffByRole('supervisor').length;
    final totalStaff = _allStaff.length;

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.gradientPrimary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: AppColors.white, size: 18),
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Back',
                      padding: const EdgeInsets.all(6),
                      constraints:
                          const BoxConstraints(minWidth: 32, minHeight: 32),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Staff Management',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'Manage Staff Members',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Supervisor',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 9,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    height: 40,
                    width: 40,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.people,
                      color: AppColors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Stats section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatItem(
                            'Total Staff',
                            totalStaff.toString(),
                            Icons.people,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 35,
                          color: AppColors.white.withValues(alpha: 0.2),
                        ),
                        Expanded(
                          child: _buildStatItem(
                            'TMOs',
                            totalTMOs.toString(),
                            Icons.medical_services,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 35,
                          color: AppColors.white.withValues(alpha: 0.2),
                        ),
                        Expanded(
                          child: _buildStatItem(
                            'Assistants',
                            totalAssistants.toString(),
                            Icons.support_agent,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 35,
                          color: AppColors.white.withValues(alpha: 0.2),
                        ),
                        Expanded(
                          child: _buildStatItem(
                            'Faculty',
                            totalSupervisors.toString(),
                            Icons.school,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.white.withValues(alpha: 0.8),
                      size: 12,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'View and manage all TMOs, Assistants, and Faculty',
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Deactivated accounts toggle
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _showDeactivated ? Icons.person_off : Icons.person,
                      color: AppColors.white.withValues(alpha: 0.8),
                      size: 14,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _showDeactivated
                            ? 'Showing Deactivated Accounts Only'
                            : 'Show Deactivated Accounts',
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha: 0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Switch(
                      value: _showDeactivated,
                      onChanged: (value) {
                        setState(() {
                          _showDeactivated = value;
                        });
                      },
                      activeColor: AppColors.error,
                      activeTrackColor: AppColors.error.withValues(alpha: 0.3),
                      inactiveThumbColor:
                          AppColors.white.withValues(alpha: 0.8),
                      inactiveTrackColor:
                          AppColors.white.withValues(alpha: 0.3),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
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

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: AppColors.white,
          size: 18,
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.8),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.error_outline,
                  size: 40,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Error Loading Staff',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _fetchStaff,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildTab(theme, 'TMOs', 0, Icons.medical_services),
          _buildTab(theme, 'Faculty', 1, Icons.school),
          _buildTab(theme, 'Assistants', 2, Icons.support_agent),
        ],
      ),
    );
  }

  Widget _buildTab(ThemeData theme, String label, int index, IconData icon) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTabIndex = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.white : AppColors.textSecondary,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? AppColors.white : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by name, email, or phone',
          hintStyle: TextStyle(color: AppColors.textSecondary),
          prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: AppColors.textSecondary),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildTMOList(ThemeData theme) {
    final tmos = _getStaffByRole('tmo');
    if (tmos.isEmpty) {
      return _buildEmptyState(
        icon: Icons.medical_services,
        message: 'No TMOs found',
      );
    }
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: tmos
            .map((tmo) => _buildStaffCard(
                  theme,
                  name: tmo['fullName'] ?? 'Unknown',
                  email: tmo['email'] ?? 'No email',
                  phone: tmo['phoneNumber'] ?? 'No phone',
                  role: 'TMO',
                  roleColor: AppColors.primary,
                  onTap: () => _navigateToStaffDetails(tmo),
                  staffData: tmo,
                ))
            .toList(),
      ),
    );
  }

  Widget _buildReceptionistList(ThemeData theme) {
    final receptionists = _getStaffByRole('receptionist');
    if (receptionists.isEmpty) {
      return _buildEmptyState(
        icon: Icons.support_agent,
        message: 'No Assistants found',
      );
    }
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: receptionists
            .map((receptionist) => _buildStaffCard(
                  theme,
                  name: receptionist['fullName'] ?? 'Unknown',
                  email: receptionist['email'] ?? 'No email',
                  phone: receptionist['phoneNumber'] ?? 'No phone',
                  role: 'Assistant',
                  roleColor: AppColors.success,
                  onTap: () => _navigateToStaffDetails(receptionist),
                  staffData: receptionist,
                ))
            .toList(),
      ),
    );
  }

  Widget _buildFacultyList(ThemeData theme) {
    final supervisors = _getStaffByRole('supervisor');
    if (supervisors.isEmpty) {
      return _buildEmptyState(
        icon: Icons.school,
        message: 'No Faculty found',
      );
    }
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: supervisors
            .map((supervisor) => _buildStaffCard(
                  theme,
                  name: supervisor['fullName'] ?? 'Unknown',
                  email: supervisor['email'] ?? 'No email',
                  phone: supervisor['phoneNumber'] ?? 'No phone',
                  role: 'Supervisor',
                  roleColor: AppColors.secondary,
                  onTap: () => _navigateToStaffDetails(supervisor),
                  staffData: supervisor,
                ))
            .toList(),
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String message}) {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  icon,
                  size: 40,
                  color: AppColors.textSecondary,
                ),
              ),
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
              const SizedBox(height: 8),
              Text(
                'No staff members found matching your search',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStaffCard(
    ThemeData theme, {
    required String name,
    required String email,
    required String phone,
    required String role,
    required Color roleColor,
    required VoidCallback onTap,
    required Map<String, dynamic> staffData,
  }) {
    final isActive = staffData['isActive'] ?? true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.white,
            AppColors.white.withValues(alpha: 0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
        border: Border.all(
          color: isActive
              ? roleColor.withValues(alpha: 0.1)
              : AppColors.textSecondary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Compact avatar with status indicator
                Stack(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isActive
                              ? [
                                  roleColor.withValues(alpha: 0.15),
                                  roleColor.withValues(alpha: 0.25),
                                ]
                              : [
                                  AppColors.textSecondary
                                      .withValues(alpha: 0.1),
                                  AppColors.textSecondary
                                      .withValues(alpha: 0.2),
                                ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isActive
                              ? roleColor.withValues(alpha: 0.3)
                              : AppColors.textSecondary.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        role == 'TMO'
                            ? Icons.medical_services
                            : role == 'Assistant'
                                ? Icons.support_agent
                                : role == 'Supervisor'
                                    ? Icons.admin_panel_settings
                                    : Icons.school,
                        color: isActive ? roleColor : AppColors.textSecondary,
                        size: 24,
                      ),
                    ),
                    // Status indicator
                    if (!isActive)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.white,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.block,
                            color: AppColors.white,
                            size: 8,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                // Compact info section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isActive
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                                letterSpacing: -0.3,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isActive
                                    ? [
                                        roleColor.withValues(alpha: 0.1),
                                        roleColor.withValues(alpha: 0.2),
                                      ]
                                    : [
                                        AppColors.textSecondary
                                            .withValues(alpha: 0.1),
                                        AppColors.textSecondary
                                            .withValues(alpha: 0.2),
                                      ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isActive
                                    ? roleColor.withValues(alpha: 0.3)
                                    : AppColors.textSecondary
                                        .withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              role,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isActive
                                    ? roleColor
                                    : AppColors.textSecondary,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Status indicator
                      if (!isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            'Deactivated',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      if (!isActive) const SizedBox(height: 4),
                      // Compact contact info
                      Row(
                        children: [
                          Icon(
                            Icons.email_outlined,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              email,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              phone,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Action menu
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          Icon(Icons.visibility,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: 8),
                          const Text('View Details'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: isActive ? 'deactivate' : 'reactivate',
                      child: Row(
                        children: [
                          Icon(
                            isActive ? Icons.person_off : Icons.person_add,
                            size: 18,
                            color:
                                isActive ? AppColors.error : AppColors.success,
                          ),
                          const SizedBox(width: 8),
                          Text(isActive ? 'Deactivate' : 'Reactivate'),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'view') {
                      onTap();
                    } else if (value == 'deactivate' || value == 'reactivate') {
                      _showStaffActionDialog(staffData);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
