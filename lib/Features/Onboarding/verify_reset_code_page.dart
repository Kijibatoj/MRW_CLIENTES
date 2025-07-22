import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../core/utils/alert_service.dart';
import '../../core/utils/responsive_utils.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class VerifyResetCodePage extends StatefulWidget {
  const VerifyResetCodePage({super.key});

  @override
  State<VerifyResetCodePage> createState() => _VerifyResetCodePageState();
}

class _VerifyResetCodePageState extends State<VerifyResetCodePage> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _isLoading = false;
  late String _email;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _email = args?['email'] ?? '';
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verifyCode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final url = Uri.parse('$apiUrl/api/password-reset/verify');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': _email,
          'token': _codeController.text.trim(),
        }),
      );

      if (mounted) {
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          AlertService.showSuccess(
            context,
            title: 'Código Verificado',
            message:
                'Código verificado exitosamente. Ahora puedes cambiar tu contraseña.',
          );

          // Navegar a la página de cambio de contraseña
          Navigator.pushReplacementNamed(
            context,
            '/reset-password',
            arguments: {'email': _email, 'token': _codeController.text.trim()},
          );
        } else {
          final errorData = jsonDecode(response.body);
          AlertService.showError(
            context,
            title: 'Error',
            message: errorData['message'] ?? 'Código inválido o expirado',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        AlertService.showError(
          context,
          title: 'Error de Conexión',
          message:
              'No se pudo conectar con el servidor. Verifica tu conexión a internet.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);
    final isMobile = ResponsiveUtils.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            _buildBackgroundDecorations(),
            SafeArea(
              child: ResponsiveUtils.responsiveCenter(
                context: context,
                padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ResponsiveUtils.getResponsiveFormWidth(context),
                  ),
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeader(isDesktop, isMobile),
                          SizedBox(height: spacing * 2),
                          _buildForm(isDesktop, isMobile),
                          SizedBox(height: spacing * 2),
                          _buildBottomNavigation(),
                        ],
                      ),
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

  Widget _buildHeader(bool isDesktop, bool isMobile) {
    return Column(
      children: [
        Center(
          child: Image.asset(
            'assets/MRWLOGO.png',
            width: isDesktop ? 160 : (isMobile ? 120 : 140),
            height: isDesktop ? 160 : (isMobile ? 120 : 140),
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(height: isDesktop ? 30 : 20),
        Text(
          'Verificar Código',
          style: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 28),
            fontWeight: FontWeight.bold,
            color: Color(0xFF413d60),
          ),
        ),
        SizedBox(height: isDesktop ? 15 : 10),
        Text(
          'Ingresa el código que enviamos a tu correo',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: ResponsiveUtils.getResponsiveFontSize(context, 16),
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildForm(bool isDesktop, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 32 : (isMobile ? 24 : 28)),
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Código de Verificación',
                labelStyle: TextStyle(
                  fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
                ),
                prefixIcon: const Icon(Icons.security, color: Colors.red),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.red),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.red),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 20 : 16,
                  vertical: isDesktop ? 18 : 16,
                ),
              ),
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'Ingresa el código de verificación';
                }
                if (value!.length != 6) {
                  return 'El código debe tener 6 dígitos';
                }
                return null;
              },
            ),
            SizedBox(height: isDesktop ? 28 : 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _verifyCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF413d60),
                padding: EdgeInsets.symmetric(
                  vertical: isDesktop ? 20 : 16,
                  horizontal: isDesktop ? 24 : 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child:
                  _isLoading
                      ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                      : Text(
                        'Verificar Código',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.getResponsiveFontSize(
                            context,
                            16,
                          ),
                          color: Colors.white,
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextButton(
            onPressed:
                () => Navigator.of(
                  context,
                ).pushReplacementNamed('/forgot-password'),
            child: const Text(
              '¿No recibiste el código? Solicitar otro',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundDecorations() {
    final mainColor = const Color(0xFF413d60);
    final accentColor = Colors.red;

    return Stack(
      children: [
        Positioned(
          top: -80,
          left: -80,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(color: mainColor, shape: BoxShape.circle),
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
      ],
    );
  }
}
