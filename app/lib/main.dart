import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/splash_screen.dart';
import 'services/tflite_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize our TFLite ML Service
  final TfliteService tfliteService = TfliteService();

  runApp(OculoScreenApp(tfliteService: tfliteService));
}

class OculoScreenApp extends StatelessWidget {
  final TfliteService tfliteService;

  const OculoScreenApp({super.key, required this.tfliteService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OculoScreen DR',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: SplashScreen(tfliteService: tfliteService),
    );
  }
}
