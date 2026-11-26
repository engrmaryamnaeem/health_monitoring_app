import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/health_record_model.dart';
import '../models/health_report_model.dart';
import '../models/user_model.dart';
import '../models/wound_assessment_model.dart';

/// Centralises all Firestore reads/writes for health records, wound
/// assessments, reports, and (for doctors) patient lookups.
///
/// Access control is enforced twice: once here at the query level (a doctor
/// query never asks for a patient's data without going through the patient
/// list) and again server-side via firestore.rules — the rules are the real
/// security boundary, this class is just convenience + a first line of
/// defence against accidental misuse in the UI layer.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  // ---------------- Health Records (BP / Sugar) ----------------

  Future<void> saveHealthRecord(HealthRecordModel record) async {
    final id = record.recordId.isEmpty ? _uuid.v4() : record.recordId;
    final withId = HealthRecordModel(
      recordId: id,
      userId: record.userId,
      systolic: record.systolic,
      diastolic: record.diastolic,
      bloodSugar: record.bloodSugar,
      ocrStatus: record.ocrStatus,
      recordedAt: record.recordedAt,
      remarks: record.remarks,
    );

    await _db
        .collection(AppConstants.healthRecordsCollection)
        .doc(id)
        .set(withId.toMap());
  }

  Stream<List<HealthRecordModel>> streamHealthRecords(String userId) {
    return _db
        .collection(AppConstants.healthRecordsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('recordedAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map(HealthRecordModel.fromSnapshot).toList());
  }

  Future<HealthRecordModel?> latestBpRecord(String userId) async {
    final snap = await _db
        .collection(AppConstants.healthRecordsCollection)
        .where('userId', isEqualTo: userId)
        .where('systolic', isNull: false)
        .orderBy('recordedAt', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return HealthRecordModel.fromSnapshot(snap.docs.first);
  }

  Future<HealthRecordModel?> latestSugarRecord(String userId) async {
    final snap = await _db
        .collection(AppConstants.healthRecordsCollection)
        .where('userId', isEqualTo: userId)
        .where('bloodSugar', isNull: false)
        .orderBy('recordedAt', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return HealthRecordModel.fromSnapshot(snap.docs.first);
  }

  // ---------------- Wound Assessments ----------------

  Future<String> createWoundAssessment(WoundAssessmentModel assessment) async {
    final id = assessment.assessmentId.isEmpty
        ? _uuid.v4()
        : assessment.assessmentId;
    final withId = WoundAssessmentModel(
      assessmentId: id,
      userId: assessment.userId,
      woundImageUrl: assessment.woundImageUrl,
      aiResult: assessment.aiResult,
      firstAidRecommendation: assessment.firstAidRecommendation,
      recommendDoctorConsultation: assessment.recommendDoctorConsultation,
      assessmentDate: assessment.assessmentDate,
    );

    await _db
        .collection(AppConstants.woundAssessmentsCollection)
        .doc(id)
        .set(withId.toMap());
    return id;
  }

  Stream<List<WoundAssessmentModel>> streamWoundAssessments(String userId) {
    return _db
        .collection(AppConstants.woundAssessmentsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('assessmentDate', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map(WoundAssessmentModel.fromSnapshot).toList());
  }

  // ---------------- Health Reports ----------------

  Future<void> saveHealthReport(HealthReportModel report) async {
    final id = report.reportId.isEmpty ? _uuid.v4() : report.reportId;
    final withId = HealthReportModel(
      reportId: id,
      userId: report.userId,
      reportTitle: report.reportTitle,
      summary: report.summary,
      generatedDate: report.generatedDate,
      pdfUrl: report.pdfUrl,
    );
    await _db
        .collection(AppConstants.healthReportsCollection)
        .doc(id)
        .set(withId.toMap());
  }

  Stream<List<HealthReportModel>> streamHealthReports(String userId) {
    return _db
        .collection(AppConstants.healthReportsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('generatedDate', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map(HealthReportModel.fromSnapshot).toList());
  }

  // ---------------- Doctor: patient directory ----------------

  /// Simple model for an FYP: every registered patient is visible to every
  /// registered doctor (there is no per-doctor patient assignment table in
  /// the SRS). If you need explicit doctor-patient assignment later, add an
  /// `assignedDoctorId` field to USERS and filter on it here.
  Stream<List<UserModel>> streamAllPatients() {
    return _db
        .collection(AppConstants.usersCollection)
        .where('role', isEqualTo: AppConstants.rolePatient)
        .orderBy('fullName')
        .snapshots()
        .map((snap) => snap.docs.map(UserModel.fromSnapshot).toList());
  }

  Future<UserModel?> fetchUserById(String userId) async {
    final doc = await _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .get();
    if (!doc.exists) return null;
    return UserModel.fromSnapshot(doc);
  }
}
