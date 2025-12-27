import '../models/health_record.dart';

/// Base interface for health history services
/// Both HealthHistoryService and FirestoreHealthService implement this
abstract class HealthHistoryServiceBase {
  /// Get health history for the current user
  Future<HealthHistoryResponse> getHealthHistory();

  /// Delete a health record
  Future<void> deleteHealthRecord(String recordId);

  /// Bulk delete health records
  Future<void> bulkDeleteHealthRecords(List<String> recordIds);
}

/// Health history response model
class HealthHistoryResponse {
  final List<HealthRecord> records;
  final Map<String, dynamic> analysis;
  final Map<String, dynamic> stats;

  HealthHistoryResponse({
    required this.records,
    required this.analysis,
    required this.stats,
  });

  /// Factory constructor for creating from JSON
  factory HealthHistoryResponse.fromJson(Map<String, dynamic> json) {
    return HealthHistoryResponse(
      records: (json['records'] as List<dynamic>)
          .map((e) => HealthRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      analysis: json['analysis'] as Map<String, dynamic>,
      stats: json['stats'] as Map<String, dynamic>,
    );
  }
}


