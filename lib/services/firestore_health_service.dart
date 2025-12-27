import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/health_record.dart';
import '../services/firebase_service.dart';
import 'health_history_service_base.dart';

/// Firestore service for health records
/// Maintains similar interface to HealthHistoryService for easy migration
class FirestoreHealthService implements HealthHistoryServiceBase {
  final FirebaseFirestore _firestore = FirebaseService.firestore;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get the current user ID
  String? get _userId => _auth.currentUser?.uid;

  /// Collection reference for health records
  CollectionReference<Map<String, dynamic>> get _healthRecordsCollection =>
      _firestore.collection('health_records');

  /// Get health history for the current user
  @override
  Future<HealthHistoryResponse> getHealthHistory() async {
    try {
      // Check authentication first
      final userId = _userId;
      if (userId == null) {
        print('[FirestoreHealthService] User not authenticated - currentUser: ${_auth.currentUser?.uid}');
        throw Exception('User not authenticated. Please sign in to view your health history.');
      }

      print('[FirestoreHealthService] Fetching health history for user: $userId');

      final querySnapshot = await _healthRecordsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      print('[FirestoreHealthService] Found ${querySnapshot.docs.length} records');

      final records = querySnapshot.docs
          .map((doc) {
            try {
              return HealthRecord.fromFirestore(doc);
            } catch (e) {
              print('[FirestoreHealthService] Error parsing record ${doc.id}: $e');
              rethrow;
            }
          })
          .toList();

      // Calculate stats
      final stats = _calculateStats(records);

      // Generate analysis
      final analysis = _generateAnalysis(records);

      print('[FirestoreHealthService] Successfully retrieved ${records.length} records');

      return HealthHistoryResponse(
        records: records,
        analysis: analysis,
        stats: stats,
      );
    } on FirebaseException catch (e) {
      print('[FirestoreHealthService] FirebaseException: ${e.code} - ${e.message}');
      // Handle Firestore-specific errors
      if (e.code == 'permission-denied' || e.message?.contains('PERMISSION_DENIED') == true) {
        throw Exception(
          'Firestore API is not enabled. Please enable it at:\n'
          'https://console.cloud.google.com/apis/library/firestore.googleapis.com?project=healthassistantai-9c35b\n\n'
          'Or switch to REST API in main.dart (see FIX_FIRESTORE_ERROR.md)'
        );
      }
      if (e.code == 'unavailable' || e.message?.contains('UNAVAILABLE') == true) {
        throw Exception(
          'Firestore service is temporarily unavailable. Please try again later.'
        );
      }
      throw Exception('Firestore error: ${e.message ?? e.code}');
    } catch (e, stackTrace) {
      print('[FirestoreHealthService] Error fetching health history: $e');
      print('[FirestoreHealthService] Stack trace: $stackTrace');
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to fetch health history: $e');
    }
  }

  /// Save a health record
  Future<String> saveHealthRecord(HealthRecord record) async {
    try {
      if (_userId == null) {
        throw Exception('User not authenticated');
      }

      // Ensure userId matches current user
      final recordWithUserId = HealthRecord(
        id: record.id,
        userId: _userId!,
        symptoms: record.symptoms,
        userInput: record.userInput,
        aiResult: record.aiResult,
        modelVersion: record.modelVersion,
        createdAt: record.createdAt,
      );

      final docRef = await _healthRecordsCollection.add(
        recordWithUserId.toFirestore(),
      );

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to save health record: $e');
    }
  }

  /// Delete a health record
  @override
  Future<void> deleteHealthRecord(String recordId) async {
    try {
      if (_userId == null) {
        throw Exception('User not authenticated');
      }

      // Verify ownership before deleting
      final doc = await _healthRecordsCollection.doc(recordId).get();
      if (!doc.exists) {
        throw Exception('Record not found');
      }

      final data = doc.data();
      if (data?['userId'] != _userId) {
        throw Exception('Unauthorized: Record does not belong to user');
      }

      await _healthRecordsCollection.doc(recordId).delete();
    } catch (e) {
      throw Exception('Failed to delete record: $e');
    }
  }

  /// Bulk delete health records
  @override
  Future<void> bulkDeleteHealthRecords(List<String> recordIds) async {
    try {
      if (_userId == null) {
        throw Exception('User not authenticated');
      }

      final batch = _firestore.batch();

      for (final recordId in recordIds) {
        final docRef = _healthRecordsCollection.doc(recordId);
        final doc = await docRef.get();

        if (doc.exists && doc.data()?['userId'] == _userId) {
          batch.delete(docRef);
        }
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete records: $e');
    }
  }

  /// Calculate statistics from records
  Map<String, dynamic> _calculateStats(List<HealthRecord> records) {
    if (records.isEmpty) {
      return {
        'totalRecords': 0,
        'averageConfidence': 0.0,
        'mostCommonCondition': null,
      };
    }

    // Count conditions
    final conditionCounts = <String, int>{};
    double totalConfidence = 0.0;
    int conditionCount = 0;

    for (final record in records) {
      final conditions = record.aiResult['possible_conditions'] as List?;
      if (conditions != null) {
        for (final condition in conditions) {
          if (condition is Map) {
            final name = condition['name'] as String?;
            final confidence = condition['confidence'] as double?;
            if (name != null) {
              conditionCounts[name] = (conditionCounts[name] ?? 0) + 1;
            }
            if (confidence != null) {
              totalConfidence += confidence;
              conditionCount++;
            }
          }
        }
      }
    }

    final mostCommonCondition = conditionCounts.isEmpty
        ? null
        : conditionCounts.entries
            .reduce((a, b) => a.value > b.value ? a : b)
            .key;

    return {
      'totalRecords': records.length,
      'averageConfidence': conditionCount > 0 ? totalConfidence / conditionCount : 0.0,
      'mostCommonCondition': mostCommonCondition,
    };
  }

  /// Generate analysis from records
  Map<String, dynamic> _generateAnalysis(List<HealthRecord> records) {
    return {
      'totalRecords': records.length,
      'dateRange': records.isEmpty
          ? null
          : {
              'start': records.last.createdAt.toIso8601String(),
              'end': records.first.createdAt.toIso8601String(),
            },
    };
  }
}

// HealthHistoryResponse is now defined in health_history_service_base.dart





