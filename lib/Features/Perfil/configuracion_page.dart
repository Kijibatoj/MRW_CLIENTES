import 'package:flutter/material.dart';
import '../../core/utils/responsive_utils.dart';
import '../../core/utils/auth_utils.dart';
import '../../core/utils/alert_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ConfiguracionPage extends StatefulWidget {
  const ConfiguracionPage({Key? key}) : super(key: key);

  @override
  State<ConfiguracionPage> createState() => _ConfiguracionPageState();
}

class _ConfiguracionPageState extends State<ConfiguracionPage> {
  final Color mainBlue = const Color(0xFF413D60);
  final Color mainRed = Colors.red;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final padding = ResponsiveUtils.getResponsivePadding(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: mainBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Configuración',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: padding,
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Sección de Fotos
            _buildSectionCard('Imágenes de Perfil', Icons.photo_camera, [
              _buildActionTile(
                'Foto de Perfil',
                'Actualizar tu imagen de perfil',
                Icons.account_circle,
                () => _showImageInfo('perfil'),
              ),
              const SizedBox(height: 12),
              _buildActionTile(
                'Foto de Cédula',
                'Actualizar imagen de identificación',
                Icons.badge,
                () => _goToIdVerification(),
              ),
            ]),

            const SizedBox(height: 20),

            // Sección de Seguridad
            _buildSectionCard('Seguridad', Icons.security, [
              _buildActionTile(
                'Cambiar Contraseña',
                'Actualizar tu contraseña de acceso',
                Icons.lock,
                () => _showChangePasswordDialog(),
              ),
              const SizedBox(height: 12),
              _buildActionTile(
                'Cambiar Correo',
                'Actualizar tu correo electrónico',
                Icons.email,
                () => _showChangeEmailDialog(),
              ),
            ]),

            const SizedBox(height: 20),

            // Sección de Cuenta
            _buildSectionCard('Mi Cuenta', Icons.person, [
              _buildActionTile(
                'Información Personal',
                'Ver y editar datos básicos',
                Icons.edit,
                () => _showInfoDialog(),
              ),
              const SizedBox(height: 12),
              _buildActionTile(
                'Verificación de Identidad',
                'Completar verificación si no se ha hecho',
                Icons.verified_user,
                () => _goToIdVerification(),
                color: Colors.orange,
              ),
            ]),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: mainBlue, size: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: mainBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap, {
    Color? color,
  }) {
    final tileColor = color ?? mainBlue;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: tileColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tileColor.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: tileColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, color: tileColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: tileColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: tileColor, size: 16),
          ],
        ),
      ),
    );
  }

  void _showImageInfo(String type) {
    AlertService.showInfo(
      context,
      title: 'Gestión de Imágenes',
      message:
          'Para actualizar tu foto de $type, por favor contacta con soporte. Esta funcionalidad estará disponible próximamente.',
    );
  }

  void _showChangePasswordDialog() {
    showDialog(context: context, builder: (context) => _ChangePasswordDialog());
  }

  void _showChangeEmailDialog() {
    showDialog(context: context, builder: (context) => _ChangeEmailDialog());
  }

  void _showInfoDialog() {
    AlertService.showInfo(
      context,
      title: 'Información Personal',
      message:
          'Esta funcionalidad estará disponible próximamente. Por ahora puedes cambiar tu contraseña y correo electrónico.',
    );
  }

  void _goToIdVerification() {
    Navigator.of(context).pushNamed('/id-instructions');
  }
}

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
            const SizedBox(height: 8),
            const Text(
              'Se enviará un código de verificación a tu correo electrónico',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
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
                            'Enviar Código',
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
              'Cambiar Correo Electrónico',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ingresa tu nuevo correo electrónico. Se enviará un código de verificación.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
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
                            'Enviar Código',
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
