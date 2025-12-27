import 'package:json_annotation/json_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'health_record.g.dart';

@JsonSerializable()
class HealthRecord {
  final String id;
  @JsonKey(name: 'userId')
  final String userId;
  final String symptoms;
  @JsonKey(name: 'userInput')
  final String userInput;
  @JsonKey(name: 'aiResult')
  final Map<String, dynamic> aiResult;
  @JsonKey(name: 'modelVersion')
  final String modelVersion;
  @JsonKey(name: 'createdAt')
  final DateTime createdAt;

  HealthRecord({
    required this.id,
    required this.userId,
    required this.symptoms,
    required this.userInput,
    required this.aiResult,
    required this.modelVersion,
    required this.createdAt,
  });

  factory HealthRecord.fromJson(Map<String, dynamic> json) =>
      _$HealthRecordFromJson(json);
  Map<String, dynamic> toJson() => _$HealthRecordToJson(this);

  /// Create HealthRecord from Firestore document
  factory HealthRecord.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return HealthRecord(
      id: doc.id,
      userId: data['userId'] as String,
      symptoms: data['symptoms'] as String,
      userInput: data['userInput'] as String,
      aiResult: data['aiResult'] as Map<String, dynamic>,
      modelVersion: data['modelVersion'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Convert HealthRecord to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'symptoms': symptoms,
      'userInput': userInput,
      'aiResult': aiResult,
      'modelVersion': modelVersion,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
