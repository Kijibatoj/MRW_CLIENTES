import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    final seen = await AuthUtils.isOnboardingSeen();
    if (!seen) {
      if (mounted) {
        Navigator.of(
          context,
          rootNavigator: true,
        ).pushReplacementNamed('/onboarding');
        return;
      }
    }
    await _loadUserName();
  }

  @override
  void dispose() {
    _waveController?.dispose();
    super.dispose();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? '';
    });
  }

  Future<void> _logout() async {
    if (mounted) {
      // Limpiar toda la sesión del usuario usando AuthUtils
      await AuthUtils.clearAuthData();

      Navigator.of(context, rootNavigator: true).pushReplacementNamed('/login');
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
                    if (_userName != null && _userName!.isNotEmpty)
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
                            icon: Icons.history,
                            label: 'Envios precargados',
                            color: mainRed,
                            textColor: mainBlue,
                            onTap: () {
                              Navigator.of(context).pushNamed('/misEnvios');
                            },
                          ),
                          _HomeOptionCard(
                            icon: Icons.history,
                            label: 'Envios realizados',
                            color: mainRed,
                            textColor: mainBlue,
                            onTap: () {
                              Navigator.of(context).pushNamed('/misEnvios');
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
                            onTap: () {
                              Navigator.of(context).pushNamed('/contacto');
                            },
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
                                children: optionCards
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
