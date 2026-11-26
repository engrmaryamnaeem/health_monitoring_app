import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum HealthLevel { normal, low, high, critical }

class HealthStatusResult {
  final HealthLevel level;
  final String label;
  final Color color;
  final String message;
  final List<String> tips;
  final bool recommendDoctor;

  HealthStatusResult({
    required this.level,
    required this.label,
    required this.color,
    required this.message,
    this.tips = const [],
    this.recommendDoctor = false,
  });
}

int _rank(HealthLevel l) {
  switch (l) {
    case HealthLevel.critical:
      return 3;
    case HealthLevel.high:
      return 2;
    case HealthLevel.low:
      return 1;
    case HealthLevel.normal:
      return 0;
  }
}

HealthLevel _systolicLevel(int s) {
  if (s < 100 || s > 150) return HealthLevel.critical;
  if (s <= 119) return HealthLevel.low;
  if (s <= 130) return HealthLevel.normal;
  return HealthLevel.high; // 131-150
}

HealthLevel _diastolicLevel(int d) {
  if (d < 65 || d > 95) return HealthLevel.critical;
  if (d <= 69) return HealthLevel.low;
  if (d <= 85) return HealthLevel.normal;
  return HealthLevel.high; // 86-95
}

HealthLevel _sugarLevel(int v) {
  if (v < 80 || v > 150) return HealthLevel.critical;
  if (v <= 99) return HealthLevel.low;
  if (v <= 120) return HealthLevel.normal;
  return HealthLevel.high; // 121-150
}

const _lowBpTips = [
  'Sit or lie down and elevate your legs',
  'Drink some water',
  'Avoid standing up suddenly',
  'Recheck after resting 15-20 minutes',
];

const _highBpTips = [
  'Sit down and relax in a quiet place',
  'Avoid caffeine and salty food for now',
  'Try slow, deep breathing',
  'Recheck after resting 15-20 minutes',
];

const _lowSugarTips = [
  'Have a fast-acting sugar source (juice, glucose tablets)',
  'Recheck again in about 15 minutes',
  'Avoid driving or strenuous activity until it normalizes',
  'Follow up with a small snack after it improves',
];

const _highSugarTips = [
  'Drink water',
  'Avoid sugary food and drinks for now',
  'A light walk can help if you feel well enough',
  'Recheck in a couple of hours',
];

const _criticalTips = [
  'Please consult a doctor as soon as possible',
  'If you feel unwell (chest pain, severe dizziness, confusion, fainting), seek emergency care immediately',
];

HealthStatusResult bpStatus(int systolic, int diastolic) {
  final sLevel = _systolicLevel(systolic);
  final dLevel = _diastolicLevel(diastolic);
  final level = _rank(sLevel) >= _rank(dLevel) ? sLevel : dLevel;

  switch (level) {
    case HealthLevel.normal:
      return HealthStatusResult(
        level: level,
        label: 'Normal',
        color: AppColors.success,
        message: 'Your blood pressure is within the normal range.',
      );
    case HealthLevel.low:
      return HealthStatusResult(
        level: level,
        label: 'Low',
        color: AppColors.warning,
        message: 'Your blood pressure is a little low.',
        tips: _lowBpTips,
      );
    case HealthLevel.high:
      return HealthStatusResult(
        level: level,
        label: 'High',
        color: AppColors.danger,
        message: 'Your blood pressure is a little high.',
        tips: _highBpTips,
      );
    case HealthLevel.critical:
      return HealthStatusResult(
        level: level,
        label: 'Critical',
        color: const Color(0xFFB71C1C),
        message:
            'Your blood pressure reading is significantly outside the safe range.',
        tips: _criticalTips,
        recommendDoctor: true,
      );
  }
}

HealthStatusResult sugarStatus(int value) {
  final level = _sugarLevel(value);

  switch (level) {
    case HealthLevel.normal:
      return HealthStatusResult(
        level: level,
        label: 'Normal',
        color: AppColors.success,
        message: 'Your blood sugar is within the normal range.',
      );
    case HealthLevel.low:
      return HealthStatusResult(
        level: level,
        label: 'Low',
        color: AppColors.warning,
        message: 'Your blood sugar is a little low.',
        tips: _lowSugarTips,
      );
    case HealthLevel.high:
      return HealthStatusResult(
        level: level,
        label: 'High',
        color: AppColors.danger,
        message: 'Your blood sugar is a little high.',
        tips: _highSugarTips,
      );
    case HealthLevel.critical:
      return HealthStatusResult(
        level: level,
        label: 'Critical',
        color: const Color(0xFFB71C1C),
        message:
            'Your blood sugar reading is significantly outside the safe range.',
        tips: _criticalTips,
        recommendDoctor: true,
      );
  }
}

/// Shows a color-coded result dialog immediately after a reading is saved.
/// Always shown (normal included), per the requirement that the patient
/// gets instant feedback on every reading, not just abnormal ones.
Future<void> showHealthStatusDialog(
  BuildContext context,
  HealthStatusResult result,
) {
  return showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration:
                BoxDecoration(color: result.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(result.label),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(result.message),
            if (result.tips.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Suggestions:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              ...result.tips.map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('•  '),
                        Expanded(
                            child:
                                Text(t, style: const TextStyle(fontSize: 13))),
                      ],
                    ),
                  )),
            ],
            if (result.recommendDoctor) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: result.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'This is not a diagnosis, but given how far outside the '
                  'expected range this reading is, please consider contacting '
                  'a registered doctor.',
                  style: TextStyle(fontSize: 12.5, color: result.color),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
