import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final t = languageProvider.translate;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('about'),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                const Icon(
                  Icons.medical_services,
                  size: 64,
                  color: Colors.indigo,
                ),
                const SizedBox(height: 16),
                Text(
                  'AI Health Assistant',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Your smarter path to proactive care. Connect with our AI models for differential symptom checks, malaria screening, personalized lifestyle recommendations, and rapid facility lookups.',
                ),
                const SizedBox(height: 24),
                Text(
                  'Features',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                const ListTile(
                  leading: Icon(Icons.check_circle, color: Colors.green),
                  title: Text('AI Health Analysis'),
                ),
                const ListTile(
                  leading: Icon(Icons.check_circle, color: Colors.green),
                  title: Text('AI Doctor Consultation'),
                ),
                const ListTile(
                  leading: Icon(Icons.check_circle, color: Colors.green),
                  title: Text('Health Facility Finder'),
                ),
                const ListTile(
                  leading: Icon(Icons.check_circle, color: Colors.green),
                  title: Text('Malaria Detection'),
                ),
                const ListTile(
                  leading: Icon(Icons.check_circle, color: Colors.green),
                  title: Text('Health History'),
                ),
                const ListTile(
                  leading: Icon(Icons.check_circle, color: Colors.green),
                  title: Text('Multi-language Support'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

