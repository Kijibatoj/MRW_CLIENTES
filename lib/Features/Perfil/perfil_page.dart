import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/utils/responsive_utils.dart';
import '../../core/utils/auth_utils.dart';
import '../../core/utils/alert_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'configuracion_page.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({Key? key}) : super(key: key);

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  String? _userName;

  bool _isLoading = true;

  // Mock data para estadísticas (puedes reemplazar con datos reales)
  final Map<String, int> _userStats = {
    'enviosTotales': 127,
    'enviosUsados': 89,
    'puntosAcumulados': 1250,
    'ahorrado': 340,
    'reservas': 23,
    'ofertas': 12,
    'servicios': 8,
    'ciudades': 15,
    'calificaciones': 45,
    'reseñas': 18,
  };

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      final userName = await AuthUtils.getUserName();

      setState(() {
        _userName = userName;

        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _contactSupport() async {
    const String phoneNumber = '584142481189';
    final Uri url = Uri.parse('https://wa.me/$phoneNumber');

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        AlertService.showInfo(
          context,
          title: 'Contacto',
          message: 'Contáctanos por WhatsApp: +58 414-248-1189',
        );
      }
    } catch (e) {
      AlertService.showInfo(
        context,
        title: 'Contacto',
        message: 'Contáctanos por WhatsApp: +58 414-248-1189',
      );
    }
  }

  void _reportProblem() {
    AlertService.showInfo(
      context,
      title: 'Reportar Problema',
      message:
          'Si tienes algún problema, contáctanos directamente por WhatsApp para brindarte soporte inmediato.',
    );
  }

  void _showChangePasswordDialog() {
    showDialog(context: context, builder: (context) => _ChangePasswordDialog());
  }

  void _showChangeEmailDialog() {
    showDialog(context: context, builder: (context) => _ChangeEmailDialog());
  }

  void _logout() async {
    await AuthUtils.clearAuthData();
    Navigator.of(context, rootNavigator: true).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    final Color mainBlue = const Color(0xFF413D60);
    final Color mainRed = Colors.red;
    final Color goldColor = const Color(0xFFFFD700);
    final isMobile = ResponsiveUtils.isMobile(context);
    final padding = ResponsiveUtils.getResponsivePadding(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Theme.of(context).appBarTheme.foregroundColor,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Perfil',
            style: TextStyle(
              color: Theme.of(context).appBarTheme.foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(mainBlue),
              ),
              const SizedBox(height: 16),
              const Text('Cargando información...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF413D60),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Perfil',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: _showChangePasswordDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header con avatar y información principal
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [mainBlue, mainBlue.withOpacity(0.8)],
                ),
              ),
              child: Padding(
                padding: padding,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // Avatar con verificación
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: isMobile ? 50 : 60,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.person,
                            size: isMobile ? 50 : 60,
                            color: mainBlue,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: goldColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Icon(
                              Icons.verified,
                              color: Colors.white,
                              size: isMobile ? 16 : 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Nombre con puntos
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _userName ?? 'Usuario MRW',
                          style: TextStyle(
                            fontSize: isMobile ? 24 : 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),

            // Estadísticas principales
            Container(
              margin: EdgeInsets.all(isMobile ? 16 : 20),
              padding: EdgeInsets.all(isMobile ? 16 : 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    '${_userStats['enviosTotales']}',
                    'Envios totales',
                    mainBlue,
                  ),
                  _buildStatItem(
                    '${_userStats['enviosUsados']}',
                    'Envios precargados',
                    mainRed,
                  ),
                  _buildStatItem(
                    '${_userStats['ahorrado']}',
                    'Realizados',
                    goldColor,
                  ),
                ],
              ),
            ),

            // Sección de invitación
            Container(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 20),
                child: Column(
                  children: [
                    _buildActionOption(
                      icon: Icons.lightbulb_outline,
                      title: 'Solicitar funcionalidad',
                      onTap: () {
                        AlertService.showInfo(
                          context,
                          title: 'Solicitar Funcionalidad',
                          message:
                              'Gracias por tu interés. Esta funcionalidad estará disponible pronto. Contáctanos si tienes sugerencias específicas.',
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildActionOption(
                      icon: Icons.bug_report_outlined,
                      title: 'Reportar Problema',
                      onTap: _reportProblem,
                    ),
                    const SizedBox(height: 12),
                    _buildActionOption(
                      icon: Icons.contact_support_outlined,
                      title: 'Contáctanos',
                      onTap: _contactSupport,
                    ),
                    const SizedBox(height: 20),
                    _buildActionOption(
                      icon: Icons.settings,
                      title: 'Configuración',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ConfiguracionPage(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildActionOption(
                      icon: Icons.logout,
                      title: 'Cerrar Sesión',
                      onTap: _logout,
                      isDestructive: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: ResponsiveUtils.isMobile(context) ? 24 : 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: ResponsiveUtils.isMobile(context) ? 14 : 16,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildActionOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final Color mainBlue = const Color(0xFF413D60);
    final color = isDestructive ? Colors.red : mainBlue;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
            fontSize: ResponsiveUtils.isMobile(context) ? 14 : 16,
          ),
        ),
        trailing: Icon(Icons.arrow_forward_ios, color: color, size: 16),
        onTap: onTap,
      ),
    );
  }
}

// Mantener los diálogos existentes
class _ChangePasswordDialog extends StatefulWidget {
  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserEmail();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadUserEmail() async {
    final email = await AuthUtils.getUserEmail();
    setState(() {
      _emailController.text = email ?? '';
    });
  }

  Future<void> _requestPasswordReset() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final response = await http.post(
        Uri.parse('$apiUrl/api/password-reset/request'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': _emailController.text}),
      );

      if (response.statusCode == 200) {
        Navigator.of(context).pop();
        AlertService.showSuccess(
          context,
          title: 'Código Enviado',
          message:
              'Se ha enviado un código de verificación a tu correo electrónico.',
        );
      } else {
        final errorData = jsonDecode(response.body);
        AlertService.showError(
          context,
          title: 'Error',
          message: errorData['error'] ?? 'Error al enviar el código',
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

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, color: mainBlue, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Cambiar Contraseña',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _emailController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _requestPasswordReset,
                  style: ElevatedButton.styleFrom(backgroundColor: mainBlue),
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
                          : const Text(
                            'Enviar',
                            style: TextStyle(color: Colors.white),
                          ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChangeEmailDialog extends StatefulWidget {
  @override
  State<_ChangeEmailDialog> createState() => _ChangeEmailDialogState();
}

class _ChangeEmailDialogState extends State<_ChangeEmailDialog> {
  final _formKey = GlobalKey<FormState>();
  final _newEmailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _newEmailController.dispose();
    super.dispose();
  }

  Future<void> _requestEmailChange() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final userEmail = await AuthUtils.getUserEmail();

      final response = await http.post(
        Uri.parse('$apiUrl/api/email-change/request'),
        headers: {
          'Content-Type': 'application/json',
          'User-Email': userEmail ?? '',
        },
        body: jsonEncode({'new_email': _newEmailController.text.trim()}),
      );

      if (response.statusCode == 200) {
        Navigator.of(context).pop();
        AlertService.showSuccess(
          context,
          title: 'Código Enviado',
          message: 'Se ha enviado un código de verificación al nuevo correo.',
        );
      } else {
        final errorData = jsonDecode(response.body);
        AlertService.showError(
          context,
          title: 'Error',
          message: errorData['error'] ?? 'Error al enviar el código',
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

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.email_outlined, color: mainBlue, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Cambiar Correo',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _newEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Nuevo correo electrónico',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa el nuevo correo';
                  }
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                    return 'Formato de correo inválido';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _requestEmailChange,
                  style: ElevatedButton.styleFrom(backgroundColor: mainBlue),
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
                          : const Text(
                            'Enviar',
                            style: TextStyle(color: Colors.white),
                          ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
