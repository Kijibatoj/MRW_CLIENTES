import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/utils/responsive_utils.dart';
import '../../core/utils/auth_utils.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  String? _userName;
  String? _userEmail;
  AnimationController? _waveController;

  @override
  void initState() {
    super.initState();
    _checkOnboardingAndLoadUser();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  Future<void> _checkOnboardingAndLoadUser() async {
    print('🔍 _checkOnboardingAndLoadUser: Iniciando verificación...');

    final seen = await AuthUtils.isOnboardingSeen();
    print('🔍 _checkOnboardingAndLoadUser: Onboarding visto? $seen');

    if (!seen) {
      print(
        '❌ _checkOnboardingAndLoadUser: Onboarding NO visto, redirigiendo...',
      );
      if (mounted) {
        Navigator.of(
          context,
          rootNavigator: true,
        ).pushReplacementNamed('/onboarding');
        return;
      }
    }

    print(
      '✅ _checkOnboardingAndLoadUser: Onboarding OK, cargando información de usuario...',
    );
    await _loadUserInfo();
  }

  @override
  void dispose() {
    _waveController?.dispose();
    super.dispose();
  }

  Future<void> _loadUserInfo() async {
    print('🔍 _loadUserInfo: Iniciando carga de información del usuario...');

    // Debug: Mostrar todos los datos guardados
    await AuthUtils.debugAllStoredData();

    // Verificar si el usuario está autenticado
    final isAuthenticated = await AuthUtils.isUserAuthenticated();
    print('🔍 _loadUserInfo: Usuario autenticado? $isAuthenticated');

    if (!isAuthenticated) {
      print('❌ _loadUserInfo: Usuario NO autenticado, redirigiendo a login...');
      if (mounted) {
        Navigator.of(
          context,
          rootNavigator: true,
        ).pushReplacementNamed('/login');
        return;
      }
    }

    // Obtener información del usuario
    final userName = await AuthUtils.getUserName();
    final userEmail = await AuthUtils.getUserEmail();

    print('🔍 _loadUserInfo: Nombre obtenido: $userName');
    print('🔍 _loadUserInfo: Email obtenido: $userEmail');

    setState(() {
      _userName = userName;
      _userEmail = userEmail;
    });

    print(
      '🔍 _loadUserInfo: Estado actualizado - _userName: $_userName, _userEmail: $_userEmail',
    );
  }

  Future<void> _logout() async {
    if (mounted) {
      // Limpiar toda la sesión del usuario usando AuthUtils
      await AuthUtils.clearAuthData();

      Navigator.of(context, rootNavigator: true).pushReplacementNamed('/login');
    }
  }

  Future<void> _openWhatsApp() async {
    const String phoneNumber = '584142481189';

    // Lista de URLs a probar en orden de preferencia
    final List<Map<String, dynamic>> whatsappUrls = [
      {
        'url': 'whatsapp://send?phone=$phoneNumber',
        'mode': LaunchMode.platformDefault,
        'description': 'Protocolo nativo de WhatsApp',
      },
      {
        'url': 'https://wa.me/$phoneNumber',
        'mode': LaunchMode.externalApplication,
        'description': 'URL web de WhatsApp',
      },
      {
        'url': 'https://api.whatsapp.com/send?phone=$phoneNumber',
        'mode': LaunchMode.externalApplication,
        'description': 'API de WhatsApp',
      },
    ];

    bool launched = false;
    List<String> attemptResults = [];

    for (Map<String, dynamic> urlData in whatsappUrls) {
      try {
        final String urlString = urlData['url'];
        final LaunchMode mode = urlData['mode'];
        final String description = urlData['description'];
        final Uri url = Uri.parse(urlString);

        print('Intentando abrir: $description ($urlString)');

        // Verificar si se puede lanzar la URL
        bool canLaunch = await canLaunchUrl(url);
        print('¿Se puede lanzar $urlString? $canLaunch');

        if (canLaunch) {
          try {
            bool result = await launchUrl(url, mode: mode);
            print('Resultado de launchUrl para $urlString: $result');

            if (result) {
              launched = true;
              attemptResults.add('✅ $description: Exitoso');

              // Mostrar mensaje de éxito
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Abriendo WhatsApp...'),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
              break;
            } else {
              attemptResults.add('❌ $description: launchUrl retornó false');
            }
          } catch (launchError) {
            print('Error al hacer launchUrl para $urlString: $launchError');
            attemptResults.add(
              '❌ $description: Error al lanzar - $launchError',
            );
          }
        } else {
          attemptResults.add('❌ $description: canLaunchUrl retornó false');
        }
      } catch (e) {
        print('Error general con URL ${urlData['url']}: $e');
        attemptResults.add('❌ ${urlData['description']}: Error general - $e');
        continue;
      }
    }

    if (!launched && mounted) {
      print('No se pudo abrir WhatsApp. Resultados de intentos:');
      for (String result in attemptResults) {
        print(result);
      }
      // Si ningún método funcionó, mostrar opciones al usuario
      _showWhatsAppFallback(attemptResults);
    }
  }

  void _showWhatsAppFallback([List<String>? attemptResults]) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Contactar MRW'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('No se pudo abrir WhatsApp automáticamente.'),
                const SizedBox(height: 16),
                const Text('Puedes contactarnos por WhatsApp:'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.phone, color: Colors.green),
                    const SizedBox(width: 8),
                    const Text('+58 414-248-1189'),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'O visita: https://wa.me/584142481189',
                  style: TextStyle(fontSize: 12, color: Colors.blue),
                ),
                if (attemptResults != null && attemptResults.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Información técnica:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  ...attemptResults.map(
                    (result) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        result,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cerrar'),
            ),
            TextButton(
              onPressed: () async {
                // Intentar abrir en el navegador web
                final Uri webUrl = Uri.parse('https://wa.me/584142481189');
                if (await canLaunchUrl(webUrl)) {
                  await launchUrl(webUrl, mode: LaunchMode.platformDefault);
                }
                if (mounted) Navigator.of(context).pop();
              },
              child: const Text('Abrir en navegador'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _testUserData() async {
    print('🧪 _testUserData: Simulando datos de usuario para testing...');

    // Marcar onboarding como visto
    await AuthUtils.markOnboardingSeen();

    // Datos de prueba
    const testUserData = {
      'nombre': 'Usuario de Prueba',
      'correo': 'test@example.com',
      'documento': '12345678',
      'telefono': '1234567890',
      'ciudad': 'Caracas',
    };

    const testToken = 'test_token_1234567890abcdef';

    // Guardar datos de prueba
    await AuthUtils.saveUserSession(token: testToken, userData: testUserData);

    // Recargar datos
    await _loadUserInfo();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Datos de prueba guardados y cargados'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);
    final isMobile = ResponsiveUtils.isMobile(context);
    final Color mainBlue = const Color(0xFF413D60);
    final Color mainRed = Colors.red;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // Wave superior animada (siempre visible)
          AnimatedBuilder(
            animation: _waveController!,
            builder: (context, child) {
              return ClipPath(
                clipper: AnimatedWaveClipper(_waveController!.value),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.22,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF413D60), Color(0xFF534E7D)],
                    ),
                  ),
                ),
              );
            },
          ),
          // Wave inferior animada (invertida, siempre visible)
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedBuilder(
              animation: _waveController!,
              builder: (context, child) {
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.rotationX(3.14159),
                  child: ClipPath(
                    clipper: AnimatedWaveClipper(_waveController!.value),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.22,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Color(0xFF413D60), Color(0xFF534E7D)],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Logo MRW centrado sobre la wave superior
          Positioned(
            top: MediaQuery.of(context).size.height * 0.06,
            left: 0,
            right: 0,
            child: Center(
              child: Image.asset(
                'assets/mrw-logo-blanco.png',
                width: isMobile ? 180 : 220,
                fit: BoxFit.contain,
              ),
            ),
          ),
          // Botón de cerrar sesión
          Positioned(
            top: MediaQuery.of(context).size.height * 0.04,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.logout, color: Colors.red, size: 28),
              tooltip: 'Cerrar sesión',
              onPressed: _logout,
            ),
          ),
          // Botón de debug temporal
          Positioned(
            top: MediaQuery.of(context).size.height * 0.04,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.bug_report, color: Colors.blue, size: 28),
              tooltip: 'Debug datos',
              onPressed: () {
                showDialog(
                  context: context,
                  builder:
                      (context) => AlertDialog(
                        title: const Text('Debug - Datos de Usuario'),
                        content: const Text('¿Qué quieres hacer?'),
                        actions: [
                          TextButton(
                            onPressed: () async {
                              Navigator.pop(context);
                              await AuthUtils.debugAllStoredData();
                              await _loadUserInfo();
                            },
                            child: const Text('Ver datos guardados'),
                          ),
                          TextButton(
                            onPressed: () async {
                              Navigator.pop(context);
                              await _testUserData();
                            },
                            child: const Text('Probar con datos simulados'),
                          ),
                          TextButton(
                            onPressed: () async {
                              Navigator.pop(context);
                              await AuthUtils.clearAuthData();
                              await _loadUserInfo();
                            },
                            child: const Text('Limpiar datos'),
                          ),
                        ],
                      ),
                );
              },
            ),
          ),
          // Contenido principal
          SafeArea(
            child: Padding(
              padding: padding,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 24),
                    Text(
                      'Bienvenido a MRW',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: mainBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: isMobile ? 28 : 36,
                      ),
                    ),
                    if (_userName != null && _userName!.isNotEmpty) ...[
                      Text(
                        _userName!,
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.displayLarge?.copyWith(
                          color: mainRed,
                          fontWeight: FontWeight.bold,
                          fontSize: isMobile ? 24 : 32,
                        ),
                      ),
                      if (_userEmail != null && _userEmail!.isNotEmpty)
                        Text(
                          _userEmail!,
                          textAlign: TextAlign.center,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyLarge?.copyWith(
                            color: mainBlue.withOpacity(0.8),
                            fontSize: isMobile ? 14 : 16,
                          ),
                        ),
                    ],
                    const SizedBox(height: 24),
                    // Menú responsive
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final optionCards = [
                          _HomeOptionCard(
                            icon: Icons.local_shipping,
                            label: 'Crear Envío',
                            color: mainRed,
                            textColor: mainBlue,
                            onTap: () {
                              Navigator.of(context).pushNamed('/formEnvios');
                            },
                          ),
                          _HomeOptionCard(
                            icon: Icons.location_on,
                            label: 'Buscar Tracking',
                            color: mainRed,
                            textColor: mainBlue,
                            onTap: () {
                              Navigator.of(context).pushNamed('/tracking');
                            },
                          ),
                          _HomeOptionCard(
                            icon: Icons.send,
                            label: 'Envios precargados',
                            color: mainRed,
                            textColor: mainBlue,
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                '/misEnvios',
                                arguments: {'tipo': 'precargados'},
                              );
                            },
                          ),
                          _HomeOptionCard(
                            icon: Icons.inbox,
                            label: 'Envios realizados',
                            color: mainRed,
                            textColor: mainBlue,
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                '/misEnvios',
                                arguments: {'tipo': 'realizados'},
                              );
                            },
                          ),
                          _HomeOptionCard(
                            icon: Icons.store,
                            label: 'Buscar Agencia',
                            color: mainRed,
                            textColor: mainBlue,
                            onTap: () {
                              Navigator.of(context).pushNamed('/agencias');
                            },
                          ),
                          _HomeOptionCard(
                            icon: Icons.contact_support,
                            label: 'Contactar MRW',
                            color: mainRed,
                            textColor: mainBlue,
                            onTap: _openWhatsApp,
                          ),
                        ];
                        if (ResponsiveUtils.isDesktop(context)) {
                          // Desktop: Grid 3x2 centrado para mostrar todas las opciones
                          return ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: 700),
                            child: GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 3,
                              crossAxisSpacing: spacing * 2,
                              mainAxisSpacing: spacing * 2,
                              childAspectRatio: 1.1,
                              children: optionCards,
                            ),
                          );
                        } else if (ResponsiveUtils.isTablet(context)) {
                          // Tablet: scroll horizontal, cuadros medianos
                          return SizedBox(
                            height: 160,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children:
                                    optionCards
                                        .map(
                                          (card) => Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8.0,
                                            ),
                                            child: SizedBox(
                                              width: 140,
                                              height: 140,
                                              child: card,
                                            ),
                                          ),
                                        )
                                        .toList(),
                              ),
                            ),
                          );
                        } else {
                          // Móvil: grid vertical, muestra todas las opciones
                          return Expanded(
                            child: GridView.count(
                              shrinkWrap: true,
                              physics: const AlwaysScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              crossAxisSpacing: spacing * 2,
                              mainAxisSpacing: spacing * 2,
                              childAspectRatio: 1,
                              children: optionCards,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeOptionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color textColor;

  const _HomeOptionCard({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
    required this.textColor,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final iconSize = isMobile ? 38.0 : 48.0;
    final fontSize = isMobile ? 15.0 : 18.0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: color.withAlpha(46), width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: iconSize),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedWaveClipper extends CustomClipper<Path> {
  final double animationValue;
  AnimatedWaveClipper(this.animationValue);

  @override
  Path getClip(Size size) {
    final path = Path();
    final double waveHeight = 24 + 12 * animationValue;
    path.lineTo(0, size.height * 0.7);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.8 + waveHeight * 0.5 * (1 - animationValue),
      size.width * 0.5,
      size.height * 0.7 + waveHeight * (0.5 - animationValue),
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.6 + waveHeight * animationValue,
      size.width,
      size.height * 0.7,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => true;
}
