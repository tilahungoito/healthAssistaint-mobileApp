import 'package:json_annotation/json_annotation.dart';

part 'health_analysis.g.dart';

@JsonSerializable()
class PossibleCondition {
  final String name;
  final double confidence;
  final String description;
  @JsonKey(name: 'common_symptoms')
  final List<String> commonSymptoms;

  PossibleCondition({
    required this.name,
    required this.confidence,
    required this.description,
    required this.commonSymptoms,
  });

  factory PossibleCondition.fromJson(Map<String, dynamic> json) =>
      _$PossibleConditionFromJson(json);
  Map<String, dynamic> toJson() => _$PossibleConditionToJson(this);
}

@JsonSerializable()
class HealthAnalysis {
  @JsonKey(name: 'possible_conditions')
  final List<PossibleCondition> possibleConditions;
  @JsonKey(name: 'recommended_actions')
  final List<String> recommendedActions;
  @JsonKey(name: 'urgency_level')
  final String urgencyLevel;
  @JsonKey(name: 'general_advice')
  final String generalAdvice;
  @JsonKey(name: 'medical_context')
  final String medicalContext;
  @JsonKey(name: 'home_care')
  final String? homeCare;
  @JsonKey(name: 'when_to_seek_care')
  final String whenToSeekCare;
  final String disclaimer;
  @JsonKey(name: 'extracted_symptoms')
  final List<String>? extractedSymptoms;

  HealthAnalysis({
    required this.possibleConditions,
    required this.recommendedActions,
    required this.urgencyLevel,
    required this.generalAdvice,
    required this.medicalContext,
    this.homeCare,
    required this.whenToSeekCare,
    required this.disclaimer,
    this.extractedSymptoms,
  });

  factory HealthAnalysis.fromJson(Map<String, dynamic> json) =>
      _$HealthAnalysisFromJson(json);
  Map<String, dynamic> toJson() => _$HealthAnalysisToJson(this);
}

