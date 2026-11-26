import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/doctor/doctor_dashboard.dart';
import '../screens/patient/patient_dashboard.dart';
import '../widgets/common_widgets.dart';

/// Sits below the splash screen. Watches AuthProvider and decides which
/// screen to show:
/// - unknown  -> loading indicator (auth state still resolving)
/// - unauthenticated -> LoginScreen
/// - authenticated + patient -> PatientDashboard
/// - authenticated + doctor  -> DoctorDashboard
///
/// This is the single point of role-based access control at the navigation
/// level: a patient is never routed to DoctorDashboard and vice versa.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    switch (auth.status) {
      case AuthStatus.unknown:
        return const Scaffold(body: LoadingIndicator());
      case AuthStatus.unauthenticated:
        return const LoginScreen();
      case AuthStatus.authenticated:
        if (auth.isDoctor) return const DoctorDashboard();
        return const PatientDashboard();
    }
  }
}
