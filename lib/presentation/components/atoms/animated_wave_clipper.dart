import 'package:flutter/widgets.dart';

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
