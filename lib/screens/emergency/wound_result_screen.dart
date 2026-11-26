import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../models/wound_assessment_model.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_button.dart';
import '../patient/patient_dashboard.dart';

/// Displays the AI-assisted wound assessment result.
/// Per SRS requirement, the result is always clearly labeled as a
/// PRELIMINARY, non-diagnostic assessment, with the disclaimer shown
/// prominently, and a clear recommendation to see a doctor when relevant.
class WoundResultScreen extends StatelessWidget {
  final WoundAssessmentModel assessment;
  const WoundResultScreen({super.key, required this.assessment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessment Result'),
        backgroundColor: AppColors.emergency,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                assessment.woundImageUrl,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            ),
            const SizedBox(height: 20),

            const DisclaimerBanner(
              text: AppConstants.aiDisclaimer,
              icon: Icons.health_and_safety_outlined,
            ),
            const SizedBox(height: 20),

            if (assessment.recommendDoctorConsultation)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColors.danger.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.danger.withOpacity(0.35)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.local_hospital_outlined, color: AppColors.danger),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'This may need professional attention. Please consult '
                        'a qualified healthcare provider.',
                        style: TextStyle(
                            color: AppColors.danger, fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

            const Text('Preliminary Assessment',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            AppCard(child: Text(assessment.aiResult)),
            const SizedBox(height: 20),

            const Text('First-Aid Recommendation',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            AppCard(child: Text(assessment.firstAidRecommendation)),
            const SizedBox(height: 28),

            CustomButton(
              label: 'Back to Dashboard',
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const PatientDashboard()),
                (route) => false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
