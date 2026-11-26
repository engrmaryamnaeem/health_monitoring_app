import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../core/constants/api_config.dart';
import 'package:flutter/foundation.dart';

/// Result of an AI-assisted wound assessment.
class WoundAssessmentResult {
  final bool success;
  final String assessment;
  final String firstAidRecommendation;
  final bool recommendDoctorConsultation;
  final String? errorMessage;

  WoundAssessmentResult({
    required this.success,
    this.assessment = '',
    this.firstAidRecommendation = '',
    this.recommendDoctorConsultation = false,
    this.errorMessage,
  });
}

/// Wraps the Google Gemini API for preliminary, AI-assisted wound image
/// assessment. This is deliberately modular and isolated behind this one
/// class so the AI provider could be swapped later without touching UI code.
///
/// SAFETY: the prompt explicitly instructs the model to avoid definitive
/// diagnosis language and to recommend professional care when uncertain or
/// when the wound looks serious. The result is ALWAYS shown to the user with
/// the AppConstants.aiDisclaimer text — see wound result screen.
class GeminiService {
  Future<WoundAssessmentResult> assessWoundImage(File imageFile) async {
    if (ApiConfig.geminiApiKey == 'YOUR_GEMINI_API_KEY_HERE' ||
        ApiConfig.geminiApiKey.isEmpty) {
      return WoundAssessmentResult(
        success: false,
        errorMessage: 'Gemini API key is not configured. Add your key in '
            'lib/core/constants/api_config.dart to enable AI wound assessment.',
      );
    }

    try {
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      const prompt = '''
You are assisting a mobile health-monitoring app with a PRELIMINARY, 
NON-DIAGNOSTIC assessment of a wound photo submitted by a patient.

Rules you must follow strictly:
- Do NOT provide a definitive medical diagnosis.
- Describe what is visually observable (e.g. type of wound, approximate 
  size impression, signs of bleeding, redness, swelling, discharge) in 
  plain, non-alarming language.
- Provide short, safe, general first-aid guidance appropriate for a minor 
  wound of this apparent type (e.g. cleaning, covering, when to change a 
  dressing).
- If the wound appears deep, heavily bleeding, infected, or otherwise 
  serious, clearly state that professional medical attention should be 
  sought soon.
- Always include a brief reminder that this is not a substitute for 
  professional medical care.

Respond ONLY in this exact JSON format, with no extra text:
{
  "assessment": "short plain-language description of what is visible",
  "first_aid": "short first aid guidance",
  "seek_doctor": true or false
}
''';

      final body = jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": prompt},
              {
                "inline_data": {
                  "mime_type": "image/jpeg",
                  "data": base64Image,
                }
              }
            ]
          }
        ],
        "generationConfig": {
          "temperature": 0.2,
          "maxOutputTokens": 500,
        }
      });

      final response = await http
          .post(
            Uri.parse(ApiConfig.geminiEndpoint),
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': ApiConfig.geminiApiKey,
            },
            body: body,
          )
          .timeout(const Duration(seconds: 90));

      if (response.statusCode != 200) {
        return WoundAssessmentResult(
          success: false,
          errorMessage:
              'AI assessment failed (status ${response.statusCode}). Please try again.',
        );
      }

      final decoded = jsonDecode(response.body);
      final candidates = decoded['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        return WoundAssessmentResult(
          success: false,
          errorMessage: 'The AI service returned no result. Please try again.',
        );
      }

      final text = candidates[0]['content']['parts'][0]['text'] as String;
      final cleaned =
          text.replaceAll('```json', '').replaceAll('```', '').trim();

      final parsed = jsonDecode(cleaned);

      return WoundAssessmentResult(
        success: true,
        assessment: parsed['assessment'] as String? ??
            'The AI could not produce a clear description of this image.',
        firstAidRecommendation: parsed['first_aid'] as String? ??
            'Keep the area clean and covered, and monitor for changes.',
        recommendDoctorConsultation: parsed['seek_doctor'] as bool? ?? true,
      );
    } on SocketException {
      return WoundAssessmentResult(
        success: false,
        errorMessage:
            'No internet connection. Please check your network and try again.',
      );
    } catch (e) {
      // ignore: avoid_print
      debugPrint('GEMINI ERROR: $e');
      return WoundAssessmentResult(
        success: false,
        errorMessage:
            'Something went wrong while analyzing the image. Please try again.',
      );
    }
  }
}
