// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_analysis.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PossibleCondition _$PossibleConditionFromJson(Map<String, dynamic> json) =>
    PossibleCondition(
      name: json['name'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      description: json['description'] as String,
      commonSymptoms: (json['common_symptoms'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$PossibleConditionToJson(PossibleCondition instance) =>
    <String, dynamic>{
      'name': instance.name,
      'confidence': instance.confidence,
      'description': instance.description,
      'common_symptoms': instance.commonSymptoms,
    };

HealthAnalysis _$HealthAnalysisFromJson(Map<String, dynamic> json) =>
    HealthAnalysis(
      possibleConditions: (json['possible_conditions'] as List<dynamic>)
          .map((e) => PossibleCondition.fromJson(e as Map<String, dynamic>))
          .toList(),
      recommendedActions: (json['recommended_actions'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      urgencyLevel: json['urgency_level'] as String,
      generalAdvice: json['general_advice'] as String,
      medicalContext: json['medical_context'] as String,
      homeCare: json['home_care'] as String?,
      whenToSeekCare: json['when_to_seek_care'] as String,
      disclaimer: json['disclaimer'] as String,
      extractedSymptoms: (json['extracted_symptoms'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$HealthAnalysisToJson(HealthAnalysis instance) =>
    <String, dynamic>{
      'possible_conditions': instance.possibleConditions,
      'recommended_actions': instance.recommendedActions,
      'urgency_level': instance.urgencyLevel,
      'general_advice': instance.generalAdvice,
      'medical_context': instance.medicalContext,
      'home_care': instance.homeCare,
      'when_to_seek_care': instance.whenToSeekCare,
      'disclaimer': instance.disclaimer,
      'extracted_symptoms': instance.extractedSymptoms,
    };
