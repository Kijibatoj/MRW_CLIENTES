import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/utils/responsive_utils.dart';
import '../../core/utils/auth_utils.dart';
import 'onboarding_data.dart';
import '../Onboarding/login_page.dart';
import '../Onboarding/register_page.dart';
import '../../core/utils/alert_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNextPage() async {
    if (_currentPage < onboardingPages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      // Marcar el onboarding como visto cuando el usuario completa el flujo
      await AuthUtils.markOnboardingSeen();
      print('✅ Onboarding completed - marked as seen');

      if (kIsWeb) {
        Navigator.of(context).pushReplacementNamed('/register');
      } else {
        Navigator.of(context).pushReplacementNamed('/idInstructions');
      }
    }
  }

  void _skipToLogin() async {
    try {
      // LÓGICA MEJORADA: Usar los nuevos métodos de AuthUtils para mejor detección
      final userState = await AuthUtils.getUserFlowState();
      final recommendedRoute = await AuthUtils.getRecommendedRoute();
      final stateMessage = await AuthUtils.getUserStateMessage();

      print('🔍 _skipToLogin: Estado del usuario: $userState');
      print('🔍 _skipToLogin: Ruta recomendada: $recommendedRoute');
      print('🔍 _skipToLogin: Mensaje: $stateMessage');

      // Mostrar mensaje informativo al usuario
      AlertService.showInfo(
        context,
        title: 'Información',
        message: stateMessage,
        duration: const Duration(seconds: 3),
      );

      // Esperar un poco para que el usuario lea el mensaje
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        // Navegar según el estado detectado
        if (recommendedRoute == '/register') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const RegisterPage()),
          );
        } else if (recommendedRoute == '/id-instructions') {
          Navigator.of(context).pushReplacementNamed('/idInstructions');
        } else if (recommendedRoute == '/home') {
          Navigator.of(context).pushReplacementNamed('/home');
        } else {
          // '/login' u otros casos
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const LoginPage()),
          );
        }
      }

      print('✅ _skipToLogin: Navegación exitosa a $recommendedRoute');
    } catch (e) {
      print('❌ _skipToLogin: Error en navegación: $e');
      // En caso de error, ir al login como fallback
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);
    final screenHeight = ResponsiveUtils.getScreenHeight(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Fondo con efecto wave
          ClipPath(
            clipper: WaveClipper(),
            child: Container(
              height: screenHeight * (isMobile ? 0.4 : 0.45),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF413D60), Color(0xFF534E7D)],
                ),
              ),
            ),
          ),

          // Contenido principal
          SafeArea(
            child: Padding(
              padding: padding,
              child: Column(
                children: [
                  // Botón Skip en la esquina superior derecha
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          _skipToLogin();
                        },
                        child: Container(
                          margin: const EdgeInsets.only(top: 8, right: 8),
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 16 : 20,
                            vertical: isMobile ? 12 : 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Saltar',
                                style: TextStyle(
                                  fontSize:
                                      ResponsiveUtils.getResponsiveFontSize(
                                        context,
                                        isMobile ? 14 : 16,
                                      ),
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: isMobile ? 16 : 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: onboardingPages.length,
                      onPageChanged:
                          (index) => setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        final data = onboardingPages[index];
                        return AnimatedOpacity(
                          opacity: _currentPage == index ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 400),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: screenHeight * (isMobile ? 0.08 : 0.12),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE30B17).withAlpha(25),
                                  borderRadius: BorderRadius.circular(40),
                                ),
                                padding: const EdgeInsets.all(32),
                                child: Icon(
                                  data.icon,
                                  size: isMobile ? 90 : 120,
                                  color: const Color(0xFFE30B17),
                                ),
                              ),
                              SizedBox(
                                height: isMobile ? spacing * 3 : spacing * 4,
                              ),
                              Text(
                                data.title,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize:
                                      ResponsiveUtils.getResponsiveFontSize(
                                        context,
                                        22,
                                      ),
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF413D60),
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                data.description,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize:
                                      ResponsiveUtils.getResponsiveFontSize(
                                        context,
                                        16,
                                      ),
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      onboardingPages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color:
                              _currentPage == index
                                  ? const Color(0xFFE30B17)
                                  : Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: isMobile ? spacing * 3 : spacing * 4,
                    ),
                    child: Center(
                      child: ElevatedButton(
                        onPressed: _onNextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE30B17),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: EdgeInsets.symmetric(
                            vertical: isMobile ? 14 : 18,
                            horizontal: isMobile ? 28 : 36,
                          ),
                          elevation: 5,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _currentPage == onboardingPages.length - 1
                                  ? 'Comenzar'
                                  : 'Siguiente',
                              style: TextStyle(
                                fontSize: ResponsiveUtils.getResponsiveFontSize(
                                  context,
                                  isMobile ? 16 : 20,
                                ),
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: isMobile ? 10 : 14),
                            Icon(
                              _currentPage == onboardingPages.length - 1
                                  ? Icons.check
                                  : Icons.arrow_forward,
                              color: Colors.white,
                              size: isMobile ? 24 : 28,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height * 0.7);

    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.8,
      size.width * 0.5,
      size.height * 0.7,
    );

    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.6,
      size.width,
      size.height * 0.7,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
