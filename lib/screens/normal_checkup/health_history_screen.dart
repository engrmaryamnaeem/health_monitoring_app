import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/health_provider.dart';
import '../../widgets/common_widgets.dart';

class HealthHistoryScreen extends StatelessWidget {
  const HealthHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Health History'),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Blood Pressure'),
              Tab(text: 'Blood Sugar'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_BpHistoryList(), _SugarHistoryList()],
        ),
      ),
    );
  }
}

class _BpHistoryList extends StatelessWidget {
  const _BpHistoryList();

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();

    if (health.isLoading) return const LoadingIndicator();
    if (health.bpRecords.isEmpty) {
      return const EmptyState(
        icon: Icons.favorite_outline,
        title: 'No blood pressure records yet',
        subtitle: 'Readings you save will appear here.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: health.bpRecords.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final r = health.bpRecords[index];
        return AppCard(
          child: Row(
            children: [
              Icon(
                r.isAbnormal ? Icons.warning_amber_rounded : Icons.favorite,
                color: r.isAbnormal ? AppColors.danger : AppColors.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${r.systolic}/${r.diastolic} mmHg',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(
                      DateFormat('MMM d, yyyy • h:mm a').format(r.recordedAt),
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  r.ocrStatus == 'ocr' ? 'OCR' : 'Manual',
                  style: const TextStyle(fontSize: 10, color: AppColors.primary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SugarHistoryList extends StatelessWidget {
  const _SugarHistoryList();

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();

    if (health.isLoading) return const LoadingIndicator();
    if (health.sugarRecords.isEmpty) {
      return const EmptyState(
        icon: Icons.water_drop_outlined,
        title: 'No blood sugar records yet',
        subtitle: 'Readings you save will appear here.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: health.sugarRecords.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final r = health.sugarRecords[index];
        return AppCard(
          child: Row(
            children: [
              Icon(
                r.isAbnormal ? Icons.warning_amber_rounded : Icons.water_drop,
                color: r.isAbnormal ? AppColors.danger : AppColors.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${r.bloodSugar} mg/dL',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(
                      DateFormat('MMM d, yyyy • h:mm a').format(r.recordedAt),
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  r.ocrStatus == 'ocr' ? 'OCR' : 'Manual',
                  style: const TextStyle(fontSize: 10, color: AppColors.primary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
