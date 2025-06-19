import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/register/register_cubit.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../core/login/login_cubit.dart';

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
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => BlocProvider(
              create: (_) => RegisterCubit(),
              child: const RegisterPage(),
            ),
      ),
    );
  }

  PageRouteBuilder _createSlideRouteToRegister() {
    return PageRouteBuilder(
      pageBuilder:
          (context, animation, secondaryAnimation) => const RegisterPage(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.ease;
        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mainColor = const Color(0xFF413D60);
    final accentColor = Colors.red;
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            // Círculo superior izquierdo (azul)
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
            // Círculo superior central (azul más pequeño)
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
            // Círculo superior derecho (rojo)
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
            // Círculo inferior derecho (rojo)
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
            // Círculo inferior central (azul más pequeño)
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
            // Círculo inferior izquierdo (azul)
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
            // Círculo lateral izquierdo (rojo pequeño)
            Positioned(
              top: 180,
              left: -30,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.7),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Círculo lateral derecho (azul pequeño)
            Positioned(
              top: 220,
              right: -25,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: mainColor.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Contenido principal
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                physics: const ClampingScrollPhysics(),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo MRW centrado
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Image.asset(
                        'assets/MRWLOGO.png',
                        width: 180,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Iniciar sesión',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: mainColor,
                      ),
                    ),
                    const SizedBox(height: 32),
                    BlocProvider<LoginCubit>(
                      create: (_) => LoginCubit(),
                      child: Builder(
                        builder:
                            (context) => Form(
                              key: _formKey,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 18,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(32),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.07),
                                      blurRadius: 16,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextFormField(
                                      controller: _emailController,
                                      decoration: const InputDecoration(
                                        prefixIcon: Icon(Icons.person_outline),
                                        labelText: 'Correo electrónico',
                                        border: InputBorder.none,
                                      ),
                                      keyboardType: TextInputType.emailAddress,
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return 'Campo requerido';
                                        }
                                        final emailRegex = RegExp(
                                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                        );
                                        if (!emailRegex.hasMatch(v)) {
                                          return 'Correo electrónico inválido';
                                        }
                                        return null;
                                      },
                                    ),
                                    const Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFF0F0F0),
                                    ),
                                    TextFormField(
                                      controller: _passwordController,
                                      decoration: InputDecoration(
                                        prefixIcon: const Icon(
                                          Icons.lock_outline,
                                        ),
                                        labelText: 'Contraseña',
                                        border: InputBorder.none,
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                          ),
                                          onPressed:
                                              () => setState(
                                                () =>
                                                    _obscurePassword =
                                                        !_obscurePassword,
                                              ),
                                        ),
                                      ),
                                      obscureText: _obscurePassword,
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return 'Campo requerido';
                                        }
                                        if (v.length < 6) {
                                          return 'La contraseña debe tener al menos 6 caracteres';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 8),
                                    if (_error != null) ...[
                                      Text(
                                        _error!,
                                        style: const TextStyle(
                                          color: Colors.red,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                    Row(
                                      children: [
                                        const Spacer(),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: mainColor,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: mainColor.withOpacity(
                                                  0.18,
                                                ),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: BlocConsumer<
                                            LoginCubit,
                                            LoginState
                                          >(
                                            listener: (context, state) {
                                              if (state is LoginSuccess) {
                                                setState(() => _error = null);
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Inicio de sesión exitoso',
                                                    ),
                                                    backgroundColor:
                                                        Colors.green,
                                                  ),
                                                );
                                                Navigator.of(
                                                  context,
                                                ).pushReplacementNamed('/home');
                                              } else if (state is LoginError) {
                                                setState(
                                                  () => _error = state.message,
                                                );
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      state.message,
                                                    ),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                              }
                                            },
                                            builder: (context, state) {
                                              final isLoading =
                                                  state is LoginLoading;
                                              return IconButton(
                                                icon:
                                                    isLoading
                                                        ? const SizedBox(
                                                          width: 22,
                                                          height: 22,
                                                          child:
                                                              CircularProgressIndicator(
                                                                strokeWidth: 2,
                                                                color:
                                                                    Colors
                                                                        .white,
                                                              ),
                                                        )
                                                        : const Icon(
                                                          Icons.arrow_forward,
                                                          color: Colors.white,
                                                        ),
                                                onPressed:
                                                    isLoading
                                                        ? null
                                                        : () {
                                                          if (_formKey
                                                              .currentState!
                                                              .validate()) {
                                                            setState(
                                                              () =>
                                                                  _error = null,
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
                                                tooltip: 'Entrar',
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: _goToRegister,
                          style: TextButton.styleFrom(
                            foregroundColor: accentColor,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: const Text('Register'),
                        ),
                      ],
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
}
