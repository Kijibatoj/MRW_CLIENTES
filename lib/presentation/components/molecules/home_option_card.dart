import 'package:flutter/material.dart';
import 'package:mrw_app_clientes/core/utils/responsive_utils.dart';

class HomeOptionCard extends StatelessWidget {
  final String imagePath;
  final double? customIconSize;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color textColor;

  const HomeOptionCard({
    required this.imagePath,
    this.customIconSize,
    required this.label,
    required this.onTap,
    required this.color,
    required this.textColor,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isExtraLargeDesktop = ResponsiveUtils.isExtraLargeDesktop(context);
    final isLargeDesktop = ResponsiveUtils.isLargeDesktop(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);
    final isTablet = ResponsiveUtils.isTablet(context);
    final isSmallMobile = screenWidth < 360;

    // Tamaños adaptativos para iconos y texto
    double iconSize;
    double fontSize;
    EdgeInsets cardMargin;
    EdgeInsets cardPadding;
    double borderRadius;

    if (isExtraLargeDesktop) {
      iconSize = 56.0;
      fontSize = 18.0;
      cardMargin = const EdgeInsets.all(6);
      cardPadding = const EdgeInsets.all(20);
      borderRadius = 16.0;
    } else if (isLargeDesktop) {
      iconSize = 52.0;
      fontSize = 17.0;
      cardMargin = const EdgeInsets.all(5);
      cardPadding = const EdgeInsets.all(18);
      borderRadius = 14.0;
    } else if (isDesktop) {
      iconSize = 48.0;
      fontSize = 16.0;
      cardMargin = const EdgeInsets.all(4);
      cardPadding = const EdgeInsets.all(16);
      borderRadius = 12.0;
    } else if (isTablet) {
      iconSize = 40.0;
      fontSize = 14.0;
      cardMargin = const EdgeInsets.all(3);
      cardPadding = const EdgeInsets.all(14);
      borderRadius = 12.0;
    } else if (isSmallMobile) {
      iconSize = 28.0; // Reducido para dar más espacio al texto
      fontSize = 13.0; // Texto legible
      cardMargin = const EdgeInsets.all(4);
      cardPadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 16);
      borderRadius = 12.0;
    } else {
      iconSize = 32.0; // Reducido para dar más espacio al texto
      fontSize = 13.0; // Texto legible
      cardMargin = const EdgeInsets.all(4);
      cardPadding = const EdgeInsets.symmetric(horizontal: 14, vertical: 18);
      borderRadius = 12.0;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: cardMargin,
        padding: cardPadding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDesktop ? 0.08 : 0.05),
              blurRadius: isDesktop ? 6 : 3,
              offset: Offset(0, isDesktop ? 2 : 1),
            ),
          ],
          border: Border.all(
            color: color.withAlpha(isDesktop ? 40 : 30),
            width: isDesktop ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              imagePath, // imagen personalizada
              width:
                  customIconSize ??
                  iconSize, // <-- USA EL TAMAÑO PERSONALIZADO O EL POR DEFECTO
              height: customIconSize ?? iconSize,
            ),
            SizedBox(
              height:
                  isDesktop ? 12 : 8, // Reducido para dar más espacio al texto
            ),
            Expanded(
              // Cambio de Flexible a Expanded para mejor distribución
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 8 : 8, // Padding consistente
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor,
                    fontSize: fontSize,
                    fontWeight: isDesktop ? FontWeight.w700 : FontWeight.w600,
                    height:
                        0.8, // Altura de línea compacta para aprovechar espacio
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
