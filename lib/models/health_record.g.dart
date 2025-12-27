// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HealthRecord _$HealthRecordFromJson(Map<String, dynamic> json) => HealthRecord(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      symptoms: json['symptoms'] as String? ?? '',
      userInput: json['userInput'] as String? ?? '',
      aiResult:
          (json['aiResult'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      modelVersion: json['modelVersion'] as String? ?? 'v1',
      createdAt: DateTime.parse(
        (json['createdAt'] as String?) ??
            DateTime.now().toIso8601String(),
      ),
    );

Map<String, dynamic> _$HealthRecordToJson(HealthRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'symptoms': instance.symptoms,
      'userInput': instance.userInput,
      'aiResult': instance.aiResult,
      'modelVersion': instance.modelVersion,
      'createdAt': instance.createdAt.toIso8601String(),
    };
