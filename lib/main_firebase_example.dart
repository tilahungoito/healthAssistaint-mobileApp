/// Main entry point for the app using Firebase
/// 
/// IMPORTANT: Make sure Firebase is initialized before running the app!
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/firebase_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/health_service.dart';
import 'services/ai_doctor_service.dart';
import 'services/facilities_service.dart';
import 'services/malaria_service.dart';
import 'services/firestore_health_service.dart';
import 'providers/auth_provider.dart';
import 'providers/language_provider.dart';
import 'providers/health_provider.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase BEFORE running the app
  await FirebaseService.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize Firebase services
    final authService = FirebaseAuthService();
    final healthService = HealthService(authService);
    final aiDoctorService = AIDoctorService(authService);
    final facilitiesService = FacilitiesService();
    final malariaService = MalariaService();
    
    // Use Firestore for health history instead of REST API
    final healthHistoryService = FirestoreHealthService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => HealthProvider(healthService)),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, _) {
          return MaterialApp(
            title: 'AI Health Assistant',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
              useMaterial3: true,
            ),
            home: Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                if (authProvider.isLoading) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                final isSignedIn = authProvider.isAuthenticated;
                final isGuest = authProvider.isGuest;

                return (isSignedIn || isGuest)
                    ? DashboardScreen(
                        healthService: healthService,
                        aiDoctorService: aiDoctorService,
                        facilitiesService: facilitiesService,
                        malariaService: malariaService,
                        healthHistoryService: healthHistoryService,
                      )
                    : const AuthScreen();
              },
            ),
          );
        },
      ),
    );
  }
}





