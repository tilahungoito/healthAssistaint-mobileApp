import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../providers/health_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/health_service.dart';
import '../../models/health_analysis.dart';

class HealthAnalysisScreen extends StatefulWidget {
  final HealthService healthService;

  const HealthAnalysisScreen({super.key, required this.healthService});

  @override
  State<HealthAnalysisScreen> createState() => _HealthAnalysisScreenState();
}

class _HealthAnalysisScreenState extends State<HealthAnalysisScreen> {
  final _inputController = TextEditingController();
  final _ageController = TextEditingController();
  final _conditionController = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _selectedGender = 'Female';
  final List<String> _conditions = [];

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    // Add default condition as shown in design
    _conditions.add('Asthma');
  }

  Future<void> _initializeSpeech() async {
    await _speech.initialize();
  }

  void _startListening() async {
    if (!_speech.isAvailable) {
      await _initializeSpeech();
    }
    
    if (!_speech.isAvailable) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech recognition not available')),
      );
      return;
    }

    setState(() {
      _isListening = true;
    });

    await _speech.listen(
      onResult: (result) {
        setState(() {
          _inputController.text = result.recognizedWords;
          if (result.finalResult) {
            _isListening = false;
          }
        });
      },
    );
  }

  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
    });
  }

  void _addCondition(String condition) {
    if (condition.trim().isNotEmpty && !_conditions.contains(condition.trim())) {
      setState(() {
        _conditions.add(condition.trim());
        _conditionController.clear();
      });
    }
  }

  void _removeCondition(String condition) {
    setState(() {
      _conditions.remove(condition);
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _ageController.dispose();
    _conditionController.dispose();
    _speech.stop();
    super.dispose();
  }

  Future<void> _handleAnalyze() async {
    if (_inputController.text.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please describe your symptoms')),
      );
      return;
    }

    final healthProvider = Provider.of<HealthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    await healthProvider.analyzeSymptoms(
      userInput: _inputController.text,
      additionalContext: {
        'age': int.tryParse(_ageController.text) ?? 30,
        'gender': _selectedGender,
        'conditions': _conditions,
      },
      language: languageProvider.currentLanguage,
    );

    if (!mounted) return;

    if (healthProvider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(healthProvider.error!),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final healthProvider = Provider.of<HealthProvider>(context);
    final t = languageProvider.translate;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // New Consultation Section
            const Text(
              'New Consultation',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C2C2C),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Describe your symptoms or use the microphone to speak.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            // Symptoms Input with Microphone
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                children: [
                  TextField(
                    controller: _inputController,
                    maxLines: 8,
                    decoration: InputDecoration(
                      hintText:
                          'e.g. I woke up with a sharp headache and sensitivity to light. I\'ve also been feeling unusually tired for the past two days...',
                      hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(20),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: _isListening ? _stopListening : _startListening,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF4CAF50).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isListening ? Icons.mic : Icons.mic_none,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // About You Section
            const Text(
              'About You',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C2C2C),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Age',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF2C2C2C),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '--',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Biological Sex',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF2C2C2C),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildGenderButton('Male', 'Male'),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildGenderButton('Female', 'Female'),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildGenderButton('Other', 'Prefer not to say'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Existing Conditions Section
            const Text(
              'Existing Conditions / Medications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C2C2C),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ..._conditions.map((condition) => _buildConditionTag(condition)),
                  SizedBox(
                    width: 200,
                    child: TextField(
                      controller: _conditionController,
                      decoration: InputDecoration(
                        hintText: 'Type to search...',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                      ),
                      onSubmitted: _addCondition,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            // Analyze Button
            ElevatedButton(
              onPressed: healthProvider.isLoading ? null : _handleAnalyze,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: healthProvider.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.bar_chart, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Analyze Health Data',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            // Privacy Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock, size: 14, color: Colors.grey[500]),
                const SizedBox(width: 6),
                Text(
                  'Your data is encrypted and private',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Analysis Results
            if (healthProvider.analysis != null) ...[
              _buildAnalysisCard(healthProvider.analysis!, t),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGenderButton(String label, String value) {
    final isSelected = _selectedGender == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGender = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4CAF50) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF4CAF50) : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF2C2C2C),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildConditionTag(String condition) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF4CAF50).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            condition,
            style: const TextStyle(
              color: Color(0xFF2C2C2C),
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => _removeCondition(condition),
            child: Icon(
              Icons.close,
              size: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisCard(HealthAnalysis analysis, String Function(String) t) {
    Color urgencyColor;
    IconData urgencyIcon;

    switch (analysis.urgencyLevel.toLowerCase()) {
      case 'high':
      case 'emergency':
        urgencyColor = Colors.red;
        urgencyIcon = Icons.warning;
        break;
      case 'medium':
        urgencyColor = Colors.orange;
        urgencyIcon = Icons.info;
        break;
      default:
        urgencyColor = Colors.green;
        urgencyIcon = Icons.check_circle;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: urgencyColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: urgencyColor),
              ),
              child: Row(
                children: [
                  Icon(urgencyIcon, color: urgencyColor),
                  const SizedBox(width: 8),
                  Text(
                    'Urgency: ${analysis.urgencyLevel.toUpperCase()}',
                    style: TextStyle(
                      color: urgencyColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (analysis.possibleConditions.isNotEmpty) ...[
              Text(
                'Possible Conditions',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              ...analysis.possibleConditions.map((condition) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(condition.name),
                    subtitle: Text(condition.description),
                    trailing: Text(
                      '${(condition.confidence * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
            ],
            Text(
              'General Advice',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(analysis.generalAdvice),
            const SizedBox(height: 16),
            Text(
              'Recommended Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            ...analysis.recommendedActions.map((action) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle, size: 20, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(child: Text(action)),
                  ],
                ),
              );
            }),
            if (analysis.homeCare != null) ...[
              const SizedBox(height: 16),
              Text(
                'Home Care',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(analysis.homeCare!),
            ],
            const SizedBox(height: 16),
            Text(
              'When to Seek Care',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(analysis.whenToSeekCare),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                analysis.disclaimer,
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

