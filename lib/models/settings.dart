import 'package:json_annotation/json_annotation.dart';

part 'settings.g.dart';

@JsonSerializable()
class PersonalSettings {
  final String id;
  @JsonKey(name: 'userId')
  final String userId;
  final String language;
  final String units;
  @JsonKey(name: 'alertThreshold')
  final int alertThreshold;
  @JsonKey(name: 'lastUpdated')
  final DateTime lastUpdated;

  PersonalSettings({
    required this.id,
    required this.userId,
    required this.language,
    required this.units,
    required this.alertThreshold,
    required this.lastUpdated,
  });

  factory PersonalSettings.fromJson(Map<String, dynamic> json) =>
      _$PersonalSettingsFromJson(json);
  Map<String, dynamic> toJson() => _$PersonalSettingsToJson(this);
}

