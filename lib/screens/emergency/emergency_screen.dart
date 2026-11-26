import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_button.dart';
import 'wound_upload_screen.dart';
import 'wound_history_screen.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency'),
        backgroundColor: AppColors.emergency,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.emergency.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.emergency.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.emergency_outlined,
                      color: AppColors.emergency, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'If this is a life-threatening emergency, call your local '
                      'emergency services immediately. This app does not '
                      'provide emergency dispatch.',
                      style: TextStyle(
                          fontSize: 12.5, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'AI-Assisted Wound Assessment',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Upload or capture a photo of a wound or injury. Our AI will '
              'provide a preliminary assessment and basic first-aid guidance.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            const DisclaimerBanner(
              text: AppConstants.aiDisclaimer,
              icon: Icons.health_and_safety_outlined,
            ),
            const SizedBox(height: 24),
            CustomButton(
              label: 'Upload Wound Image',
              icon: Icons.add_a_photo_outlined,
              color: AppColors.emergency,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const WoundUploadScreen()),
              ),
            ),
            const SizedBox(height: 12),
            CustomButton(
              label: 'View Assessment History',
              icon: Icons.history,
              outlined: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const WoundHistoryScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
