import 'dart:io';
import 'package:flutter/foundation.dart';
import '../core/constants/app_constants.dart';
import '../models/health_record_model.dart';
import '../services/firestore_service.dart';
import '../services/ocr_service.dart';

/// Manages Normal Checkup state: streaming the patient's health record
/// history, running OCR on captured images, and saving confirmed readings.
///
/// The OCR -> review -> edit -> confirm -> save flow required by the SRS is
/// implemented as: scanX() populates a "pending" result the UI shows for
/// editing, and saveConfirmedX() is only called after the patient taps
/// Confirm. Nothing is auto-saved.
class HealthProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final OcrService _ocrService = OcrService();

  List<HealthRecordModel> _records = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  List<HealthRecordModel> get records => _records;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  List<HealthRecordModel> get bpRecords =>
      _records.where((r) => r.hasBloodPressure).toList();
  List<HealthRecordModel> get sugarRecords =>
      _records.where((r) => r.hasBloodSugar).toList();

  void listenToRecords(String userId) {
    _isLoading = true;
    notifyListeners();
    _firestoreService.streamHealthRecords(userId).listen((data) {
      _records = data;
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      _errorMessage = 'Could not load health history. Please try again.';
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<BpOcrResult> scanBloodPressureImage(File image) {
    return _ocrService.scanBloodPressure(image);
  }

  Future<SugarOcrResult> scanBloodSugarImage(File image) {
    return _ocrService.scanBloodSugar(image);
  }

  Future<bool> saveBloodPressure({
    required String userId,
    required int systolic,
    required int diastolic,
    required bool wasOcr,
    String remarks = '',
  }) async {
    return _save(
      HealthRecordModel(
        recordId: '',
        userId: userId,
        systolic: systolic,
        diastolic: diastolic,
        ocrStatus: wasOcr ? 'ocr' : 'manual',
        recordedAt: DateTime.now(),
        remarks: remarks,
      ),
    );
  }

  Future<bool> saveBloodSugar({
    required String userId,
    required int value,
    required bool wasOcr,
    String remarks = '',
  }) async {
    return _save(
      HealthRecordModel(
        recordId: '',
        userId: userId,
        bloodSugar: value,
        ocrStatus: wasOcr ? 'ocr' : 'manual',
        recordedAt: DateTime.now(),
        remarks: remarks,
      ),
    );
  }

  Future<bool> _save(HealthRecordModel record) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _firestoreService.saveHealthRecord(record);
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Could not save this reading. Please check your '
          'connection and try again.';
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  /// Returns true if the given systolic/diastolic/sugar values fall outside
  /// the configured reference ranges. Informational only — never phrased as
  /// a diagnosis in the UI.
  bool isAbnormal({int? systolic, int? diastolic, int? sugar}) {
    if (systolic != null &&
        (systolic >= AppConstants.systolicHighThreshold ||
            systolic <= AppConstants.systolicLowThreshold)) {
      return true;
    }
    if (diastolic != null &&
        (diastolic >= AppConstants.diastolicHighThreshold ||
            diastolic <= AppConstants.diastolicLowThreshold)) {
      return true;
    }
    if (sugar != null &&
        (sugar >= AppConstants.sugarHighThreshold ||
            sugar <= AppConstants.sugarLowThreshold)) {
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }
}
