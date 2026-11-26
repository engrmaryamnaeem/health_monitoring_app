import 'package:flutter/foundation.dart';
import '../models/health_record_model.dart';
import '../models/user_model.dart';
import '../models/wound_assessment_model.dart';
import '../services/firestore_service.dart';

/// Manages data for the Doctor Dashboard: the list of patients, and the
/// selected patient's health records / wound assessments for the detail view.
class DoctorProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<UserModel> _patients = [];
  bool _isLoadingPatients = false;

  UserModel? _selectedPatient;
  List<HealthRecordModel> _selectedPatientRecords = [];
  List<WoundAssessmentModel> _selectedPatientWounds = [];
  bool _isLoadingPatientDetail = false;

  List<UserModel> get patients => _patients;
  bool get isLoadingPatients => _isLoadingPatients;

  UserModel? get selectedPatient => _selectedPatient;
  List<HealthRecordModel> get selectedPatientRecords => _selectedPatientRecords;
  List<WoundAssessmentModel> get selectedPatientWounds => _selectedPatientWounds;
  bool get isLoadingPatientDetail => _isLoadingPatientDetail;

  void listenToPatients() {
    _isLoadingPatients = true;
    notifyListeners();
    _firestoreService.streamAllPatients().listen((data) {
      _patients = data;
      _isLoadingPatients = false;
      notifyListeners();
    });
  }

  void selectPatient(UserModel patient) {
    _selectedPatient = patient;
    _isLoadingPatientDetail = true;
    notifyListeners();

    _firestoreService.streamHealthRecords(patient.userId).listen((data) {
      _selectedPatientRecords = data;
      _isLoadingPatientDetail = false;
      notifyListeners();
    });

    _firestoreService.streamWoundAssessments(patient.userId).listen((data) {
      _selectedPatientWounds = data;
      notifyListeners();
    });
  }

  void clearSelectedPatient() {
    _selectedPatient = null;
    _selectedPatientRecords = [];
    _selectedPatientWounds = [];
    notifyListeners();
  }
}
