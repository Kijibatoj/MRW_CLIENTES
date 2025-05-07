import 'package:flutter/material.dart';
import 'Features/Onboarding/onboarding_splash.dart';
import 'Features/Onboarding/register_page.dart';
import 'Features/Home/home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MRW',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: const Color(0xFF303054),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const OnboardingSplash(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
      },
    );
  }
}
