import 'package:flutter/material.dart';
import 'package:orthorec/features/supervisor/screens/patients_assigned_to_tmo_screen.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:orthorec/apis/supervisor_api_service.dart';

class PatientTreatmentStatusScreen extends StatefulWidget {
  const PatientTreatmentStatusScreen({Key? key}) : super(key: key);

  @override
  State<PatientTreatmentStatusScreen> createState() =>
      _PatientTreatmentStatusScreenState();
}

class _PatientTreatmentStatusScreenState
    extends State<PatientTreatmentStatusScreen> {
  late final SupervisorApiService _apiService;
  List<Map<String, dynamic>> _allStaff = [];
  bool _isLoading = true;
  String? _error;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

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
            builder: (context) => TMOAssignedPatientsScreen(
              tmoId: staff['_id'],
              isViewOnly: true,
              staffDetails: staffDetails,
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
                  child: Column(
                    children: [
                      _buildHeroSection(theme),
                      const SizedBox(height: 16),
                      _buildSearchSection(),
                      const SizedBox(height: 5),
                      Expanded(child: _buildTMOList(theme)),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeroSection(ThemeData theme) {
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
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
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
                          'Treatment Progress',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'View all Progress',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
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
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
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
                        'View the TMOs and Patients Treatmwent Progress',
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
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
        ),
        decoration: InputDecoration(
          hintText: 'Search by name, email, or phone',
          hintStyle:
              TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.7)),
          prefixIcon: Icon(Icons.search,
              color: AppColors.textSecondary.withValues(alpha: 0.7)),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
                color: AppColors.primary.withValues(alpha: 0.2), width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear,
                      color: AppColors.textSecondary.withValues(alpha: 0.7)),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 54,
            color: AppColors.error.withValues(alpha: 0.85),
          ),
          const SizedBox(height: 18),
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
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary.withValues(alpha: 0.85),
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: _fetchStaff,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Retry'),
          ),
        ],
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
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: tmos.length,
      itemBuilder: (context, index) {
        final tmo = tmos[index];
        return _buildStaffCard(
          theme,
          name: tmo['fullName'] ?? 'Unknown',
          email: tmo['email'] ?? 'No email',
          phone: tmo['phoneNumber'] ?? 'No phone',
          role: 'TMO',
          roleColor: AppColors.primary,
          onTap: () => _navigateToStaffDetails(tmo),
        );
      },
    );
  }

  Widget _buildEmptyState({required IconData icon, required String message}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 54,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 18),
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
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      margin: const EdgeInsets.only(bottom: 14),
      color: AppColors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              // Minimalist circular avatar
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: roleColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  role == 'TMO'
                      ? Icons.medical_services
                      : role == 'Assistant'
                          ? Icons.support_agent
                          : role == 'Supervisor'
                              ? Icons.admin_panel_settings
                              : Icons.school,
                  color: roleColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 16),
              // Info section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.email_outlined,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            email,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w400,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.phone_outlined,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            phone,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w400,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Minimalist role badge and arrow
              Column(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: roleColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      role,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: roleColor,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: AppColors.textSecondary.withValues(alpha: 0.5),
                    size: 16,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
