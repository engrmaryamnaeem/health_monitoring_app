import 'package:cloud_firestore/cloud_firestore.dart';

/// Matches the SRS HEALTH_RECORDS entity:
/// RecordID, UserID, BloodPressure, BloodSugar, OCRStatus, RecordedDate,
/// RecordedTime, Remarks
///
/// A single record can hold BP only, sugar only, or both — the UI decides
/// which fields to populate depending on which module the patient used.
class HealthRecordModel {
  final String recordId;
  final String userId;
  final int? systolic;
  final int? diastolic;
  final int? bloodSugar; // mg/dL
  final String ocrStatus; // 'ocr' or 'manual'
  final DateTime recordedAt;
  final String remarks;

  HealthRecordModel({
    required this.recordId,
    required this.userId,
    this.systolic,
    this.diastolic,
    this.bloodSugar,
    required this.ocrStatus,
    required this.recordedAt,
    this.remarks = '',
  });

  bool get hasBloodPressure => systolic != null && diastolic != null;
  bool get hasBloodSugar => bloodSugar != null;

  /// Simple, transparent range check — not a diagnosis, just a flag used to
  /// prompt the patient to pay attention. Thresholds live in AppConstants.
  bool get isAbnormal {
    bool abnormal = false;
    if (hasBloodPressure) {
      abnormal = abnormal ||
          systolic! >= 140 ||
          systolic! <= 90 ||
          diastolic! >= 90 ||
          diastolic! <= 60;
    }
    if (hasBloodSugar) {
      abnormal = abnormal || bloodSugar! >= 180 || bloodSugar! <= 70;
    }
    return abnormal;
  }

  Map<String, dynamic> toMap() {
    return {
      'recordId': recordId,
      'userId': userId,
      'systolic': systolic,
      'diastolic': diastolic,
      'bloodSugar': bloodSugar,
      'ocrStatus': ocrStatus,
      'recordedAt': Timestamp.fromDate(recordedAt),
      'remarks': remarks,
    };
  }

  factory HealthRecordModel.fromMap(Map<String, dynamic> map) {
    return HealthRecordModel(
      recordId: map['recordId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      systolic: map['systolic'] as int?,
      diastolic: map['diastolic'] as int?,
      bloodSugar: map['bloodSugar'] as int?,
      ocrStatus: map['ocrStatus'] as String? ?? 'manual',
      recordedAt: (map['recordedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      remarks: map['remarks'] as String? ?? '',
    );
  }

  factory HealthRecordModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return HealthRecordModel.fromMap({...data, 'recordId': doc.id});
  }
}
