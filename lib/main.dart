import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mrw_app_clientes/Features/SplashScreen/splash_screen.dart';
import 'Features/Onboarding/onboarding_splash.dart';
import 'Features/Onboarding/register_page.dart';
import 'Features/Onboarding/otp_verification_page.dart';
import 'Features/Home/home_page.dart';
import 'Features/Envios/form_envios.dart';
import 'Features/tracking.dart';
import 'core/utils/responsive_utils.dart';
import 'Features/Onboarding/map_picker_screen.dart';
import 'package:latlong2/latlong.dart';
import 'Features/MisEnvios/mis_envios_page.dart';
import 'Features/IdentityVerification/id_instructions_page.dart';
import 'Features/IdentityVerification/id_capture_page.dart';
import 'Features/IdentityVerification/venezuelan_id_capture_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Features/Onboarding/login_page.dart';
import 'Features/Onboarding/forgot_password_page.dart';
import 'Features/Onboarding/verify_reset_code_page.dart';
import 'Features/Onboarding/reset_password_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/register/register_cubit.dart';
import 'core/login/login_cubit.dart';
import 'core/tracking/tracking_cubit.dart';
import 'core/agencias/agencias_cubit.dart';
import 'core/envios/envios_cubit.dart';
import 'Features/Agencias/agencias_page.dart';
import 'Features/Envios/envios_page.dart';
import 'Features/Perfil/perfil_page.dart';
import 'Features/Perfil/verify_email_change_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  // Optimizar comportamiento del teclado para evitar animaciones lentas
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Configuración adicional para prevenir errores de ParentDataWidget
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
    overlays: [SystemUiOverlay.top],
  );

  // Filtrar logs de flutter_map
  debugPrint = (String? message, {int? wrapWidth}) {
    if (message != null && message.contains('flutter_map')) return;
    // ignore: avoid_print
    print(message);
  };

  // Verificar si el usuario tiene una sesión activa
  final prefs = await SharedPreferences.getInstance();
  final String? token = prefs.getString('token');
  final bool hasActiveSession = token != null && token.isNotEmpty;

  runApp(MyApp(hasActiveSession: hasActiveSession));
}

class MyApp extends StatelessWidget {
  final bool hasActiveSession;
  const MyApp({super.key, required this.hasActiveSession});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<RegisterCubit>(create: (_) => RegisterCubit()),
        BlocProvider<LoginCubit>(create: (_) => LoginCubit()),
        BlocProvider<TrackingCubit>(create: (_) => TrackingCubit()),
        BlocProvider<AgenciasCubit>(create: (_) => AgenciasCubit()),
        BlocProvider<EnviosCubit>(create: (_) => EnviosCubit()),
      ],
      child: MaterialApp(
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
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.0)),
            child: child!,
          );
        },
        initialRoute: '/',
        routes: {
          '/':
              (context) =>
                  hasActiveSession
                      ? const HomePage()
                      : const OnboardingSplash(),
          '/login': (context) => const LoginPage(),
          '/onboarding': (context) => const SplashScreen(),
          '/idInstructions': (context) => const IdInstructionsPage(),
          '/idCapture': (context) => const IdCapturePage(),
          '/venezuelanIdCapture': (context) => const VenezuelanIdCapturePage(),
          '/register': (context) => const RegisterPage(),
          '/otpVerification': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>?;
            return OTPVerificationPage(
              email: args?['email'] ?? '',
              userName: args?['userName'] ?? '',
            );
          },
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
          '/envios': (context) => const EnviosPage(),
          '/agencias': (context) => const AgenciasPage(),
          '/forgot-password': (context) => const ForgotPasswordPage(),
          '/verify-reset-code': (context) => const VerifyResetCodePage(),
          '/reset-password': (context) => const ResetPasswordPage(),
          '/perfil': (context) => const PerfilPage(),
          '/verify-email-change': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments
                    as Map<String, dynamic>?;
            return VerifyEmailChangePage(newEmail: args?['newEmail'] ?? '');
          },
        },
      ),
    );
  }
}
