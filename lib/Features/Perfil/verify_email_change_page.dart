import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/utils/responsive_utils.dart';
import '../../core/utils/alert_service.dart';
import '../../core/utils/auth_utils.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class VerifyEmailChangePage extends StatefulWidget {
  final String newEmail;

  const VerifyEmailChangePage({Key? key, required this.newEmail})
    : super(key: key);

  @override
  State<VerifyEmailChangePage> createState() => _VerifyEmailChangePageState();
}

class _VerifyEmailChangePageState extends State<VerifyEmailChangePage> {
  final _formKey = GlobalKey<FormState>();
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _isLoading = false;

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  Future<void> _verifyCode() async {
    if (!_formKey.currentState!.validate()) return;

    final code = _controllers.map((c) => c.text).join();
    if (code.length != 6) {
      AlertService.showError(
        context,
        title: 'Error',
        message: 'Por favor ingresa el código completo de 6 dígitos',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final userEmail = await AuthUtils.getUserEmail();

      final response = await http.post(
        Uri.parse('$apiUrl/api/email-change/verify'),
        headers: {
          'Content-Type': 'application/json',
          'User-Email': userEmail ?? '',
        },
        body: jsonEncode({'code': code}),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Actualizar el email en el almacenamiento local
        await AuthUtils.saveUserEmail(responseData['new_email']);

        AlertService.showSuccess(
          context,
          title: 'Éxito',
          message: 'Tu correo electrónico ha sido actualizado correctamente',
        );

        // Regresar a la página de perfil
        Navigator.of(context).pop();
        Navigator.of(context).pop();
      } else {
        final errorData = jsonDecode(response.body);
        AlertService.showError(
          context,
          title: 'Error',
          message: errorData['error'] ?? 'Error al verificar el código',
        );
      }
    } catch (e) {
      AlertService.showError(
        context,
        title: 'Error',
        message: 'Error de conexión. Intenta nuevamente.',
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _resendCode() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final userEmail = await AuthUtils.getUserEmail();

      final response = await http.post(
        Uri.parse('$apiUrl/api/email-change/resend'),
        headers: {
          'Content-Type': 'application/json',
          'User-Email': userEmail ?? '',
        },
      );

      if (response.statusCode == 200) {
        AlertService.showSuccess(
          context,
          title: 'Código Reenviado',
          message:
              'Se ha enviado un nuevo código de verificación a tu correo electrónico',
        );
      } else {
        final errorData = jsonDecode(response.body);
        AlertService.showError(
          context,
          title: 'Error',
          message: errorData['error'] ?? 'Error al reenviar el código',
        );
      }
    } catch (e) {
      AlertService.showError(
        context,
        title: 'Error',
        message: 'Error de conexión. Intenta nuevamente.',
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color mainBlue = const Color(0xFF413D60);
    final isMobile = ResponsiveUtils.isMobile(context);
    final padding = ResponsiveUtils.getResponsivePadding(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: mainBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Volver',
        ),
        title: Text(
          'Verificar Cambio de Correo',
          style: TextStyle(
            color: Colors.white,
            fontSize: isMobile ? 18 : 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.email_outlined,
                    size: isMobile ? 60 : 80,
                    color: mainBlue,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Verifica tu nuevo correo',
                    style: TextStyle(
                      fontSize: isMobile ? 20 : 24,
                      fontWeight: FontWeight.bold,
                      color: mainBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Hemos enviado un código de verificación a:',
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.newEmail,
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      color: mainBlue,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  Text(
                    'Ingresa el código de 6 dígitos',
                    style: TextStyle(
                      fontSize: isMobile ? 16 : 18,
                      fontWeight: FontWeight.w600,
                      color: mainBlue,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: isMobile ? 40 : 50,
                        child: TextFormField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          style: TextStyle(
                            fontSize: isMobile ? 20 : 24,
                            fontWeight: FontWeight.bold,
                            color: mainBlue,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: mainBlue),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: mainBlue, width: 2),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '';
                            }
                            return null;
                          },
                          onChanged: (value) {
                            if (value.length == 1 && index < 5) {
                              _focusNodes[index + 1].requestFocus();
                            } else if (value.isEmpty && index > 0) {
                              _focusNodes[index - 1].requestFocus();
                            }
                          },
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: isMobile ? 50 : 55,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _verifyCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mainBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child:
                          _isLoading
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                              : Text(
                                'Verificar Código',
                                style: TextStyle(
                                  fontSize: isMobile ? 16 : 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '¿No recibiste el código? ',
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      TextButton(
                        onPressed: _isLoading ? null : _resendCode,
                        child: Text(
                          'Reenviar',
                          style: TextStyle(
                            fontSize: isMobile ? 14 : 16,
                            color: mainBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
