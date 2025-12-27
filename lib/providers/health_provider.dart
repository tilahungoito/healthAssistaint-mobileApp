import 'package:flutter/foundation.dart';
import '../models/health_analysis.dart';
import '../services/health_service.dart';

class HealthProvider with ChangeNotifier {
  final HealthService _healthService;
  HealthAnalysis? _analysis;
  bool _isLoading = false;
  String? _error;

  HealthProvider(this._healthService);

  HealthAnalysis? get analysis => _analysis;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> analyzeSymptoms({
    required String userInput,
    Map<String, dynamic>? additionalContext,
    String language = 'en',
  }) async {
    _isLoading = true;
    _error = null;
    _analysis = null;
    notifyListeners();

    try {
      _analysis = await _healthService.analyzeSymptoms(
        userInput: userInput,
        additionalContext: additionalContext,
        language: language,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
      _analysis = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> analyzeBodyScan({
    required String scanDescription,
    required String scanType,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _healthService.analyzeBodyScan(
        scanDescription: scanDescription,
        scanType: scanType,
      );
      _error = null;
      return result;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearAnalysis() {
    _analysis = null;
    _error = null;
    notifyListeners();
  }
}

