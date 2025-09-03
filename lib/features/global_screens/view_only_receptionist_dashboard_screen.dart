import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';
import 'package:intl/intl.dart';

class ViewOnlyReceptionistDashboardScreen extends StatefulWidget {
  final String receptionistId;
  final Map<String, dynamic>? staffDetails;

  const ViewOnlyReceptionistDashboardScreen({
    super.key,
    required this.receptionistId,
    this.staffDetails,
  });

  @override
  State<ViewOnlyReceptionistDashboardScreen> createState() =>
      _ViewOnlyReceptionistDashboardScreenState();
}

class _ViewOnlyReceptionistDashboardScreenState
    extends State<ViewOnlyReceptionistDashboardScreen> {
  @override
  void initState() {
    super.initState();
  }

  String _getReceptionistName() {
    if (widget.staffDetails != null) {
      return widget.staffDetails!['fullName'] ?? 'Unknown Assistant';
    }
    return 'Assistant';
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    DateTime? parsed;
    if (date is DateTime) {
      parsed = date;
    } else if (date is String && date.isNotEmpty) {
      parsed = DateTime.tryParse(date);
    }
    if (parsed == null) return date.toString();
    // If time is midnight, show only date; else show date and time
    if (parsed.hour == 0 && parsed.minute == 0 && parsed.second == 0) {
      return DateFormat('dd MMM yyyy').format(parsed);
    } else {
      return DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroSection(),
            const SizedBox(height: 20),
            _buildMainContent(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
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
                      onPressed: () => Navigator.of(context).pop(),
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
                          'Assistant Dashboard',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          _getReceptionistName(),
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
                      'Assistant',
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
                      Icons.receipt_long,
                      color: AppColors.white,
                      size: 18,
                    ),
                  ),
                ],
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
                        'View and manage Assistant information',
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

  Widget _buildMainContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Assistant Information', Icons.person),
          const SizedBox(height: 16),
          _buildReceptionistInfoCard(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildReceptionistInfoCard() {
    // Prefer staffDetails if available
    Map<String, dynamic>? info = widget.staffDetails;
    if (info == null) {
      return Container(
        padding: const EdgeInsets.all(16),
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
        child: Text(
          'Assistant info not available',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    // Helper for display-only fields
    Widget displayField(String label, String? value, {IconData? icon}) {
      if (value == null || value.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            if (icon != null) Icon(icon, size: 18, color: AppColors.primary),
            if (icon != null) const SizedBox(width: 8),
            Text('$label: ',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                )),
            Expanded(
                child: Text(value,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ))),
          ],
        ),
      );
    }

    return Container(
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            displayField('Full Name', info['fullName'], icon: Icons.person),
            displayField('Email', info['email'], icon: Icons.email),
            displayField('Phone Number', info['phoneNumber'],
                icon: Icons.phone),
            displayField('Role', info['role'], icon: Icons.badge),
            displayField('Specialization', info['specialization'],
                icon: Icons.star),
            displayField('Gender', info['gender'], icon: Icons.wc),
            displayField('Date of Birth',
                _formatDate(info['dob'] ?? info['dateOfBirth']),
                icon: Icons.cake),
            displayField('Address', info['address'], icon: Icons.home),
            displayField('Active', info['isActive']?.toString(),
                icon: Icons.check_circle),
            displayField('Created At', _formatDate(info['createdAt']),
                icon: Icons.calendar_today),
            displayField('Updated At', _formatDate(info['updatedAt']),
                icon: Icons.update),
          ],
        ),
      ),
    );
  }
}
