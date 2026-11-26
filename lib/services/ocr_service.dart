import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Result of an OCR pass on a blood-pressure monitor image.
/// Any field can be null if it couldn't be confidently detected — the UI
/// must always let the patient review/edit before saving (SRS requirement:
/// never auto-save an OCR result without confirmation).
class BpOcrResult {
  final int? systolic;
  final int? diastolic;
  final int? pulse;
  final bool success;

  BpOcrResult({this.systolic, this.diastolic, this.pulse})
      : success = systolic != null && diastolic != null;
}

class SugarOcrResult {
  final int? value;
  final bool success;

  SugarOcrResult({this.value}) : success = value != null;
}

/// Wraps Google ML Kit's on-device text recognizer and applies simple,
/// explainable parsing rules on top of the raw recognized text.
///
/// IMPORTANT: OCR on arbitrary digital display photos is inherently
/// imperfect (glare, angle, font). This service is intentionally
/// conservative — it only returns a value when it's reasonably confident,
/// and returns null otherwise so the UI can ask the patient to retry or
/// enter manually, rather than silently guessing.
class OcrService {
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  Future<String> _recognizeRawText(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final result = await _recognizer.processImage(inputImage);
    return result.text;
  }

  /// Extracts all standalone integer numbers found in the OCR text,
  /// ignoring obvious non-readings (dates, single stray digits from icons).
  List<int> _extractNumbers(String text) {
    final matches = RegExp(r'\d{2,3}').allMatches(text);
    return matches.map((m) => int.parse(m.group(0)!)).toList();
  }

  /// Most BP monitor displays show two large numbers stacked
  /// (systolic on top, diastolic below) and a smaller pulse number.
  /// Heuristic: systolic is typically 70-250, diastolic 40-150,
  /// pulse 40-200. We pick the most plausible combination from the
  /// numbers found rather than assuming positional order, since OCR
  /// line order isn't guaranteed to match the physical layout.
  Future<BpOcrResult> scanBloodPressure(File imageFile) async {
    try {
      final text = await _recognizeRawText(imageFile);
      final numbers = _extractNumbers(text);

      final plausibleSystolic =
          numbers.where((n) => n >= 70 && n <= 250).toList();
      final plausibleDiastolic =
          numbers.where((n) => n >= 40 && n <= 150).toList();
      final plausiblePulse =
          numbers.where((n) => n >= 30 && n <= 220).toList();

      if (plausibleSystolic.isEmpty || plausibleDiastolic.isEmpty) {
        return BpOcrResult();
      }

      // Systolic is virtually always the larger of the two main numbers.
      plausibleSystolic.sort((a, b) => b.compareTo(a));
      final systolic = plausibleSystolic.first;

      // Diastolic must be smaller than systolic.
      final diastolicCandidates =
          plausibleDiastolic.where((n) => n < systolic).toList();
      if (diastolicCandidates.isEmpty) return BpOcrResult();
      diastolicCandidates.sort((a, b) => b.compareTo(a));
      final diastolic = diastolicCandidates.first;

      int? pulse;
      final pulseCandidates = plausiblePulse
          .where((n) => n != systolic && n != diastolic)
          .toList();
      if (pulseCandidates.isNotEmpty) pulse = pulseCandidates.first;

      return BpOcrResult(systolic: systolic, diastolic: diastolic, pulse: pulse);
    } catch (_) {
      return BpOcrResult();
    }
  }

  /// Glucometer displays typically show one dominant number (the reading in
  /// mg/dL, roughly 20-600). We pick the largest plausible candidate.
  Future<SugarOcrResult> scanBloodSugar(File imageFile) async {
    try {
      final text = await _recognizeRawText(imageFile);
      final numbers = _extractNumbers(text);
      final plausible = numbers.where((n) => n >= 20 && n <= 600).toList();

      if (plausible.isEmpty) return SugarOcrResult();

      plausible.sort((a, b) => b.compareTo(a));
      return SugarOcrResult(value: plausible.first);
    } catch (_) {
      return SugarOcrResult();
    }
  }

  void dispose() {
    _recognizer.close();
  }
}
