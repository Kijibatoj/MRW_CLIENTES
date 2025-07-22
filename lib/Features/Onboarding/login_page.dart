import 'package:flutter/material.dart';

import 'register_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/login/login_cubit.dart';
import '../../core/utils/responsive_utils.dart';
import '../SplashScreen/splash_screen.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _error;

  void _goToRegister() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const RegisterPage()));
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final mainColor = const Color(0xFF413D60);
    final accentColor = Colors.redAccent;

    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            // Gradient background with soft curves
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, Colors.grey.shade200],
                  ),
                ),
              ),
            ),

            // Soft floating circles
            ..._buildFloatingCircles(mainColor, accentColor),

            // Main content
            SafeArea(
              child: ResponsiveUtils.responsiveCenter(
                context: context,
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 32),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ResponsiveUtils.getResponsiveFormWidth(context),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: constraints.maxHeight,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Logo
                                    Padding(
                                      padding: EdgeInsets.only(
                                        bottom: isMobile ? 24 : 32,
                                      ),
                                      child: Image.asset(
                                        'assets/MRWLOGO.png',
                                        width:
                                            ResponsiveUtils.isDesktop(context)
                                                ? 280
                                                : (isMobile ? 180 : 240),
                                        height:
                                            ResponsiveUtils.isDesktop(context)
                                                ? 140
                                                : (isMobile ? 100 : 120),
                                        fit: BoxFit.contain,
                                      ),
                                    ),

                                    // Title
                                    Text(
                                      'Bienvenido',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize:
                                            ResponsiveUtils.getResponsiveFontSize(
                                              context,
                                              isMobile ? 28 : 32,
                                            ),
                                        fontWeight: FontWeight.bold,
                                        color: mainColor,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Inicia sesión para continuar',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize:
                                            ResponsiveUtils.getResponsiveFontSize(
                                              context,
                                              isMobile ? 16 : 14,
                                            ),
                                        color: Colors.grey[700],
                                      ),
                                    ),

                                    SizedBox(
                                      height:
                                          ResponsiveUtils.isDesktop(context)
                                              ? 40
                                              : (isMobile ? 24 : 32),
                                    ),

                                    // Form card
                                    Container(
                                      padding: EdgeInsets.all(
                                        ResponsiveUtils.isDesktop(context)
                                            ? 40
                                            : (isMobile ? 24 : 32),
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.95),
                                        borderRadius: BorderRadius.circular(24),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.08,
                                            ),
                                            blurRadius: 20,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: Form(
                                        key: _formKey,
                                        child: Column(
                                          children: [
                                            // Email field
                                            _buildInputField(
                                              context,
                                              controller: _emailController,
                                              label: 'Correo electrónico',
                                              icon: Icons.person_outline,
                                              keyboardType:
                                                  TextInputType.emailAddress,
                                              validator: (v) {
                                                if (v == null || v.isEmpty)
                                                  return 'Campo requerido';
                                                final emailRegex = RegExp(
                                                  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                                );
                                                if (!emailRegex.hasMatch(v))
                                                  return 'Correo inválido';
                                                return null;
                                              },
                                            ),

                                            SizedBox(
                                              height: isMobile ? 20 : 16,
                                            ),

                                            // Password field
                                            _buildInputField(
                                              context,
                                              controller: _passwordController,
                                              label: 'Contraseña',
                                              icon: Icons.lock_outline,
                                              obscureText: _obscurePassword,
                                              suffixIcon: IconButton(
                                                icon: Icon(
                                                  _obscurePassword
                                                      ? Icons.visibility_off
                                                      : Icons.visibility,
                                                ),
                                                onPressed:
                                                    () => setState(
                                                      () =>
                                                          _obscurePassword =
                                                              !_obscurePassword,
                                                    ),
                                              ),
                                              validator: (v) {
                                                if (v == null || v.isEmpty)
                                                  return 'Campo requerido';
                                                if (v.length < 6)
                                                  return 'Mínimo 6 caracteres';
                                                return null;
                                              },
                                            ),

                                            if (_error != null)
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 12,
                                                    ),
                                                child: Text(
                                                  _error!,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),

                                            SizedBox(
                                              height: isMobile ? 24 : 20,
                                            ),

                                            // Login button
                                            BlocConsumer<
                                              LoginCubit,
                                              LoginState
                                            >(
                                              listener: (context, state) async {
                                                if (state is LoginSuccess) {
                                                  setState(() => _error = null);
                                                  Navigator.of(
                                                    context,
                                                  ).pushReplacementNamed(
                                                    '/home',
                                                  );
                                                } else if (state
                                                    is LoginError) {
                                                  setState(
                                                    () =>
                                                        _error = state.message,
                                                  );
                                                }
                                              },
                                              builder: (context, state) {
                                                final isLoading =
                                                    state is LoginLoading;
                                                return AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 300,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        isLoading
                                                            ? accentColor
                                                                .withOpacity(
                                                                  0.7,
                                                                )
                                                            : accentColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          30,
                                                        ),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: accentColor
                                                            .withOpacity(0.3),
                                                        blurRadius: 12,
                                                        offset: const Offset(
                                                          0,
                                                          4,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  child: Material(
                                                    color: Colors.transparent,
                                                    child: InkWell(
                                                      onTap:
                                                          isLoading
                                                              ? null
                                                              : () {
                                                                if (_formKey
                                                                    .currentState!
                                                                    .validate()) {
                                                                  setState(
                                                                    () =>
                                                                        _error =
                                                                            null,
                                                                  );
                                                                  final data = {
                                                                    'correo':
                                                                        _emailController
                                                                            .text
                                                                            .trim(),
                                                                    'contrasena':
                                                                        _passwordController
                                                                            .text,
                                                                  };
                                                                  context
                                                                      .read<
                                                                        LoginCubit
                                                                      >()
                                                                      .loginUser(
                                                                        data,
                                                                      );
                                                                }
                                                              },
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            30,
                                                          ),
                                                      child: Container(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              vertical:
                                                                  isMobile
                                                                      ? 16
                                                                      : 14,
                                                              horizontal: 24,
                                                            ),
                                                        alignment:
                                                            Alignment.center,
                                                        child:
                                                            isLoading
                                                                ? SizedBox(
                                                                  width: 20,
                                                                  height: 20,
                                                                  child: CircularProgressIndicator(
                                                                    strokeWidth:
                                                                        2,
                                                                    color:
                                                                        Colors
                                                                            .white,
                                                                  ),
                                                                )
                                                                : Text(
                                                                  'Entrar',
                                                                  style: TextStyle(
                                                                    color:
                                                                        Colors
                                                                            .white,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    fontSize:
                                                                        isMobile
                                                                            ? 16
                                                                            : 14,
                                                                  ),
                                                                ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    SizedBox(height: isMobile ? 20 : 16),

                                    // Forgot Password Button
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(
                                          context,
                                        ).pushNamed('/forgot-password');
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                        textStyle: TextStyle(
                                          fontSize: isMobile ? 14 : 12,
                                        ),
                                      ),
                                      child: const Text(
                                        '¿Olvidaste tu contraseña?',
                                      ),
                                    ),

                                    SizedBox(height: 8),

                                    // Register Button
                                    TextButton(
                                      onPressed: _goToRegister,
                                      style: TextButton.styleFrom(
                                        foregroundColor: mainColor,
                                        textStyle: TextStyle(
                                          fontSize: isMobile ? 16 : 14,
                                        ),
                                      ),
                                      child: const Text(
                                        '¿No tienes cuenta? Regístrate',
                                      ),
                                    ),

                                    // Onboarding Button
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    const SplashScreen(),
                                          ),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: mainColor.withOpacity(
                                          0.6,
                                        ),
                                        textStyle: TextStyle(
                                          fontSize: isMobile ? 14 : 12,
                                        ),
                                      ),
                                      child: const Text('Ver tutorial'),
                                    ),
                                    SizedBox(
                                      height: isMobile ? 20 : 16,
                                    ), // Espaciado final controlado
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFloatingCircles(Color mainColor, Color accentColor) {
    return [
      Positioned(
        top: -60,
        left: -40,
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: mainColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
        ),
      ),
      Positioned(
        top: -40,
        right: -30,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
        ),
      ),
      Positioned(
        bottom: -50,
        left: -30,
        child: Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: mainColor.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
        ),
      ),
      Positioned(
        bottom: -60,
        right: -50,
        child: Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: accentColor.withAlpha(25),
            shape: BoxShape.circle,
          ),
        ),
      ),
    ];
  }

  Widget _buildInputField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
    FormFieldValidator<String>? validator,
  }) {
    final isMobile = ResponsiveUtils.isMobile(context);
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Theme.of(context).primaryColor),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.grey.shade200,
        contentPadding: EdgeInsets.symmetric(
          vertical: isMobile ? 16 : 12,
          horizontal: 16,
        ),
        labelStyle: TextStyle(color: Colors.grey[600]),
      ),
      style: TextStyle(fontSize: isMobile ? 16 : 14),
    );
  }
}
