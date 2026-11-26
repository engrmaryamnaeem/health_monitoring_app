import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../widgets/common_widgets.dart';
import 'patient_details_screen.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DoctorProvider>().listenToPatients();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final doctor = context.watch<DoctorProvider>();
    final user = auth.currentUser;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Welcome,',
                            style: TextStyle(color: AppColors.textSecondary)),
                        Text(
                          'Dr. ${user?.fullName ?? ''}',
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.read<AuthProvider>().logout(),
                    icon: const Icon(Icons.logout, color: AppColors.primary),
                    tooltip: 'Logout',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.people_outline, color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Text('${doctor.patients.length} registered patients',
                        style: const TextStyle(fontSize: 12.5, color: AppColors.primary)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text('Patients',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              Expanded(
                child: doctor.isLoadingPatients
                    ? const LoadingIndicator()
                    : doctor.patients.isEmpty
                        ? const EmptyState(
                            icon: Icons.people_outline,
                            title: 'No patients registered yet',
                            subtitle: 'Patients who sign up will appear here.',
                          )
                        : ListView.separated(
                            itemCount: doctor.patients.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final p = doctor.patients[index];
                              return AppCard(
                                onTap: () {
                                  context.read<DoctorProvider>().selectPatient(p);
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) => const PatientDetailsScreen()),
                                  );
                                },
                                child: Row(
                                  children: [
                                    const CircleAvatar(
                                      radius: 22,
                                      backgroundColor: AppColors.primary,
                                      child: Icon(Icons.person, color: Colors.white, size: 20),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(p.fullName,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold, fontSize: 14.5)),
                                          const SizedBox(height: 2),
                                          Text(p.email,
                                              style: const TextStyle(
                                                  fontSize: 11.5, color: AppColors.textSecondary)),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.arrow_forward_ios_rounded,
                                        size: 14, color: AppColors.textSecondary),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
