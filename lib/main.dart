import 'package:flutter/material.dart';
import 'slpash/splash_screen.dart';
import 'onboarding/onboarding_screen.dart';
import 'setup/setup_screen.dart';
import 'main_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize notification service
  final notificationService = NotificationService();
  await notificationService.initialize();
  
  runApp(const WaterGenieApp());
}

class WaterGenieApp extends StatelessWidget {
  const WaterGenieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Water Genie',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/', // Bắt đầu với Splash Screen
      routes: {
        '/': (context) => const SplashScreen(),
        '/onboarding': (context) => OnboardingScreen(),
        '/setup': (context) => SetupScreen(),
        '/main': (context) => MainScreen(),
      },
    );
  }
}
