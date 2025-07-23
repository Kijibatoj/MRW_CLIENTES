import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';
import '../../core/utils/responsive_utils.dart';
import '../../core/utils/auth_utils.dart';
import '../../core/utils/alert_service.dart';
import 'package:mrw_app_clientes/presentation/components/molecules/home_option_card.dart'; // Asegúrate de que la ruta sea correcta
import 'package:mrw_app_clientes/presentation/components/atoms/animated_wave_clipper.dart';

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
                AlertService.showSuccess(
                  context,
                  message: 'Abriendo WhatsApp...',
                  duration: const Duration(seconds: 2),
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
    String fallbackMessage = 'No se pudo abrir WhatsApp automáticamente.\n\n';
    fallbackMessage += 'Puedes contactarnos:\n';
    fallbackMessage += '• Teléfono: +58 414-248-1189\n';
    fallbackMessage += '• Descarga WhatsApp desde Play Store/App Store\n';
    fallbackMessage += '• Busca el número: 584142481189';

    AlertService.showInfo(
      context,
      title: 'Contactar MRW',
      message: fallbackMessage,
      duration: const Duration(seconds: 8),
    );
  }

  void _showWhatsAppFallbackOLD([List<String>? attemptResults]) {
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
          // ...existing code...
          // Contenido principal
          SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: padding.left,
                right: padding.right,
                top:
                    isMobile
                        ? 50
                        : (ResponsiveUtils.isDesktop(context)
                            ? 40
                            : padding.top),
                bottom: 20, // Reducido ya que no hay wave inferior
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.start, // Centrado vertical optimizado
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height:
                          isMobile
                              ? 100 // Aumentado para mover el texto más abajo
                              : (ResponsiveUtils.isDesktop(context) ? 40 : 30),
                    ),
                    Text(
                      'Bienvenido a MRW',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: mainBlue,
                        fontWeight: FontWeight.bold,
                        fontSize:
                            ResponsiveUtils.isDesktop(context)
                                ? ResponsiveUtils.getResponsiveFontSize(
                                  context,
                                  36,
                                )
                                : (isMobile ? 20 : 32),
                      ),
                    ),
                    if (_userName != null && _userName!.isNotEmpty) ...[
                      SizedBox(
                        height: ResponsiveUtils.isDesktop(context) ? 8 : 4,
                      ),
                      Text(
                        _userName!,
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.displayLarge?.copyWith(
                          color: mainRed,
                          fontWeight: FontWeight.bold,
                          fontSize:
                              ResponsiveUtils.isDesktop(context)
                                  ? ResponsiveUtils.getResponsiveFontSize(
                                    context,
                                    28,
                                  )
                                  : (isMobile ? 16 : 26),
                        ),
                      ),
                    ],
                    SizedBox(
                      height:
                          ResponsiveUtils.isDesktop(context)
                              ? 32
                              : (isMobile
                                  ? 28
                                  : 30), // Restaurado a valores apropiados
                    ),
                    // Menú responsive
                    Expanded(
                      // Cambio a Expanded para usar todo el espacio disponible
                      child: _buildResponsiveMenu(
                        context,
                        spacing,
                        mainRed,
                        mainBlue,
                      ),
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

  Widget _buildResponsiveMenu(
    BuildContext context,
    double spacing,
    Color mainRed,
    Color mainBlue,
  ) {
    final optionCards = [
      HomeOptionCard(
        imagePath: 'assets/IconsHome/pre_cargar1.png',
        label: 'Pre Cargar Envío',
        color: mainRed,
        textColor: mainBlue,
        onTap: () {
          Navigator.of(context).pushNamed('/formEnvios');
        },
      ),
      HomeOptionCard(
        imagePath: 'assets/IconsHome/tracking1.png',
        label: 'Buscar Tracking',
        customIconSize: 38.0,
        color: mainRed,
        textColor: mainBlue,
        onTap: () {
          Navigator.of(context).pushNamed('/tracking');
        },
      ),
      HomeOptionCard(
        imagePath: 'assets/IconsHome/mis_envios.png',
        label: 'Mis Envíos',
        color: mainRed,
        textColor: mainBlue,
        onTap: () {
          Navigator.of(context).pushNamed('/envios');
        },
      ),
      HomeOptionCard(
        imagePath: 'assets/IconsHome/mis_QR1.png',
        label: 'Mis QRs',
        customIconSize: 38.0,
        color: mainRed,
        textColor: mainBlue,
        onTap: () {
          Navigator.of(
            context,
          ).pushNamed('/misEnvios', arguments: {'tipo': 'precargados'});
        },
      ),
      HomeOptionCard(
        imagePath: 'assets/IconsHome/envios.png',
        label: 'Envios realizados',
        customIconSize: 38.0,
        color: mainRed,
        textColor: mainBlue,
        onTap: () {
          Navigator.of(
            context,
          ).pushNamed('/misEnvios', arguments: {'tipo': 'realizados'});
        },
      ),
      HomeOptionCard(
        imagePath: 'assets/IconsHome/agencias.png',
        label: 'Buscar Agencia',
        color: mainRed,
        textColor: mainBlue,
        onTap: () {
          Navigator.of(context).pushNamed('/agencias');
        },
      ),
      HomeOptionCard(
        imagePath: 'assets/IconsHome/contactar.png',
        label: 'Contactar MRW',
        color: mainRed,
        textColor: mainBlue,
        onTap: _openWhatsApp,
      ),
      HomeOptionCard(
        imagePath: 'assets/IconsHome/usuario.png',
        label: 'Perfil',
        color: mainRed,
        textColor: mainBlue,
        onTap: () {
          Navigator.of(context).pushNamed('/perfil');
        },
      ),
    ];

    final screenWidth = MediaQuery.of(context).size.width;
    final isExtraLargeDesktop = ResponsiveUtils.isExtraLargeDesktop(context);
    final isLargeDesktop = ResponsiveUtils.isLargeDesktop(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);
    final isTablet = ResponsiveUtils.isTablet(context);
    final isMobile = ResponsiveUtils.isMobile(context);

    if (isDesktop) {
      // Desktop: Grid mejorado que aprovecha mejor el espacio
      int crossAxisCount = isExtraLargeDesktop ? 4 : (isLargeDesktop ? 4 : 3);
      double maxWidth = ResponsiveUtils.getHomeGridMaxWidth(context);

      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing * 2.5,
            mainAxisSpacing: spacing * 2.5,
            childAspectRatio: isExtraLargeDesktop ? 1.2 : 1.1,
            padding: EdgeInsets.symmetric(
              horizontal: isExtraLargeDesktop ? 32 : 16,
              vertical: 16,
            ),
            children: optionCards,
          ),
        ),
      );
    } else if (isTablet) {
      // Tablet: Grid 3x3 más compacto
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 700),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: spacing * 1.5,
            mainAxisSpacing: spacing * 1.5,
            childAspectRatio: 1.0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: optionCards,
          ),
        ),
      );
    } else {
      // Móvil: Grilla 2 columnas para texto completo
      return Container(
        constraints: BoxConstraints(
          maxHeight: screenWidth < 360 ? 420 : 460, // Altura ajustada
        ),
        child: GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2, // 2 columnas para más espacio
          crossAxisSpacing: 16, // Mayor separación horizontal
          mainAxisSpacing: 16, // Mayor separación vertical
          childAspectRatio: //1.2,
              screenWidth < 360 ? 1.0 : 1.3, // Más altura para texto completo
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          children: optionCards,
        ),
      );
    }
  }
}
