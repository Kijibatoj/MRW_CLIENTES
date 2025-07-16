import 'package:flutter/material.dart';
import '../core/utils/responsive_utils.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/tracking/tracking_cubit.dart';
import '../core/utils/alert_service.dart';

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
  Map<String, dynamic>? _trackingData;
  final _trackingCubit = TrackingCubit();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    // Agregar listener al controller para limpiar la información cuando se modifica el campo
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _animationController.dispose();
    _trackingCubit.close();
    super.dispose();
  }

  void _onTextChanged() {
    // Si el campo está vacío o se modifica, limpiar la información
    if (_showTracking || _trackingData != null) {
      setState(() {
        _showTracking = false;
        _trackingData = null;
      });
    }
  }

  bool _validateTrackingNumber(String number) {
    if (number.isEmpty) {
      AlertService.showError(
        context,
        message: 'Por favor ingresa un código de tracking',
        title: 'Campo Requerido',
      );
      return false;
    }

    return true;
  }

  void _startTracking() {
    final trackingNumber = _controller.text.trim();
    if (_validateTrackingNumber(trackingNumber)) {
      // Limpiar datos previos antes de hacer la nueva consulta
      setState(() {
        _showTracking = false;
        _trackingData = null;
      });
      _trackingCubit.getTrackingInfo(trackingNumber);
    }
  }

  List<_TrackingStep> _getTrackingSteps() {
    if (_trackingData == null) return [];

    final List<dynamic> tracking = _trackingData!['tracking'] ?? [];
    final steps = <_TrackingStep>[];

    for (var status in tracking) {
      final estatus = status['estatus'] as String;
      final fecha = status['fecha'] as String;
      final agencia = status['agencia'] as String?;

      IconData icon;
      Color color;

      switch (estatus.toLowerCase()) {
        case 'en espera':
          icon = Icons.assignment;
          color = Colors.amber;
          break;
        case 'salida agencia':
          icon = Icons.exit_to_app;
          color = Colors.orange;
          break;
        case 'en tránsito':
          icon = Icons.local_shipping;
          color = Colors.orange;
          break;
        case 'disponible en agencia':
          icon = Icons.store;
          color = Colors.green;
          break;
        case 'entregado':
          icon = Icons.check_circle;
          color = Colors.green;
          break;
        default:
          icon = Icons.info;
          color = Colors.grey;
      }

      steps.add(
        _TrackingStep(
          '${estatus}${agencia != null ? '\nAgencia: $agencia' : ''}\nFecha: $fecha',
          icon,
          color,
        ),
      );
    }

    // No invertimos el orden ya que queremos mostrar el último estado primero
    return steps;
  }

  void _goHome(BuildContext context) {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);
    final isMobile = ResponsiveUtils.isMobile(context);

    return BlocProvider.value(
      value: _trackingCubit,
      child: Builder(
        builder:
            (context) => Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF413D60),
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 24,
                  ),
                  onPressed: () => _goHome(context),
                  tooltip: 'Volver',
                ),
                title: Row(
                  children: [
                    Icon(
                      Icons.local_shipping,
                      color: Colors.white,
                      size: isMobile ? 20 : 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Seguimiento de Envío',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 18 : 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                centerTitle: false,
                actions: [
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.info_outline,
                      color: Colors.white.withOpacity(0.7),
                      size: isMobile ? 18 : 20,
                    ),
                  ),
                ],
              ),
              resizeToAvoidBottomInset: false,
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
                  Container(
                    color: Colors.white,
                    width: double.infinity,
                    height: double.infinity,
                    child: ResponsiveUtils.responsiveCenter(
                      context: context,
                      child: SingleChildScrollView(
                        padding: padding,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: ResponsiveUtils.getResponsiveCardWidth(
                              context,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(height: spacing),
                              Image.asset(
                                'assets/MRWLOGO.png',
                                height:
                                    ResponsiveUtils.isMobile(context) ? 40 : 80,
                              ),
                              SizedBox(height: spacing),
                              Text(
                                'Seguimiento de Envío',
                                style: Theme.of(
                                  context,
                                ).textTheme.displayMedium?.copyWith(
                                  color: const Color(0xFF413D60),
                                  fontSize:
                                      ResponsiveUtils.getResponsiveFontSize(
                                        context,
                                        24,
                                      ),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: spacing * 2),
                              Container(
                                margin: EdgeInsets.symmetric(
                                  horizontal:
                                      ResponsiveUtils.isMobile(context)
                                          ? 12
                                          : 0,
                                ),
                                constraints: BoxConstraints(
                                  maxWidth:
                                      ResponsiveUtils.isMobile(context)
                                          ? double.infinity
                                          : 500,
                                ),
                                child: TextField(
                                  controller: _controller,
                                  decoration: InputDecoration(
                                    labelText: 'Ingresa tu código de tracking',
                                    labelStyle: const TextStyle(
                                      color: Color(0xFF2B2A48),
                                    ),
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
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical:
                                          ResponsiveUtils.isMobile(context)
                                              ? 12
                                              : 16,
                                    ),
                                  ),
                                  style: TextStyle(
                                    color: const Color(0xFF2B2A48),
                                    fontWeight: FontWeight.bold,
                                    fontSize:
                                        ResponsiveUtils.getResponsiveFontSize(
                                          context,
                                          16,
                                        ),
                                  ),
                                  cursorColor: const Color(0xFFdc0c14),
                                  onSubmitted: (_) => _startTracking(),
                                ),
                              ),
                              SizedBox(height: spacing),
                              BlocConsumer<TrackingCubit, TrackingState>(
                                listener: (context, state) {
                                  if (state is TrackingSuccess) {
                                    setState(() {
                                      _showTracking = true;
                                      _trackingData = state.trackingData;
                                      _fadeAnimations = List.generate(
                                        _getTrackingSteps().length,
                                        (index) => Tween<double>(
                                          begin: 0.0,
                                          end: 1.0,
                                        ).animate(
                                          CurvedAnimation(
                                            parent: _animationController,
                                            curve: Interval(
                                              index * 0.2,
                                              (index + 1) * 0.2,
                                              curve: Curves.easeIn,
                                            ),
                                          ),
                                        ),
                                      );
                                    });
                                    _animationController.forward(from: 0.0);
                                  } else if (state is TrackingError) {
                                    setState(() {
                                      _showTracking = false;
                                      _trackingData = null;
                                    });
                                    AlertService.showError(
                                      context,
                                      message: state.message,
                                      title: 'Error de Tracking',
                                    );
                                  }
                                },
                                builder: (context, state) {
                                  if (state is TrackingLoading) {
                                    return const CircularProgressIndicator(
                                      color: Color(0xFFdc0c14),
                                    );
                                  }

                                  if (_showTracking && _trackingData != null) {
                                    return Column(
                                      children: [
                                        Text(
                                          'Envío: ${_trackingData!['nro_envio'] ?? ''}',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleLarge?.copyWith(
                                            color: const Color(0xFF413D60),
                                          ),
                                        ),
                                        if (_trackingData!['agencia_origen'] !=
                                            null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8.0,
                                            ),
                                            child: Text(
                                              'Origen: ${_trackingData!['agencia_origen']}',
                                              style:
                                                  Theme.of(
                                                    context,
                                                  ).textTheme.bodyLarge,
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        if (_trackingData!['agencia_destino'] !=
                                            null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8.0,
                                            ),
                                            child: Text(
                                              'Destino: ${_trackingData!['agencia_destino']}',
                                              style:
                                                  Theme.of(
                                                    context,
                                                  ).textTheme.bodyLarge,
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        const SizedBox(height: 24),
                                        _TrackingStatus(
                                          code: _controller.text,
                                          steps: _getTrackingSteps(),
                                          fadeAnimations: _fadeAnimations,
                                          isMobile: isMobile,
                                        ),
                                      ],
                                    );
                                  }

                                  return const SizedBox.shrink();
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
