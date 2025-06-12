import 'package:flutter/material.dart';
import 'dart:async';

class OnboardingSplash extends StatefulWidget {
  const OnboardingSplash({Key? key}) : super(key: key);

  @override
  State<OnboardingSplash> createState() => _OnboardingSplashState();
}

class _OnboardingSplashState extends State<OnboardingSplash> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      Navigator.of(context).pushReplacementNamed('/splashScreen');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF303054),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/mrw-logo-blanco.png', width: 180),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
