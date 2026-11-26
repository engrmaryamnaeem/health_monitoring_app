/// Centralized route name constants so navigation calls don't rely on
/// hard-coded strings scattered across screens.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const register = '/register';

  static const patientDashboard = '/patient/dashboard';
  static const profile = '/profile';

  static const normalCheckup = '/checkup';
  static const bpCapture = '/checkup/bp';
  static const sugarCapture = '/checkup/sugar';
  static const healthHistory = '/checkup/history';
  static const healthTrends = '/checkup/trends';

  static const emergency = '/emergency';
  static const woundUpload = '/emergency/upload';
  static const woundResult = '/emergency/result';
  static const woundHistory = '/emergency/history';

  static const healthReports = '/reports';

  static const doctorDashboard = '/doctor/dashboard';
  static const patientList = '/doctor/patients';
  static const patientDetails = '/doctor/patient-details';
}
