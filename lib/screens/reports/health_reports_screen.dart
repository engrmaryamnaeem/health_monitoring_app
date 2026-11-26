import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/health_report_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/health_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_button.dart';

/// Generates a simple in-app health report summarising the patient's recent
/// BP/sugar records, and lists previously generated reports.
///
/// Note: this shows the report inside the app (not as a downloadable PDF
/// file) to keep the dependency footprint minimal. The report record
/// (title + summary) is still saved to the HEALTH_REPORTS Firestore
/// collection per the SRS data model.
class HealthReportsScreen extends StatefulWidget {
  const HealthReportsScreen({super.key});

  @override
  State<HealthReportsScreen> createState() => _HealthReportsScreenState();
}

class _HealthReportsScreenState extends State<HealthReportsScreen> {
  final _firestoreService = FirestoreService();
  bool _generating = false;

  Future<void> _generateReport() async {
    final auth = context.read<AuthProvider>();
    final health = context.read<HealthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    setState(() => _generating = true);

    final bp = health.bpRecords.take(10).toList();
    final sugar = health.sugarRecords.take(10).toList();

    final buffer = StringBuffer();
    buffer.writeln('Patient: ${user.fullName}');
    buffer.writeln('Email: ${user.email}');
    buffer.writeln(
        'Generated: ${DateFormat('MMM d, yyyy h:mm a').format(DateTime.now())}');
    buffer.writeln();
    buffer.writeln('Recent Blood Pressure Readings:');
    if (bp.isEmpty) {
      buffer.writeln('  No records available.');
    } else {
      for (final r in bp) {
        buffer.writeln(
            '  ${DateFormat('MMM d, h:mm a').format(r.recordedAt)} — ${r.systolic}/${r.diastolic} mmHg${r.isAbnormal ? " (outside expected range)" : ""}');
      }
    }
    buffer.writeln();
    buffer.writeln('Recent Blood Sugar Readings:');
    if (sugar.isEmpty) {
      buffer.writeln('  No records available.');
    } else {
      for (final r in sugar) {
        buffer.writeln(
            '  ${DateFormat('MMM d, h:mm a').format(r.recordedAt)} — ${r.bloodSugar} mg/dL${r.isAbnormal ? " (outside expected range)" : ""}');
      }
    }

    final reportText = buffer.toString();
    final summary =
        'BP records: ${bp.length}, Sugar records: ${sugar.length}, generated ${DateFormat('MMM d, yyyy').format(DateTime.now())}';

    await _firestoreService.saveHealthReport(
      HealthReportModel(
        reportId: '',
        userId: user.userId,
        reportTitle:
            'Health Report — ${DateFormat('MMM d, yyyy').format(DateTime.now())}',
        summary: summary,
        generatedDate: DateTime.now(),
      ),
    );

    setState(() => _generating = false);

    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Health Report'),
        content: SingleChildScrollView(
          child: Text(reportText,
              style: const TextStyle(fontSize: 13, height: 1.5)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().currentUser?.userId;

    return Scaffold(
      appBar: AppBar(title: const Text('Health Reports')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomButton(
              label: 'Generate New Report',
              icon: Icons.description_outlined,
              isLoading: _generating,
              onPressed: _generateReport,
            ),
            const SizedBox(height: 24),
            const Text('Previous Reports',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),
            Expanded(
              child: userId == null
                  ? const LoadingIndicator()
                  : StreamBuilder<List<HealthReportModel>>(
                      stream: _firestoreService.streamHealthReports(userId),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const LoadingIndicator();
                        final reports = snapshot.data!;
                        if (reports.isEmpty) {
                          return const EmptyState(
                            icon: Icons.description_outlined,
                            title: 'No reports yet',
                            subtitle: 'Generate your first report above.',
                          );
                        }
                        return ListView.separated(
                          itemCount: reports.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final r = reports[index];
                            return AppCard(
                              child: Row(
                                children: [
                                  const Icon(Icons.description_outlined,
                                      color: AppColors.primary),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(r.reportTitle,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13.5)),
                                        const SizedBox(height: 4),
                                        Text(r.summary,
                                            style: const TextStyle(
                                                fontSize: 11.5,
                                                color:
                                                    AppColors.textSecondary)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
