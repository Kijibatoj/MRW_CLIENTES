import 'package:flutter/material.dart';
import '../../core/utils/responsive_utils.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);
    final screenHeight = ResponsiveUtils.getScreenHeight(context);
    final screenWidth = ResponsiveUtils.getScreenWidth(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Fondo con efecto wave
          ClipPath(
            clipper: WaveClipper(),
            child: Container(
              height: screenHeight * (isMobile ? 0.4 : 0.45),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF413D60), Color(0xFF534E7D)],
                ),
              ),
            ),
          ),

          // Contenido principal
          Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: screenHeight * (isMobile ? 0.12 : 0.15)),
                Center(
                  child: Image.asset(
                    'assets/mrw-logo-blanco.png',
                    width: screenWidth * (isMobile ? 0.6 : 0.4),
                    height: screenHeight * (isMobile ? 0.15 : 0.12),
                    fit: BoxFit.contain,
                  ),
                ),

                SizedBox(height: isMobile ? spacing * 4 : spacing * 5),
                Text(
                  'Controla y optimiza',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getResponsiveFontSize(
                      context,
                      22,
                    ),
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF413D60),
                    height: 1.2,
                  ),
                ),

                Text(
                  'tus envíos en un',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getResponsiveFontSize(
                      context,
                      22,
                    ),
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF413D60),
                    height: 1.2,
                  ),
                ),

                Text(
                  'solo lugar',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.getResponsiveFontSize(
                      context,
                      22,
                    ),
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF413D60),
                    height: 1.2,
                  ),
                ),

                SizedBox(height: spacing * 2),

                _buildFeatureRow(
                  Icons.merge,
                  'Consolida múltiples envíos',
                  isMobile,
                  context,
                ),
                _buildFeatureRow(
                  Icons.track_changes,
                  'Tracking en tiempo real',
                  isMobile,
                  context,
                ),
                _buildFeatureRow(
                  Icons.access_time,
                  'Historial completo',
                  isMobile,
                  context,
                ),
                _buildFeatureRow(
                  Icons.notifications,
                  'Alertas automáticas',
                  isMobile,
                  context,
                ),

                Spacer(),
                Padding(
                  padding: EdgeInsets.only(
                    bottom: isMobile ? spacing * 3 : spacing * 4,
                  ),
                  child: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed('/register');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFE30B17),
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
                            'Iniciar ahora',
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
                            Icons.arrow_forward,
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
        ],
      ),
    );
  }

  Widget _buildFeatureRow(
    IconData icon,
    String text,
    bool isMobile,
    BuildContext context,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 8.0 : 10.0),
      child: Row(
        children: [
          Icon(icon, color: Color(0xFFE30B17), size: isMobile ? 24 : 28),
          SizedBox(width: isMobile ? 12 : 16),
          Text(
            text,
            style: TextStyle(
              fontSize: ResponsiveUtils.getResponsiveFontSize(
                context,
                isMobile ? 16 : 20,
              ),
              color: Colors.grey[700],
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
