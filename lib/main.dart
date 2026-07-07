import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const AIRunnerApplication());
}

class AIRunnerApplication extends StatelessWidget {
  const AIRunnerApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Endless Runner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0E14),
      ),
      home: const SplashScreen(),
    );
  }
}