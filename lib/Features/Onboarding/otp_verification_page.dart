import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:async';
import '../../core/utils/alert_service.dart';
import '../../core/utils/responsive_utils.dart';

class OTPVerificationPage extends StatefulWidget {
  final String email;
  final String userName;

  const OTPVerificationPage({
    Key? key,
    required this.email,
    required this.userName,
  }) : super(key: key);

  @override
  State<OTPVerificationPage> createState() => _OTPVerificationPageState();
}

class _OTPVerificationPageState extends State<OTPVerificationPage> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _isLoading = false;
  bool _canResend = false;
  int _resendTimer = 60;
  Timer? _timer;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _canResend = false;
    _resendTimer = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer > 0) {
        setState(() {
          _resendTimer--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        timer.cancel();
      }
    });
  }

  Future<void> _verifyOTP() async {
    final otp = _controllers.map((controller) => controller.text).join();

    if (otp.length != 6) {
      setState(() {
        _errorMessage = 'Por favor ingresa el código completo de 6 dígitos';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? 'http://192.168.1.112:8080';
      print('API URL: $apiUrl'); // Debug log
      print('Sending OTP: $otp for email: ${widget.email}'); // Debug log

      final response = await http.post(
        Uri.parse('$apiUrl/api/otp/verify'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': widget.email, 'otp': otp}),
      );

      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        // Verificación exitosa
        if (mounted) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/home', (route) => false);
        }
      } else {
        final responseData = json.decode(response.body);
        setState(() {
          _errorMessage =
              responseData['error'] ?? 'Error verificando el código';
        });

        // Limpiar campos si el código es incorrecto
        for (var controller in _controllers) {
          controller.clear();
        }
        _focusNodes[0].requestFocus();
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error de conexión. Intenta nuevamente';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _resendOTP() async {
    if (!_canResend) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? 'http://192.168.1.112:8080';
      print('Resending OTP to: ${widget.email}');

      final response = await http.post(
        Uri.parse('$apiUrl/api/otp/resend'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': widget.email}),
      );

      print('Resend response status: ${response.statusCode}'); // Debug log
      print('Resend response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        _startResendTimer();
        AlertService.showSuccess(
          context,
          message: 'Código reenviado exitosamente',
          title: 'Código Enviado',
        );
      } else {
        final responseData = json.decode(response.body);
        setState(() {
          _errorMessage = responseData['error'] ?? 'Error reenviando el código';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error de conexión. Intenta nuevamente';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onOTPChanged(String value, int index) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    // Auto-verificar cuando se completan todos los campos
    if (index == 5 && value.isNotEmpty) {
      final otp = _controllers.map((controller) => controller.text).join();
      if (otp.length == 6) {
        _verifyOTP();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color mainColor = const Color(0xFF413d60);
    final Color accentColor = Colors.red;

    return WillPopScope(
      onWillPop: () async {
        // Prevenir que el usuario pueda regresar
        AlertService.showWarning(
          context,
          message: 'Debes verificar tu correo para continuar',
          title: 'Verificación Requerida',
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            // Decorative circles (similar to register page)
            Positioned(
              top: -80,
              left: -80,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: mainColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              top: -40,
              left: 80,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: mainColor.withOpacity(0.8),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              top: -60,
              right: -60,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              right: -60,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              right: 80,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: mainColor.withOpacity(0.7),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -40,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: mainColor.withOpacity(0.85),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: ResponsiveUtils.responsiveCenter(
                  context: context,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: ResponsiveUtils.getResponsiveFormWidth(context),
                    ),
                    child: Builder(
                      builder: (context) {
                        final isKeyboardOpen =
                            MediaQuery.of(context).viewInsets.bottom > 0;
                        final isDesktop = ResponsiveUtils.isDesktop(context);
                        final isMobile = ResponsiveUtils.isMobile(context);

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Add top padding when keyboard is closed for better centering
                            if (!isKeyboardOpen)
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height *
                                    (isDesktop ? 0.05 : 0.1),
                              ),

                            // Logo - smaller when keyboard is open
                            Image.asset(
                              'assets/MRWLOGO.png',
                              width:
                                  isKeyboardOpen
                                      ? (isMobile ? 80 : 100)
                                      : (isDesktop
                                          ? 160
                                          : (isMobile ? 120 : 140)),
                              height:
                                  isKeyboardOpen
                                      ? (isMobile ? 80 : 100)
                                      : (isDesktop
                                          ? 160
                                          : (isMobile ? 120 : 140)),
                              fit: BoxFit.contain,
                            ),
                            SizedBox(
                              height:
                                  isKeyboardOpen ? 10 : (isDesktop ? 30 : 20),
                            ),

                            // Título
                            Text(
                              'Verificación de Correo',
                              style: TextStyle(
                                fontSize:
                                    isKeyboardOpen
                                        ? ResponsiveUtils.getResponsiveFontSize(
                                          context,
                                          24,
                                        )
                                        : ResponsiveUtils.getResponsiveFontSize(
                                          context,
                                          28,
                                        ),
                                fontWeight: FontWeight.bold,
                                color: mainColor,
                              ),
                            ),
                            SizedBox(
                              height:
                                  isKeyboardOpen ? 5 : (isDesktop ? 15 : 10),
                            ),

                            // Subtítulo
                            Text(
                              'Hemos enviado un código de verificación a:',
                              style: TextStyle(
                                fontSize: ResponsiveUtils.getResponsiveFontSize(
                                  context,
                                  16,
                                ),
                                color: Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: isDesktop ? 8 : 5),

                            // Email
                            Text(
                              widget.email,
                              style: TextStyle(
                                fontSize: ResponsiveUtils.getResponsiveFontSize(
                                  context,
                                  16,
                                ),
                                fontWeight: FontWeight.bold,
                                color: mainColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: isKeyboardOpen ? 15 : 30),

                            // Contenedor para los campos OTP
                            Container(
                              padding: EdgeInsets.all(isKeyboardOpen ? 15 : 20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(25),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  // Campos OTP
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: List.generate(6, (index) {
                                      return Container(
                                        width: 45,
                                        height: 55,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: accentColor,
                                            width: 2,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: TextFormField(
                                          controller: _controllers[index],
                                          focusNode: _focusNodes[index],
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: mainColor,
                                          ),
                                          keyboardType: TextInputType.number,
                                          maxLength: 1,
                                          decoration: const InputDecoration(
                                            counterText: '',
                                            border: InputBorder.none,
                                          ),
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                          ],
                                          onChanged:
                                              (value) =>
                                                  _onOTPChanged(value, index),
                                        ),
                                      );
                                    }),
                                  ),
                                  SizedBox(height: isKeyboardOpen ? 15 : 20),

                                  // Mensaje de error
                                  if (_errorMessage.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        _errorMessage,
                                        style: const TextStyle(
                                          color: Colors.red,
                                          fontSize: 14,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  SizedBox(height: isKeyboardOpen ? 15 : 20),

                                  // Botón de verificar
                                  ElevatedButton(
                                    onPressed: _isLoading ? null : _verifyOTP,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: mainColor,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 50,
                                        vertical: 15,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child:
                                        _isLoading
                                            ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(Colors.white),
                                              ),
                                            )
                                            : const Text(
                                              'Verificar',
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: isKeyboardOpen ? 15 : 30),

                            // Texto de reenvío
                            Column(
                              children: [
                                Text(
                                  '¿No recibiste el código?',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: _canResend ? _resendOTP : null,
                                  child: Text(
                                    _canResend
                                        ? 'Reenviar código'
                                        : 'Reenviar en ${_resendTimer}s',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color:
                                          _canResend
                                              ? accentColor
                                              : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                      decoration:
                                          _canResend
                                              ? TextDecoration.underline
                                              : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: isKeyboardOpen ? 10 : 20),

                            // Información adicional - hide when keyboard is open
                            if (!isKeyboardOpen)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: Colors.blue[700],
                                      size: 20,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'El código es válido por 15 minutos. Revisa tu carpeta de spam si no lo encuentras.',
                                      style: TextStyle(
                                        color: Colors.blue[700],
                                        fontSize: 12,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),

                            // Add bottom padding for better spacing
                            SizedBox(height: isKeyboardOpen ? 20 : 40),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
