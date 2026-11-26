/// Central place for fixed values used across the app.
/// Keeping these here (instead of scattered magic numbers/strings)
/// makes the project easier to explain in a viva and easier to maintain.
class AppConstants {
  AppConstants._();

  static const String appName = 'HealthCare+';

  // ---- Firestore collection names (matches the SRS data model) ----
  static const String usersCollection = 'USERS';
  static const String healthRecordsCollection = 'HEALTH_RECORDS';
  static const String woundAssessmentsCollection = 'WOUND_ASSESSMENTS';
  static const String healthReportsCollection = 'HEALTH_REPORTS';

  // ---- Firebase Storage folders ----
  static const String woundImagesFolder = 'wound_images';
  static const String reportsFolder = 'reports';

  // ---- User roles ----
  static const String rolePatient = 'patient';
  static const String roleDoctor = 'doctor';

  // ---- Abnormal reading thresholds ----
  // These are commonly used general-population reference ranges.
  // They are configurable here on purpose — a real deployment would let a
  // doctor set per-patient thresholds. Not a diagnostic claim.
  static const int systolicHighThreshold = 140;
  static const int systolicLowThreshold = 90;
  static const int diastolicHighThreshold = 90;
  static const int diastolicLowThreshold = 60;
  static const int sugarHighThreshold = 180; // mg/dL, random/post-meal reference
  static const int sugarLowThreshold = 70; // mg/dL

  // ---- Disclaimers (shown wherever AI or OCR results appear) ----
  static const String aiDisclaimer =
      'This is an AI-assisted preliminary assessment only. It is not a '
      'medical diagnosis. Please consult a qualified healthcare '
      'professional for any medical concerns.';

  static const String ocrDisclaimer =
      'This reading was extracted automatically and may contain errors. '
      'Please review it carefully before confirming.';
}
