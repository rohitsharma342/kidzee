import 'package:flutter/material.dart';
import '../config/theme.dart';
import 'routes.dart';
import '../screens/splash_screen.dart';

class KidzeeApp extends StatelessWidget {
  const KidzeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kidzee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.generateRoute,
      home: const SplashScreen(),
    );
  }
}