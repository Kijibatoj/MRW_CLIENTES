import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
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
import 'Features/IdentityVerification/id_instructions_page.dart';
import 'Features/IdentityVerification/id_capture_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Features/Onboarding/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  // Filtrar logs de flutter_map
  debugPrint = (String? message, {int? wrapWidth}) {
    if (message != null && message.contains('flutter_map')) return;
    print(message);
  };

  // Verificar si el usuario ya se registró o inició sesión
  final prefs = await SharedPreferences.getInstance();
  final bool userRegistered = prefs.getBool('user_registered') ?? false;

  runApp(MyApp(userRegistered: userRegistered));
}

class MyApp extends StatelessWidget {
  final bool userRegistered;
  const MyApp({super.key, required this.userRegistered});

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
      supportedLocales: const [Locale('es', ''), Locale('en', '')],
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: child!,
        );
      },
      initialRoute: '/',
      routes: {
        '/':
            (context) =>
                userRegistered ? const LoginPage() : const OnboardingSplash(),
        '/login': (context) => const LoginPage(),
        '/idInstructions': (context) => const IdInstructionsPage(),
        '/idCapture': (context) => const IdCapturePage(),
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
