import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wound_provider.dart';
import '../../widgets/common_widgets.dart';
import 'wound_result_screen.dart';

class WoundHistoryScreen extends StatefulWidget {
  const WoundHistoryScreen({super.key});

  @override
  State<WoundHistoryScreen> createState() => _WoundHistoryScreenState();
}

class _WoundHistoryScreenState extends State<WoundHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().currentUser?.userId;
      if (userId != null) {
        context.read<WoundProvider>().listenToHistory(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final wound = context.watch<WoundProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wound Assessment History'),
        backgroundColor: AppColors.emergency,
      ),
      body: wound.history.isEmpty
          ? const EmptyState(
              icon: Icons.healing_outlined,
              title: 'No wound assessments yet',
              subtitle: 'Assessments you complete will appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: wound.history.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final a = wound.history[index];
                return AppCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => WoundResultScreen(assessment: a)),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          a.woundImageUrl,
                          height: 56,
                          width: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 56,
                            width: 56,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.image_not_supported_outlined, size: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('MMM d, yyyy • h:mm a').format(a.assessmentDate),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              a.aiResult,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      if (a.recommendDoctorConsultation)
                        const Icon(Icons.local_hospital_outlined, color: AppColors.danger, size: 18),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
