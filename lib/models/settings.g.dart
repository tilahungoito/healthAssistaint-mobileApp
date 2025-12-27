// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersonalSettings _$PersonalSettingsFromJson(Map<String, dynamic> json) =>
    PersonalSettings(
      id: json['id'] as String,
      userId: json['userId'] as String,
      language: json['language'] as String,
      units: json['units'] as String,
      alertThreshold: (json['alertThreshold'] as num).toInt(),
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );

Map<String, dynamic> _$PersonalSettingsToJson(PersonalSettings instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'language': instance.language,
      'units': instance.units,
      'alertThreshold': instance.alertThreshold,
      'lastUpdated': instance.lastUpdated.toIso8601String(),
    };
