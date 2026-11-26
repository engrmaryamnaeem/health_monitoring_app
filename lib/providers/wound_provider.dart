import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/wound_assessment_model.dart';
import '../services/firestore_service.dart';
import '../services/gemini_service.dart';
import '../services/storage_service.dart';

/// Manages the Emergency module flow:
/// pick/capture image -> upload to Storage -> send to Gemini -> show result
/// -> save the confirmed assessment to Firestore -> list history.
class WoundProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final GeminiService _geminiService = GeminiService();
  final FirestoreService _firestoreService = FirestoreService();

  bool _isUploading = false;
  bool _isAnalyzing = false;
  String? _errorMessage;
  List<WoundAssessmentModel> _history = [];

  bool get isUploading => _isUploading;
  bool get isAnalyzing => _isAnalyzing;
  String? get errorMessage => _errorMessage;
  List<WoundAssessmentModel> get history => _history;

  void listenToHistory(String userId) {
    _firestoreService.streamWoundAssessments(userId).listen((data) {
      _history = data;
      notifyListeners();
    });
  }

  /// Full pipeline: upload image, run AI assessment, persist the result.
  /// Returns the resulting WoundAssessmentModel on success, or null if a
  /// step failed (errorMessage will be populated).
  Future<WoundAssessmentModel?> submitWoundImage({
    required File imageFile,
    required String userId,
  }) async {
    _errorMessage = null;

    _isUploading = true;
    notifyListeners();

    String imageUrl;

    try {
      imageUrl = await _storageService.uploadWoundImage(
        file: imageFile,
        userId: userId,
      );
    } catch (e) {
      _errorMessage = 'Could not upload the wound image. Please check your '
          'connection and try again.';
      _isUploading = false;
      notifyListeners();
      return null;
    }

    _isUploading = false;
    notifyListeners();

    _isAnalyzing = true;
    notifyListeners();

    final aiResult = await _geminiService.assessWoundImage(imageFile);

    _isAnalyzing = false;

    if (!aiResult.success) {
      _errorMessage = aiResult.errorMessage ??
          'AI assessment could not be completed. Please try again.';
      notifyListeners();
      return null;
    }

    final assessment = WoundAssessmentModel(
      assessmentId: '',
      userId: userId,
      woundImageUrl: imageUrl,
      aiResult: aiResult.assessment,
      firstAidRecommendation: aiResult.firstAidRecommendation,
      recommendDoctorConsultation: aiResult.recommendDoctorConsultation,
      assessmentDate: DateTime.now(),
    );

    try {
      final id = await _firestoreService.createWoundAssessment(assessment);

      notifyListeners();

      return WoundAssessmentModel(
        assessmentId: id,
        userId: assessment.userId,
        woundImageUrl: assessment.woundImageUrl,
        aiResult: assessment.aiResult,
        firstAidRecommendation: assessment.firstAidRecommendation,
        recommendDoctorConsultation: assessment.recommendDoctorConsultation,
        assessmentDate: assessment.assessmentDate,
      );
    } catch (e) {
      _errorMessage =
          'The assessment was generated but could not be saved. Please try again.';
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
