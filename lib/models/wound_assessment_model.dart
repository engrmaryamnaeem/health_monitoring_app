import 'package:cloud_firestore/cloud_firestore.dart';

/// Matches the SRS WOUND_ASSESSMENTS entity:
/// AssessmentID, UserID, WoundImage, AIResult, FirstAidRecommendation,
/// DoctorRecommendation, AssessmentDate
class WoundAssessmentModel {
  final String assessmentId;
  final String userId;
  final String woundImageUrl;
  final String aiResult;
  final String firstAidRecommendation;
  final bool recommendDoctorConsultation;
  final DateTime assessmentDate;

  WoundAssessmentModel({
    required this.assessmentId,
    required this.userId,
    required this.woundImageUrl,
    required this.aiResult,
    required this.firstAidRecommendation,
    required this.recommendDoctorConsultation,
    required this.assessmentDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'assessmentId': assessmentId,
      'userId': userId,
      'woundImageUrl': woundImageUrl,
      'aiResult': aiResult,
      'firstAidRecommendation': firstAidRecommendation,
      'recommendDoctorConsultation': recommendDoctorConsultation,
      'assessmentDate': Timestamp.fromDate(assessmentDate),
    };
  }

  factory WoundAssessmentModel.fromMap(Map<String, dynamic> map) {
    return WoundAssessmentModel(
      assessmentId: map['assessmentId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      woundImageUrl: map['woundImageUrl'] as String? ?? '',
      aiResult: map['aiResult'] as String? ?? '',
      firstAidRecommendation: map['firstAidRecommendation'] as String? ?? '',
      recommendDoctorConsultation:
          map['recommendDoctorConsultation'] as bool? ?? false,
      assessmentDate:
          (map['assessmentDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory WoundAssessmentModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return WoundAssessmentModel.fromMap({...data, 'assessmentId': doc.id});
  }
}
