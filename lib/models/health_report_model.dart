import 'package:cloud_firestore/cloud_firestore.dart';

/// Matches the SRS HEALTH_REPORTS entity:
/// ReportID, UserID, ReportTitle, Summary, GeneratedDate
class HealthReportModel {
  final String reportId;
  final String userId;
  final String reportTitle;
  final String summary;
  final DateTime generatedDate;
  final String? pdfUrl;

  HealthReportModel({
    required this.reportId,
    required this.userId,
    required this.reportTitle,
    required this.summary,
    required this.generatedDate,
    this.pdfUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'reportId': reportId,
      'userId': userId,
      'reportTitle': reportTitle,
      'summary': summary,
      'generatedDate': Timestamp.fromDate(generatedDate),
      'pdfUrl': pdfUrl,
    };
  }

  factory HealthReportModel.fromMap(Map<String, dynamic> map) {
    return HealthReportModel(
      reportId: map['reportId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      reportTitle: map['reportTitle'] as String? ?? '',
      summary: map['summary'] as String? ?? '',
      generatedDate:
          (map['generatedDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      pdfUrl: map['pdfUrl'] as String?,
    );
  }

  factory HealthReportModel.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return HealthReportModel.fromMap({...data, 'reportId': doc.id});
  }
}
