import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/register/register_cubit.dart';

import 'login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:debounce_throttle/debounce_throttle.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import '../../core/utils/alert_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKeyStep1 = GlobalKey<FormState>();
  final _formKeyStep2 = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _addressController = TextEditingController();
  final _documentController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthdateController = TextEditingController();
  final _genderController = TextEditingController();
  final _docTypeController = TextEditingController(text: 'V');
  String _tipoUsuario = 'natural'; // 'natural' o 'empresa'
  bool _obscurePassword = true;
  final Debouncer<String> _addressDebouncer = Debouncer<String>(
    const Duration(milliseconds: 500),
    initialValue: "",
    onChanged: (_) {},
  );
  List<dynamic> _addressSuggestions = [];
  bool _initializedFromArgs = false;
  int _currentStep = 0;
  late final PageController _pageController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromArgs) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        // ...
      }
      _initializedFromArgs = true;
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _addressController.addListener(() {
      _addressDebouncer.value = _addressController.text;
    });
    _addressDebouncer.values.listen((query) {
      _searchAddress(query);
    });
  }

  static String _capitalizeWords(String input) {
    if (input.isEmpty) return input;
    return input
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  @override
  void dispose() {
    _pageController.dispose();
    _addressDebouncer.cancel();
    _nameController.dispose();
    _lastnameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _addressController.dispose();
    _documentController.dispose();
    _phoneController.dispose();
    _birthdateController.dispose();
    _genderController.dispose();
    _docTypeController.dispose();
    super.dispose();
  }

  Future<void> _searchAddress(String query) async {
    if (query.isEmpty) return;
    final url =
        "https://nominatim.openstreetmap.org/search?q=$query&country=Venezuela&format=json&addressdetails=1";
    final response = await http.get(
      Uri.parse(url),
      headers: {"User-Agent": "FlutterApp/1.0"},
    );
    if (response.statusCode == 200) {
      if (mounted) {
        setState(() {
          _addressSuggestions = json.decode(response.body);
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _addressSuggestions = [];
        });
      }
    }
  }

  Future<void> _openMapPicker() async {
    try {
      // Mostrar indicador de carga
      AlertService.showInfo(
        context,
        title: 'Obteniendo Ubicación',
        message: 'Por favor espera mientras obtenemos tu ubicación actual...',
      );

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          if (!mounted) return;
          AlertService.hideCurrentAlert();
          AlertService.showError(
            context,
            message:
                'Se requiere permiso de ubicación para usar esta función. Por favor habilítalo en configuración.',
            title: 'Permiso de Ubicación Requerido',
          );
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      // Ocultar indicador de carga
      AlertService.hideCurrentAlert();
      if (!mounted) return;
      LatLng initialPosition = LatLng(position.latitude, position.longitude);
      final picked =
          await Navigator.pushNamed(
                context,
                '/mapPicker',
                arguments: {'initialPosition': initialPosition},
              )
              as LatLng?;
      if (picked != null) {
        if (mounted) {
          setState(() {});
        }
        final url =
            "https://nominatim.openstreetmap.org/reverse?lat=${picked.latitude}&lon=${picked.longitude}&format=json";
        final response = await http.get(
          Uri.parse(url),
          headers: {"User-Agent": "FlutterApp/1.0"},
        );
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (mounted) {
            setState(() {
              _addressController.text =
                  data['display_name'] ??
                  "${picked.latitude}, ${picked.longitude}";
              _addressSuggestions = [];
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _addressController.text =
                  "${picked.latitude}, ${picked.longitude}";
              _addressSuggestions = [];
            });
          }
        }
      }
    } catch (e) {
      // Ocultar indicador de carga en caso de error
      AlertService.hideCurrentAlert();

      if (!mounted) return;

      String errorMessage = 'No se pudo obtener la ubicación actual.';
      if (e.toString().contains('timeout')) {
        errorMessage = 'Tiempo de espera agotado. Verifica tu conexión GPS.';
      } else if (e.toString().contains('disabled')) {
        errorMessage =
            'El GPS está desactivado. Por favor actívalo e intenta nuevamente.';
      }

      AlertService.showError(
        context,
        message: errorMessage,
        title: 'Error de Ubicación',
      );
    }
  }

  Future<void> _registerUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('user_registered', true);
    await prefs.setString('user_name', _nameController.text);
    await prefs.setString('documento', _documentController.text);
    await prefs.setString('telefono', _phoneController.text);
    await prefs.setString('user_email', _emailController.text);
    await prefs.setString('direccion', _addressController.text);
  }

  void _nextStep() {
    if (_formKeyStep1.currentState!.validate()) {
      setState(() => _currentStep = 1);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 200),
        curve: Curves.ease,
      );
    }
  }

  void _prevStep() {
    setState(() => _currentStep = 0);
    _pageController.previousPage(
      duration: const Duration(milliseconds: 200),
      curve: Curves.ease,
    );
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder:
            (context, animation, secondaryAnimation) => const LoginPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(-1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );
  }

  void _submitRegister(BuildContext context, RegisterState state) async {
    if (_formKeyStep2.currentState!.validate()) {
      // Validar y formatear fecha de nacimiento
      String birthdate = _birthdateController.text.trim();
      if (birthdate.isEmpty) {
        birthdate = "1900-01-01"; // Valor por defecto en lugar de string vacío
      } else {
        // Convertir formato de DD-MM-AAAA a YYYY-MM-DD
        try {
          if (birthdate.contains('-')) {
            // Formato DD-MM-AAAA
            final parts = birthdate.split('-');
            if (parts.length == 3) {
              birthdate =
                  '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
            }
          }
        } catch (e) {
          birthdate =
              "1900-01-01"; // Si hay error en conversión, usar valor por defecto
        }
      }

      final userData = {
        'nombre': _nameController.text.trim(),
        'apellido':
            _tipoUsuario == 'natural' ? _lastnameController.text.trim() : '',
        'correo': _emailController.text.trim(),
        'contrasena': _passwordController.text,
        'documento':
            '${_docTypeController.text}-${_documentController.text.trim()}',
        'telefono': _phoneController.text.trim(),
        'genero': _tipoUsuario == 'natural' ? _genderController.text : '',
        'fecha_nacimiento': birthdate,
        'direccion': _addressController.text.trim(),
        'tipo_usuario': _tipoUsuario,
      };
      context.read<RegisterCubit>().registerUser(userData);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterState>(
      listener: (context, state) async {
        if (state is RegisterSuccess) {
          AlertService.showSuccess(
            context,
            message:
                'Registro exitoso. Ahora necesitamos verificar tu identidad.',
            title: 'Registro Completado',
          );
          await _registerUser();
          if (mounted) {
            // Forzar verificación de identidad en primer registro
            Navigator.of(context).pushReplacementNamed(
              '/id-instructions',
              arguments: {
                'email': _emailController.text.trim(),
                'userName': _nameController.text.trim(),
                'fromRegistration': true,
              },
            );
          }
        } else if (state is RegisterError) {
          AlertService.showError(
            context,
            message: state.message,
            title: 'Error de Registro',
          );
        }
      },
      builder: (context, state) {
        final Color mainColor = const Color(0xFF413d60);
        final accentColor = Colors.red;

        Widget buildFormContent() {
          final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
          final screenHeight = MediaQuery.of(context).size.height;
          final availableHeight =
              screenHeight - MediaQuery.of(context).viewInsets.bottom - 100;

          return SizedBox(
            height: availableHeight,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_currentStep == 1)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.red),
                      onPressed: _prevStep,
                      tooltip: 'Atrás',
                    ),
                  ),
                // Reduce logo size when keyboard is open
                if (!isKeyboardOpen) ...[
                  Center(
                    child: Image.asset(
                      'assets/MRWLOGO.png',
                      width: 120,
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 10),
                ] else ...[
                  Center(
                    child: Image.asset(
                      'assets/MRWLOGO.png',
                      width: 60,
                      height: 60,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 5),
                ],
                Center(
                  child: Text(
                    'Registro',
                    style: TextStyle(
                      fontSize: isKeyboardOpen ? 24 : 28,
                      fontWeight: FontWeight.bold,
                      color: mainColor,
                    ),
                  ),
                ),
                SizedBox(height: isKeyboardOpen ? 5 : 10),
                // Expanded container that takes remaining space
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _RegisterStep1Form(
                        formKey: _formKeyStep1,
                        nameController: _nameController,
                        lastnameController: _lastnameController,
                        phoneController: _phoneController,
                        birthdateController: _birthdateController,
                        genderController: _genderController,
                        docTypeController: _docTypeController,
                        tipoUsuario: _tipoUsuario,
                        onTipoUsuarioChanged: (value) {
                          setState(() {
                            _tipoUsuario = value;
                          });
                        },
                        onNext: _nextStep,
                      ),
                      _RegisterStep2Form(
                        formKey: _formKeyStep2,
                        docTypeController: _docTypeController,
                        documentController: _documentController,
                        emailController: _emailController,
                        passwordController: _passwordController,
                        confirmPasswordController: _confirmPasswordController,
                        addressController: _addressController,
                        obscurePassword: _obscurePassword,
                        addressSuggestions: _addressSuggestions,
                        onObscurePasswordChanged: (value) {
                          setState(() {
                            _obscurePassword = value;
                          });
                        },
                        onAddressChanged: (value) {
                          setState(() {
                            _addressSuggestions = value;
                          });
                        },
                        openMapPicker: _openMapPicker,
                        submitRegister: () => _submitRegister(context, state),
                        registerState: state,
                        tipoUsuario: _tipoUsuario,
                      ),
                    ],
                  ),
                ),
                if (!isKeyboardOpen)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: _goToLogin,
                          child: Text(
                            '¿Ya tienes cuenta? Iniciar Sesión',
                            style: TextStyle(
                              color: accentColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: true,
          body: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Stack(
              children: [
                // Decorative circles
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

                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 550),
                        child: buildFormContent(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RegisterStep1Form extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController lastnameController;
  final TextEditingController phoneController;
  final TextEditingController birthdateController;
  final TextEditingController genderController;
  final TextEditingController docTypeController;
  final String tipoUsuario;
  final Function(String) onTipoUsuarioChanged;
  final VoidCallback onNext;

  const _RegisterStep1Form({
    required this.formKey,
    required this.nameController,
    required this.lastnameController,
    required this.phoneController,
    required this.birthdateController,
    required this.genderController,
    required this.docTypeController,
    required this.tipoUsuario,
    required this.onTipoUsuarioChanged,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final Color mainColor = const Color(0xFF413d60);
    final accentColor = Colors.red;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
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
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Selector de tipo de usuario
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tipo de Usuario',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: mainColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Column(
                      children: [
                        Row(
                          children: [
                            Radio<String>(
                              value: 'natural',
                              groupValue: tipoUsuario,
                              activeColor: Colors.red,
                              onChanged: (value) {
                                onTipoUsuarioChanged(value!);
                                docTypeController.text = 'V';
                              },
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Persona Natural',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Radio<String>(
                              value: 'empresa',
                              groupValue: tipoUsuario,
                              activeColor: Colors.red,
                              onChanged: (value) {
                                onTipoUsuarioChanged(value!);
                                docTypeController.text = 'J';
                              },
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Empresa',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: nameController,
                label: tipoUsuario == 'empresa' ? 'Razón Social' : 'Nombre',
                icon: Icons.person,
                textCapitalization: TextCapitalization.words,
                onChanged: (value) {
                  // Forzar capitalización manual
                  if (value.isNotEmpty) {
                    final capitalizedValue =
                        _RegisterPageState._capitalizeWords(value);
                    if (value != capitalizedValue) {
                      nameController.value = nameController.value.copyWith(
                        text: capitalizedValue,
                        selection: TextSelection.collapsed(
                          offset: capitalizedValue.length,
                        ),
                      );
                    }
                  }
                },
                validator:
                    (value) =>
                        value?.isEmpty ?? true
                            ? (tipoUsuario == 'empresa'
                                ? 'Ingresa la razón social'
                                : 'Ingresa tu nombre')
                            : null,
              ),
              const SizedBox(height: 16),
              if (tipoUsuario == 'natural')
                _buildTextFormField(
                  controller: lastnameController,
                  label: 'Apellido',
                  icon: Icons.person_outline,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (value) {
                    // Forzar capitalización manual
                    if (value.isNotEmpty) {
                      final capitalizedValue =
                          _RegisterPageState._capitalizeWords(value);
                      if (value != capitalizedValue) {
                        lastnameController.value = lastnameController.value
                            .copyWith(
                              text: capitalizedValue,
                              selection: TextSelection.collapsed(
                                offset: capitalizedValue.length,
                              ),
                            );
                      }
                    }
                  },
                  validator:
                      (value) =>
                          value?.isEmpty ?? true ? 'Ingresa tu apellido' : null,
                ),
              if (tipoUsuario == 'natural') const SizedBox(height: 16),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: phoneController,
                label: 'Teléfono',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator:
                    (value) =>
                        value?.isEmpty ?? true ? 'Ingresa tu teléfono' : null,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: birthdateController,
                label: 'Fecha de nacimiento',
                hintText: 'DD-MM-AAAA',
                icon: Icons.calendar_today,
                readOnly: true,
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().subtract(
                      const Duration(days: 365 * 25),
                    ), // 25 años atrás
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                    locale: const Locale('es', 'ES'),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: Theme.of(context).colorScheme.copyWith(
                            primary: const Color(0xFF413D60),
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null) {
                    birthdateController.text =
                        "${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}";
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return null; // Campo opcional
                  }

                  // Validar formato DD-MM-AAAA
                  final RegExp dateRegex = RegExp(r'^\d{2}-\d{2}-\d{4}$');
                  if (!dateRegex.hasMatch(value)) {
                    return 'Formato: DD-MM-AAAA';
                  }

                  // Validar que sea una fecha válida
                  try {
                    final parts = value.split('-');
                    final day = int.parse(parts[0]);
                    final month = int.parse(parts[1]);
                    final year = int.parse(parts[2]);
                    final date = DateTime(year, month, day);
                    final now = DateTime.now();
                    final minDate = DateTime(1900, 1, 1);

                    if (date.isAfter(now)) {
                      return 'La fecha no puede ser futura';
                    }
                    if (date.isBefore(minDate)) {
                      return 'Fecha demasiado antigua';
                    }
                  } catch (e) {
                    return 'Fecha inválida';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              if (tipoUsuario == 'natural')
                DropdownButtonFormField<String>(
                  value:
                      genderController.text.isNotEmpty
                          ? genderController.text
                          : null,
                  decoration: InputDecoration(
                    labelText: 'Género',
                    prefixIcon: Icon(Icons.wc, color: accentColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: accentColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: accentColor),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'M', child: Text('Masculino')),
                    DropdownMenuItem(value: 'F', child: Text('Femenino')),
                  ],
                  onChanged: (val) => genderController.text = val ?? '',
                  validator:
                      (value) =>
                          tipoUsuario == 'natural' && value == null
                              ? 'Selecciona tu género'
                              : null,
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: mainColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Siguiente',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
    String? hintText,
    TextCapitalization textCapitalization = TextCapitalization.none,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      textCapitalization: textCapitalization,
      style: const TextStyle(color: Color(0xFF413D60), fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: Colors.red),
        suffixIcon: suffixIcon,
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator,
    );
  }
}

class _RegisterStep2Form extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController docTypeController;
  final TextEditingController documentController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final TextEditingController addressController;
  final bool obscurePassword;
  final List<dynamic> addressSuggestions;
  final ValueChanged<bool> onObscurePasswordChanged;
  final ValueChanged<List<dynamic>> onAddressChanged;
  final VoidCallback openMapPicker;
  final VoidCallback submitRegister;
  final RegisterState registerState;
  final String tipoUsuario;

  const _RegisterStep2Form({
    required this.formKey,
    required this.docTypeController,
    required this.documentController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.addressController,
    required this.obscurePassword,
    required this.addressSuggestions,
    required this.onObscurePasswordChanged,
    required this.onAddressChanged,
    required this.openMapPicker,
    required this.submitRegister,
    required this.registerState,
    required this.tipoUsuario,
  });

  @override
  Widget build(BuildContext context) {
    final Color mainColor = const Color(0xFF413d60);
    final accentColor = Colors.red;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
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
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      value: docTypeController.text,
                      decoration: InputDecoration(
                        labelText: 'Tipo',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: accentColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: accentColor),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                      ),
                      items:
                          tipoUsuario == 'empresa'
                              ? const [
                                DropdownMenuItem(value: 'J', child: Text('J')),
                                DropdownMenuItem(value: 'G', child: Text('G')),
                              ]
                              : const [
                                DropdownMenuItem(value: 'V', child: Text('V')),
                                DropdownMenuItem(value: 'E', child: Text('E')),
                              ],
                      onChanged: (val) => docTypeController.text = val ?? 'V',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 7,
                    child: _buildTextFormField(
                      controller: documentController,
                      label: tipoUsuario == 'empresa' ? 'RIF' : 'Cédula',
                      icon: Icons.badge,
                      keyboardType: TextInputType.text,
                      validator:
                          (value) =>
                              value?.isEmpty ?? true
                                  ? (tipoUsuario == 'empresa'
                                      ? 'Ingresa el RIF'
                                      : 'Ingresa tu cédula')
                                  : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: emailController,
                label: 'Correo electrónico',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                onChanged: (value) {
                  // Convertir a minúsculas automáticamente
                  if (value != null && value != value.toLowerCase()) {
                    emailController.value = emailController.value.copyWith(
                      text: value.toLowerCase(),
                      selection: TextSelection.collapsed(
                        offset: value.toLowerCase().length,
                      ),
                    );
                  }
                },
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Ingresa tu correo';
                  if (!RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  ).hasMatch(value!))
                    return 'Correo inválido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: passwordController,
                label: 'Contraseña',
                icon: Icons.lock,
                obscureText: obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: accentColor,
                  ),
                  onPressed: () => onObscurePasswordChanged(!obscurePassword),
                ),
                validator:
                    (value) =>
                        value?.isEmpty ?? true ? 'Ingresa tu contraseña' : null,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: confirmPasswordController,
                label: 'Confirmar Contraseña',
                icon: Icons.lock_outline,
                obscureText: obscurePassword,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Confirma tu contraseña';
                  if (value != passwordController.text)
                    return 'Las contraseñas no coinciden';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: addressController,
                label: 'Dirección',
                icon: Icons.location_on,
                maxLines: 2,
                validator:
                    (value) =>
                        value?.isEmpty ?? true ? 'Ingresa tu dirección' : null,
                suffixIcon: IconButton(
                  icon: Icon(Icons.my_location, color: accentColor),
                  onPressed: openMapPicker,
                  tooltip: 'Obtener mi ubicación actual',
                ),
              ),
              if (addressSuggestions.isNotEmpty)
                Container(
                  constraints: const BoxConstraints(maxHeight: 150),
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: accentColor.withAlpha(128)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: addressSuggestions.length,
                    itemBuilder: (context, index) {
                      final item = addressSuggestions[index];
                      return ListTile(
                        title: Text(
                          item['display_name'],
                          style: TextStyle(color: mainColor),
                        ),
                        onTap: () {
                          addressController.text = item['display_name'];
                          onAddressChanged([]);
                          FocusScope.of(context).unfocus();
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed:
                    registerState is RegisterLoading ? null : submitRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: mainColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child:
                    registerState is RegisterLoading
                        ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                        : const Text(
                          'Registrarse',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
    String? hintText,
    TextCapitalization textCapitalization = TextCapitalization.none,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      textCapitalization: textCapitalization,
      style: const TextStyle(color: Color(0xFF413D60), fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: Colors.red),
        suffixIcon: suffixIcon,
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator,
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height * 0.7);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.8,
      size.width * 0.5,
      size.height * 0.7,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.6,
      size.width,
      size.height * 0.7,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
