import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';

class GlobalViewPatientSpecificRecordsScreen extends StatefulWidget {
  const GlobalViewPatientSpecificRecordsScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<GlobalViewPatientSpecificRecordsScreen> createState() =>
      _GlobalViewPatientSpecificRecordsScreenScreenState();
}

class _GlobalViewPatientSpecificRecordsScreenScreenState
    extends State<GlobalViewPatientSpecificRecordsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Records'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textLight,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 80,
              color: AppColors.primary.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 24),
            Text(
              'Feature Coming Soon',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Medical records management will be available soon.',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      backgroundColor: AppColors.scaffoldBackground,
    );
  }
}
