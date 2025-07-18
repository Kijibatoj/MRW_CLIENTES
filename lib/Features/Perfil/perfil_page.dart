import 'package:flutter/material.dart';
import '../../core/utils/responsive_utils.dart';
import '../../core/utils/auth_utils.dart';
import '../../core/utils/alert_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'verify_email_change_page.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({Key? key}) : super(key: key);

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  String? _userName;
  String? _userEmail;
  String? _userDocument;
  String? _userPhone;
  String? _userCity;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      final userName = await AuthUtils.getUserName();
      final userEmail = await AuthUtils.getUserEmail();
      final userDocument = await AuthUtils.getUserDocumento();
      final userPhone = await AuthUtils.getUserTelefono();
      final userCity = await AuthUtils.getUserCiudad();

      setState(() {
        _userName = userName;
        _userEmail = userEmail;
        _userDocument = userDocument;
        _userPhone = userPhone;
        _userCity = userCity;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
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
        title: Row(
          children: [
            const Icon(Icons.person, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            Text(
              'Mi Perfil',
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 18 : 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body:
          _isLoading
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(mainBlue),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Cargando información...',
                      style: TextStyle(
                        color: mainBlue,
                        fontSize: isMobile ? 14 : 16,
                      ),
                    ),
                  ],
                ),
              )
              : SingleChildScrollView(
                padding: padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    // Avatar y nombre
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: isMobile ? 40 : 50,
                            backgroundColor: mainBlue.withOpacity(0.1),
                            child: Icon(
                              Icons.person,
                              size: isMobile ? 40 : 50,
                              color: mainBlue,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _userName ?? 'Usuario',
                            style: TextStyle(
                              fontSize: isMobile ? 20 : 24,
                              fontWeight: FontWeight.bold,
                              color: mainBlue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _userEmail ?? 'No disponible',
                            style: TextStyle(
                              fontSize: isMobile ? 14 : 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    // Información del usuario
                    _buildSectionTitle('Información Personal'),
                    const SizedBox(height: 16),
                    _buildInfoCard(
                      icon: Icons.badge,
                      title: 'Documento',
                      value: _userDocument ?? 'No disponible',
                      isMobile: isMobile,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.phone,
                      title: 'Teléfono',
                      value: _userPhone ?? 'No disponible',
                      isMobile: isMobile,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.location_city,
                      title: 'Ciudad',
                      value: _userCity ?? 'No disponible',
                      isMobile: isMobile,
                    ),
                    const SizedBox(height: 30),
                    // Acciones
                    _buildSectionTitle('Configuración de Cuenta'),
                    const SizedBox(height: 16),
                    _buildActionCard(
                      icon: Icons.email,
                      title: 'Cambiar Correo',
                      subtitle: 'Actualizar tu dirección de correo electrónico',
                      onTap: _showChangeEmailDialog,
                      isMobile: isMobile,
                    ),
                    const SizedBox(height: 12),
                    _buildActionCard(
                      icon: Icons.lock,
                      title: 'Cambiar Contraseña',
                      subtitle: 'Actualizar tu contraseña de acceso',
                      onTap: _showChangePasswordDialog,
                      isMobile: isMobile,
                    ),
                    const SizedBox(height: 30),
                    // Cerrar sesión
                    _buildSectionTitle('Sesión'),
                    const SizedBox(height: 16),
                    _buildActionCard(
                      icon: Icons.logout,
                      title: 'Cerrar Sesión',
                      subtitle: 'Salir de tu cuenta',
                      onTap: _logout,
                      isMobile: isMobile,
                      isDestructive: true,
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: ResponsiveUtils.isMobile(context) ? 18 : 20,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF413D60),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required bool isMobile,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Row(
          children: [
            Icon(
              icon,
              size: isMobile ? 20 : 24,
              color: const Color(0xFF413D60),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      color: const Color(0xFF413D60),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isMobile,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? Colors.red : const Color(0xFF413D60);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          child: Row(
            children: [
              Icon(icon, size: isMobile ? 20 : 24, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: isMobile ? 14 : 16,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: isMobile ? 12 : 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: isMobile ? 16 : 18,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = ResponsiveUtils.isDesktop(context);
    final isTablet = ResponsiveUtils.isTablet(context);
    final isMobile = ResponsiveUtils.isMobile(context);
    final isSmallMobile = screenWidth < 360;
    final Color mainBlue = const Color(0xFF413D60);

    // Tamaños adaptativos para el modal
    double modalWidth;
    EdgeInsets modalPadding;
    double iconSize;
    double titleSize;
    double subtitleSize;

    if (isDesktop) {
      modalWidth = 450;
      modalPadding = const EdgeInsets.all(32);
      iconSize = 28;
      titleSize = 22;
      subtitleSize = 16;
    } else if (isTablet) {
      modalWidth = 400;
      modalPadding = const EdgeInsets.all(24);
      iconSize = 26;
      titleSize = 20;
      subtitleSize = 15;
    } else if (isSmallMobile) {
      modalWidth = screenWidth * 0.95;
      modalPadding = const EdgeInsets.all(16);
      iconSize = 20;
      titleSize = 18;
      subtitleSize = 13;
    } else {
      modalWidth = screenWidth * 0.9;
      modalPadding = const EdgeInsets.all(20);
      iconSize = 24;
      titleSize = 20;
      subtitleSize = 14;
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: modalWidth,
        constraints: BoxConstraints(
          maxWidth: isDesktop ? 450 : screenWidth * 0.95,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        padding: modalPadding,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isSmallMobile ? 6 : 8),
                    decoration: BoxDecoration(
                      color: mainBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.lock_outline,
                      color: mainBlue,
                      size: iconSize,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cambiar Contraseña',
                          style: TextStyle(
                            fontSize: titleSize,
                            fontWeight: FontWeight.bold,
                            color: mainBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Actualiza tu contraseña de acceso',
                          style: TextStyle(
                            fontSize: subtitleSize,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Form
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Correo electrónico',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: mainBlue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      readOnly: true,
                      decoration: InputDecoration(
                        hintText: 'tu@correo.com',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: mainBlue, width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        prefixIcon: Icon(Icons.email_outlined, color: mainBlue),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa tu correo';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Info message
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.security, color: Colors.orange[600], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Se enviará un código de verificación a tu correo electrónico para confirmar el cambio de contraseña.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        _isLoading ? null : () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancelar',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _requestPasswordReset,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: mainBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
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
                            : const Text(
                              'Enviar Código',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                  ),
                ],
              ),
            ],
          ),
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
  bool _isValidating = false;
  String? _emailError;
  String? _currentEmail;

  @override
  void initState() {
    super.initState();
    _loadCurrentEmail();
    _newEmailController.addListener(_validateEmail);
  }

  @override
  void dispose() {
    _newEmailController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentEmail() async {
    final email = await AuthUtils.getUserEmail();
    setState(() {
      _currentEmail = email;
    });
  }

  void _validateEmail() {
    final email = _newEmailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _emailError = null;
      });
      return;
    }

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      setState(() {
        _emailError = 'Formato de correo inválido';
      });
      return;
    }

    if (email == _currentEmail) {
      setState(() {
        _emailError = 'Este ya es tu correo actual';
      });
      return;
    }

    _checkEmailAvailability(email);
  }

  Future<void> _checkEmailAvailability(String email) async {
    setState(() {
      _isValidating = true;
      _emailError = null;
    });

    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final response = await http.post(
        Uri.parse('$apiUrl/api/auth/check-email'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      if (_newEmailController.text.trim() == email) {
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['exists'] == true) {
            setState(() {
              _emailError = 'Este correo ya está en uso';
            });
          } else {
            setState(() {
              _emailError = null;
            });
          }
        }
      }
    } catch (e) {
      // Ignorar errores de conectividad para la validación
    } finally {
      setState(() {
        _isValidating = false;
      });
    }
  }

  Future<void> _requestEmailChange() async {
    if (!_formKey.currentState!.validate()) return;
    if (_emailError != null) return;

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
        Navigator.of(context).pushNamed(
          '/verify-email-change',
          arguments: {'newEmail': _newEmailController.text.trim()},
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = ResponsiveUtils.isDesktop(context);
    final isTablet = ResponsiveUtils.isTablet(context);
    final isMobile = ResponsiveUtils.isMobile(context);
    final isSmallMobile = screenWidth < 360;
    final Color mainBlue = const Color(0xFF413D60);

    // Tamaños adaptativos para el modal
    double modalWidth;
    EdgeInsets modalPadding;
    double iconSize;
    double titleSize;
    double subtitleSize;
    double fieldTextSize;

    if (isDesktop) {
      modalWidth = 500;
      modalPadding = const EdgeInsets.all(32);
      iconSize = 28;
      titleSize = 22;
      subtitleSize = 16;
      fieldTextSize = 15;
    } else if (isTablet) {
      modalWidth = 450;
      modalPadding = const EdgeInsets.all(24);
      iconSize = 26;
      titleSize = 20;
      subtitleSize = 15;
      fieldTextSize = 14;
    } else if (isSmallMobile) {
      modalWidth = screenWidth * 0.95;
      modalPadding = const EdgeInsets.all(16);
      iconSize = 20;
      titleSize = 18;
      subtitleSize = 13;
      fieldTextSize = 12;
    } else {
      modalWidth = screenWidth * 0.9;
      modalPadding = const EdgeInsets.all(20);
      iconSize = 24;
      titleSize = 20;
      subtitleSize = 14;
      fieldTextSize = 13;
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: modalWidth,
        constraints: BoxConstraints(
          maxWidth: isDesktop ? 500 : screenWidth * 0.95,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        padding: modalPadding,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isSmallMobile ? 6 : 8),
                    decoration: BoxDecoration(
                      color: mainBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.email_outlined,
                      color: mainBlue,
                      size: iconSize,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cambiar Correo',
                          style: TextStyle(
                            fontSize: titleSize,
                            fontWeight: FontWeight.bold,
                            color: mainBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Actualiza tu dirección de correo electrónico',
                          style: TextStyle(
                            fontSize: subtitleSize,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Current email info
              if (_currentEmail != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_circle,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Correo actual',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              _currentEmail!,
                              style: TextStyle(
                                fontSize: 14,
                                color: mainBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),

              // New email form
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nuevo correo electrónico',
                      style: TextStyle(
                        fontSize: fieldTextSize,
                        fontWeight: FontWeight.w600,
                        color: mainBlue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _newEmailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'ejemplo@correo.com',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: mainBlue, width: 2),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                        prefixIcon: Icon(Icons.email_outlined, color: mainBlue),
                        suffixIcon:
                            _isValidating
                                ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: Padding(
                                    padding: EdgeInsets.all(12),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                                : _emailError == null &&
                                    _newEmailController.text.isNotEmpty
                                ? const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                )
                                : null,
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
                    if (_emailError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _emailError!,
                              style: TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Info message
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[600], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Se enviará un código de verificación a tu nuevo correo electrónico.',
                        style: TextStyle(
                          fontSize: isSmallMobile ? 11 : 12,
                          color: Colors.blue[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        _isLoading ? null : () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancelar',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed:
                        (_isLoading ||
                                _emailError != null ||
                                _newEmailController.text.isEmpty)
                            ? null
                            : _requestEmailChange,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: mainBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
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
                            : const Text(
                              'Enviar Código',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
