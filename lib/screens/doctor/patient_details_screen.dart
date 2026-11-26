import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_model.dart';
import '../../providers/doctor_provider.dart';
import '../../widgets/common_widgets.dart';

/// Doctor's read-only view of a selected patient (SRS UC-08).
/// Access is restricted to authorized doctors at the app-navigation level
/// (only reachable via DoctorDashboard -> selectPatient) and enforced for
/// real at the Firestore rules level (see firestore.rules).
class PatientDetailsScreen extends StatelessWidget {
  const PatientDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final doctor = context.watch<DoctorProvider>();
    final patient = doctor.selectedPatient;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(patient?.fullName ?? 'Patient'),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Profile'),
              Tab(text: 'Health Records'),
              Tab(text: 'Wound History'),
            ],
          ),
        ),
        body: patient == null
            ? const LoadingIndicator()
            : TabBarView(
                children: [
                  _ProfileTab(patient: patient),
                  const _RecordsTab(),
                  const _WoundTab(),
                ],
              ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  final UserModel patient;
  const _ProfileTab({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: AppCard(
        child: Column(
          children: [
            _Row(icon: Icons.email_outlined, label: 'Email', value: patient.email),
            const Divider(height: 24),
            _Row(icon: Icons.phone_outlined, label: 'Phone', value: patient.phoneNumber),
            const Divider(height: 24),
            _Row(icon: Icons.wc_outlined, label: 'Gender', value: patient.gender),
            const Divider(height: 24),
            _Row(
              icon: Icons.cake_outlined,
              label: 'Date of Birth',
              value: () {
                final dob = patient.dateOfBirth;
                return dob != null
                    ? '${dob.day}/${dob.month}/${dob.year}'
                    : 'Not provided';
              }(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Row({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              Text(value.isEmpty ? '-' : value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecordsTab extends StatelessWidget {
  const _RecordsTab();

  @override
  Widget build(BuildContext context) {
    final doctor = context.watch<DoctorProvider>();

    if (doctor.isLoadingPatientDetail) return const LoadingIndicator();

    final records = doctor.selectedPatientRecords;
    if (records.isEmpty) {
      return const EmptyState(
        icon: Icons.monitor_heart_outlined,
        title: 'No health records',
        subtitle: 'This patient has not recorded any readings yet.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: records.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final r = records[index];
        return AppCard(
          child: Row(
            children: [
              Icon(
                r.isAbnormal ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                color: r.isAbnormal ? AppColors.danger : AppColors.success,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.hasBloodPressure
                          ? 'BP: ${r.systolic}/${r.diastolic} mmHg'
                          : 'Sugar: ${r.bloodSugar} mg/dL',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      DateFormat('MMM d, yyyy • h:mm a').format(r.recordedAt),
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WoundTab extends StatelessWidget {
  const _WoundTab();

  @override
  Widget build(BuildContext context) {
    final doctor = context.watch<DoctorProvider>();
    final wounds = doctor.selectedPatientWounds;

    if (wounds.isEmpty) {
      return const EmptyState(
        icon: Icons.healing_outlined,
        title: 'No wound assessments',
        subtitle: 'This patient has no wound assessment records.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: wounds.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final a = wounds[index];
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      a.woundImageUrl,
                      height: 48,
                      width: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 48,
                        width: 48,
                        color: Colors.grey.shade200,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      DateFormat('MMM d, yyyy • h:mm a').format(a.assessmentDate),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  if (a.recommendDoctorConsultation)
                    const Icon(Icons.priority_high, color: AppColors.danger, size: 18),
                ],
              ),
              const SizedBox(height: 10),
              Text(a.aiResult, style: const TextStyle(fontSize: 12.5)),
            ],
          ),
        );
      },
    );
  }
}
