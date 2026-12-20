import '../../../core/utils/localized_text.dart';

class CookingStep {
  const CookingStep({
    required this.stepNumber,
    required this.instruction,
    this.image,
    this.durationMinutes,
  });

  factory CookingStep.fromJson(Map<String, dynamic> json) => CookingStep(
    stepNumber: json['stepNumber'] as int,
    instruction: LocalizedText.fromJson(json['instruction']),
    image: json['image'] as String?,
    durationMinutes: json['durationMinutes'] as int?,
  );

  final int stepNumber;
  final LocalizedText instruction;
  final String? image;
  final int? durationMinutes;
}
