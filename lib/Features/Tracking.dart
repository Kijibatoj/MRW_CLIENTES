import 'package:flutter/material.dart';
import '../core/utils/responsive_utils.dart';

class TrackingPage extends StatefulWidget {
  const TrackingPage({Key? key}) : super(key: key);

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  bool _showTracking = false;
  late List<Animation<double>> _fadeAnimations;
  late AnimationController _animationController;

  final List<_TrackingStep> _steps = [
    _TrackingStep('Envío registrado', Icons.assignment, Colors.blue),
    _TrackingStep('En tránsito', Icons.local_shipping, Colors.orange),
    _TrackingStep(
      'En agencia',
      Icons.store,
      const Color.fromARGB(255, 129, 68, 226),
    ),
    _TrackingStep('Entregado', Icons.check_circle, Colors.green),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeAnimations = List.generate(
      _steps.length,
      (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(index * 0.2, (index + 1) * 0.2, curve: Curves.easeIn),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _startTracking() {
    if (_controller.text.isNotEmpty) {
      setState(() => _showTracking = true);
      _animationController.forward(from: 0.0);
    }
  }

  void _goHome(BuildContext context) {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);
    final isMobile = ResponsiveUtils.isMobile(context);
    final screenWidth = ResponsiveUtils.getScreenWidth(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF413D60),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => _goHome(context),
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: CustomPaint(
              size: Size(
                isMobile ? 40 : 60,
                MediaQuery.of(context).size.height,
              ),
              painter: _WavePainter(isLeft: true),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: CustomPaint(
              size: Size(
                isMobile ? 40 : 60,
                MediaQuery.of(context).size.height,
              ),
              painter: _WavePainter(isLeft: false),
            ),
          ),
          // Contenido principal
          Container(
            color: Colors.white,
            width: double.infinity,
            height: double.infinity,
            child: SingleChildScrollView(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: spacing),
                  Image.asset('assets/MRWLOGO.png', height: isMobile ? 40 : 60),
                  SizedBox(height: spacing),
                  Text(
                    'Seguimiento de Envío',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: const Color(0xFF413D60),
                    ),
                  ),
                  SizedBox(height: spacing),
                  Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: isMobile ? 12 : 18,
                    ),
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        labelText: 'Ingresa tu código de tracking',
                        labelStyle: const TextStyle(color: Color(0xFF2B2A48)),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFdc0c14),
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFdc0c14),
                            width: 2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFdc0c14),
                            width: 2.5,
                          ),
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(
                            Icons.search,
                            color: Color(0xFFdc0c14),
                          ),
                          onPressed: _startTracking,
                        ),
                      ),
                      style: const TextStyle(
                        color: Color(0xFF2B2A48),
                        fontWeight: FontWeight.bold,
                      ),
                      cursorColor: const Color(0xFFdc0c14),
                      onSubmitted: (_) => _startTracking(),
                    ),
                  ),
                  SizedBox(height: spacing),
                  if (_showTracking)
                    _TrackingStatus(
                      code: _controller.text,
                      steps: _steps,
                      fadeAnimations: _fadeAnimations,
                      isMobile: isMobile,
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

class _TrackingStatus extends StatelessWidget {
  final String code;
  final List<_TrackingStep> steps;
  final List<Animation<double>> fadeAnimations;
  final bool isMobile;

  const _TrackingStatus({
    required this.code,
    required this.steps,
    required this.fadeAnimations,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          code.isEmpty ? '1234567890' : code,
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(color: const Color(0xFF413D60)),
        ),
        const SizedBox(height: 18),
        Column(
          children: List.generate(steps.length, (i) {
            final step = steps[i];
            return FadeTransition(
              opacity: fadeAnimations[i],
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(width: isMobile ? 16 : 32),
                      Column(
                        children: [
                          Container(
                            width: isMobile ? 36 : 44,
                            height: isMobile ? 36 : 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: step.color, width: 3),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: step.color.withOpacity(0.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              step.icon,
                              color: step.color,
                              size: isMobile ? 20 : 26,
                            ),
                          ),
                          if (i < steps.length - 1) _TrackingConnector(),
                        ],
                      ),
                      SizedBox(width: isMobile ? 12 : 18),
                      Expanded(
                        child: Text(
                          step.label,
                          style: TextStyle(
                            fontSize: isMobile ? 16 : 18,
                            fontWeight: FontWeight.w600,
                            color: step.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _TrackingConnector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    return SizedBox(
      height: isMobile ? 30 : 38,
      child: Center(
        child: CustomPaint(
          size: Size(4, isMobile ? 30 : 38),
          painter: _LinePainter(),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = const Color(0xFF2B2A48)
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WavePainter extends CustomPainter {
  final bool isLeft;
  _WavePainter({required this.isLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = const Color(0xFF2B2A48).withOpacity(0.12)
          ..style = PaintingStyle.fill;

    final path = Path();
    if (isLeft) {
      path.moveTo(size.width, 0);
      path.quadraticBezierTo(
        0,
        size.height * 0.2,
        size.width,
        size.height * 0.4,
      );
      path.quadraticBezierTo(
        0,
        size.height * 0.6,
        size.width,
        size.height * 0.8,
      );
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.lineTo(0, 0);
      path.close();
    } else {
      path.moveTo(0, 0);
      path.quadraticBezierTo(
        size.width,
        size.height * 0.2,
        0,
        size.height * 0.4,
      );
      path.quadraticBezierTo(
        size.width,
        size.height * 0.6,
        0,
        size.height * 0.8,
      );
      path.lineTo(0, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, 0);
      path.close();
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TrackingStep {
  final String label;
  final IconData icon;
  final Color color;
  const _TrackingStep(this.label, this.icon, this.color);
}
