import 'package:flutter/material.dart';
import 'package:orthorec/ui/colors/colors.dart';

class GlobalViewPatientRecordsScreen extends StatefulWidget {
  const GlobalViewPatientRecordsScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<GlobalViewPatientRecordsScreen> createState() =>
      _GlobalViewPatientRecordsScreenState();
}

class _GlobalViewPatientRecordsScreenState
    extends State<GlobalViewPatientRecordsScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Records'),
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
              'Patient records management will be available soon.',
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
