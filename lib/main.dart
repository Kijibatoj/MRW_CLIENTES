import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mrw_app_clientes/Features/SplashScreen/SplashScreen.dart';
import 'Features/Onboarding/onboarding_splash.dart';
import 'Features/Onboarding/register_page.dart';
import 'Features/Home/home_page.dart';
import 'Features/Envios/formEnvios.dart';
import 'Features/Tracking.dart';
import 'core/utils/responsive_utils.dart';
import 'Features/Onboarding/map_picker_screen.dart';
import 'package:latlong2/latlong.dart';
import 'Features/MisEnvios/mis_envios_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MRW',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: const Color(0xFF303054),
        textTheme: TextTheme(
          displayLarge: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 32),
            fontWeight: FontWeight.bold,
          ),
          displayMedium: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 24),
            fontWeight: FontWeight.bold,
          ),
          bodyLarge: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 16),
          ),
          bodyMedium: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
          ),
        ),
      ),
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', ''),
        Locale('en', ''),
      ],
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: child!,
        );
      },
      initialRoute: '/',
      routes: {
        '/': (context) => const OnboardingSplash(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
        '/splashScreen': (context) => const SplashScreen(),
        '/formEnvios': (context) => const ConsolidacionEnvioScreen(),
        '/tracking': (context) => const TrackingPage(),
        '/mapPicker': (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments
                  as Map<String, dynamic>?;
          final initialPosition =
              args != null && args['initialPosition'] != null
                  ? args['initialPosition'] as LatLng
                  : LatLng(10.4806, -66.9036); // Default: Caracas
          return MapPickerScreen(initialPosition: initialPosition);
        },
        '/misEnvios': (context) => const MisEnviosPage(),
      },
    );
  }
}
