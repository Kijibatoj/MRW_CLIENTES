import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/utils/responsive_utils.dart';

class IdInstructionsPage extends StatelessWidget {
  const IdInstructionsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: spacing * 2),
                Text(
                  'Verificación de Identidad',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: const Color(0xFF413D60),
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: spacing * 2),
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                                                color: Colors.black.withAlpha(25),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Lottie.asset(
                      'assets/animations/Credenciales.json',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                SizedBox(height: spacing * 2),
                Text(
                  'Por favor, coloca tu cédula de identidad dentro del marco',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF413D60),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: spacing),
                Text(
                  'Asegúrate de que:\n'
                  '• La cédula esté completamente visible\n'
                  '• La iluminación sea adecuada\n'
                  '• No haya reflejos en la cédula',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.grey[700]),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: spacing * 3),
                SizedBox(
                  height: isMobile ? 50 : 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF413D60),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, '/idCapture');
                    },
                    child: Text(
                      'Continuar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
