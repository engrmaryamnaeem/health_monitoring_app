import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'bp_capture_screen.dart';
import 'sugar_capture_screen.dart';
import 'health_history_screen.dart';
import 'health_trends_screen.dart';

class NormalCheckupScreen extends StatelessWidget {
  const NormalCheckupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Normal Checkup')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _CheckupTile(
              icon: Icons.favorite_outline,
              label: 'Blood Pressure',
              subtitle: 'Scan or enter manually',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BpCaptureScreen()),
              ),
            ),
            _CheckupTile(
              icon: Icons.water_drop_outlined,
              label: 'Blood Sugar',
              subtitle: 'Scan or enter manually',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SugarCaptureScreen()),
              ),
            ),
            _CheckupTile(
              icon: Icons.history,
              label: 'Health History',
              subtitle: 'View past readings',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HealthHistoryScreen()),
              ),
            ),
            _CheckupTile(
              icon: Icons.show_chart,
              label: 'Health Trends',
              subtitle: 'Weekly / monthly charts',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HealthTrendsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckupTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _CheckupTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const Spacer(),
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14.5)),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 11.5, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
