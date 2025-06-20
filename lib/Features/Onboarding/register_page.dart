import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/register/register_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:debounce_throttle/debounce_throttle.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'dart:ui';
import '../../core/utils/responsive_utils.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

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
  final _addressController = TextEditingController();
  final _documentController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthdateController = TextEditingController();
  final _genderController = TextEditingController();
  final _docTypeController = TextEditingController(text: 'V');
  bool _obscurePassword = true;
  DateTime? _selectedBirthdate;
  final Debouncer<String> _addressDebouncer = Debouncer<String>(
    Duration(milliseconds: 500),
    initialValue: "",
    onChanged: (_) {},
  );
  List<dynamic> _addressSuggestions = [];
  LatLng? _selectedLocation;
  bool _initializedFromArgs = false;
  int _currentStep = 0;
  bool _loading = false;
  String? _error;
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

  @override
  void dispose() {
    _pageController.dispose();
    _addressDebouncer.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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
      setState(() {
        _addressSuggestions = json.decode(response.body);
      });
    } else {
      setState(() {
        _addressSuggestions = [];
      });
    }
  }

  Future<void> _openMapPicker() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permiso de ubicación denegado.')),
        );
        return;
      }
    }
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    LatLng initialPosition = LatLng(position.latitude, position.longitude);
    final picked =
        await Navigator.pushNamed(
              context,
              '/mapPicker',
              arguments: {'initialPosition': initialPosition},
            )
            as LatLng?;
    if (picked != null) {
      setState(() {
        _selectedLocation = picked;
      });
      // Obtener dirección legible
      final url =
          "https://nominatim.openstreetmap.org/reverse?lat=${picked.latitude}&lon=${picked.longitude}&format=json";
      final response = await http.get(
        Uri.parse(url),
        headers: {"User-Agent": "FlutterApp/1.0"},
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _addressController.text =
              data['display_name'] ?? "${picked.latitude}, ${picked.longitude}";
          _addressSuggestions = [];
        });
      } else {
        setState(() {
          _addressController.text = "${picked.latitude}, ${picked.longitude}";
          _addressSuggestions = [];
        });
      }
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
        duration: const Duration(milliseconds: 350),
        curve: Curves.ease,
      );
    }
  }

  void _prevStep() {
    setState(() => _currentStep = 0);
    _pageController.previousPage(
      duration: const Duration(milliseconds: 350),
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
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  void _submitRegister(BuildContext context, RegisterState state) {
    if (_formKeyStep2.currentState!.validate()) {
      final data = {
        "nombre": _nameController.text,
        "apellido": _lastnameController.text,
        "correo": _emailController.text,
        "contrasena": _passwordController.text,
        "telefono": _phoneController.text,
        "direccion": _addressController.text,
        "fechaNacimiento": _birthdateController.text,
        "genero": _genderController.text,
        "documento": _documentController.text,
        "tipoDocumento": _docTypeController.text,
        "rol": "usuario",
      };
      context.read<RegisterCubit>().registerUser(data);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterState>(
      listener: (context, state) {
        if (state is RegisterSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Usuario creado exitosamente')),
          );
          Navigator.of(
            context,
            rootNavigator: true,
          ).pushReplacementNamed('/home');
        } else if (state is RegisterError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final Color mainColor = const Color(0xFF413d60);
        final accentColor = Colors.red;
        final spacing = ResponsiveUtils.getResponsiveSpacing(context);
        final isMobile = ResponsiveUtils.isMobile(context);

        return Scaffold(
          backgroundColor: Colors.white,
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
                SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 16.0,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Botón de retroceso solo en el segundo paso
                        if (_currentStep == 1)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              icon: const Icon(
                                Icons.arrow_back,
                                color: Colors.red,
                              ),
                              onPressed: _prevStep,
                              tooltip: 'Atrás',
                            ),
                          ),
                        Center(
                          child: Image.asset(
                            'assets/MRWLOGO.png',
                            width: 150,
                            height: 150,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Text(
                            'Registro',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: mainColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: PageView(
                            controller: _pageController,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              _buildStep1Form(
                                mainColor,
                                accentColor,
                                spacing,
                                isMobile,
                              ),
                              _buildStep2Form(
                                mainColor,
                                accentColor,
                                spacing,
                                isMobile,
                                state,
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton(
                                onPressed: _goToLogin,
                                child: Text(
                                  'Iniciar Sesión',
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
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStep1Form(
    Color mainColor,
    Color accentColor,
    double spacing,
    bool isMobile,
  ) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Form(
          key: _formKeyStep1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextFormField(
                controller: _nameController,
                label: 'Nombre',
                icon: Icons.person,
                validator:
                    (value) =>
                        value?.isEmpty ?? true ? 'Ingresa tu nombre' : null,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _lastnameController,
                label: 'Apellido',
                icon: Icons.person_outline,
                validator:
                    (value) =>
                        value?.isEmpty ?? true ? 'Ingresa tu apellido' : null,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _phoneController,
                label: 'Teléfono',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator:
                    (value) =>
                        value?.isEmpty ?? true ? 'Ingresa tu teléfono' : null,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _birthdateController,
                label: 'Fecha de nacimiento',
                icon: Icons.calendar_today,
                readOnly: true,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime(2000, 1, 1),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() {
                      _selectedBirthdate = picked;
                      _birthdateController.text =
                          "${picked.toLocal()}".split(' ')[0];
                    });
                  }
                },
                validator:
                    (value) =>
                        value?.isEmpty ?? true
                            ? 'Selecciona tu fecha de nacimiento'
                            : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value:
                    _genderController.text.isNotEmpty
                        ? _genderController.text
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
                onChanged:
                    (val) => setState(() => _genderController.text = val ?? ''),
                validator:
                    (value) => value == null ? 'Selecciona tu género' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _nextStep,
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

  Widget _buildStep2Form(
    Color mainColor,
    Color accentColor,
    double spacing,
    bool isMobile,
    RegisterState state,
  ) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Form(
          key: _formKeyStep2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    flex: 4,
                    child: DropdownButtonFormField<String>(
                      value: _docTypeController.text,
                      decoration: InputDecoration(
                        labelText: 'Tipo',
                        prefixIcon: Icon(Icons.badge, color: accentColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: accentColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: accentColor),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 0,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'V', child: Text('V')),
                        DropdownMenuItem(value: 'E', child: Text('E')),
                      ],
                      onChanged:
                          (val) => setState(
                            () => _docTypeController.text = val ?? 'V',
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 5,
                    child: _buildTextFormField(
                      controller: _documentController,
                      label: 'Cédula',
                      icon: Icons.credit_card,
                      keyboardType: TextInputType.number,
                      validator:
                          (value) =>
                              value?.isEmpty ?? true
                                  ? 'Ingresa tu cédula'
                                  : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _emailController,
                label: 'Correo electrónico',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator:
                    (value) =>
                        value?.isEmpty ?? true ? 'Ingresa tu correo' : null,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _passwordController,
                label: 'Contraseña',
                icon: Icons.lock,
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: accentColor,
                  ),
                  onPressed:
                      () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                ),
                validator:
                    (value) =>
                        value?.isEmpty ?? true ? 'Ingresa tu contraseña' : null,
              ),
              const SizedBox(height: 16),
              _buildTextFormField(
                controller: _addressController,
                label: 'Dirección',
                icon: Icons.location_on,
                maxLines: 2,
                validator:
                    (value) =>
                        value?.isEmpty ?? true ? 'Ingresa tu dirección' : null,
                suffixIcon: IconButton(
                  icon: Icon(Icons.map, color: accentColor),
                  onPressed: _openMapPicker,
                ),
              ),
              if (_addressSuggestions.isNotEmpty)
                Container(
                  constraints: BoxConstraints(maxHeight: 200),
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: accentColor),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _addressSuggestions.length,
                    itemBuilder: (context, index) {
                      final item = _addressSuggestions[index];
                      return ListTile(
                        title: Text(
                          item['display_name'],
                          style: TextStyle(color: mainColor),
                        ),
                        onTap: () {
                          setState(() {
                            _addressController.text = item['display_name'];
                            _addressSuggestions = [];
                          });
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed:
                    state is RegisterLoading
                        ? null
                        : () => _submitRegister(context, state),
                style: ElevatedButton.styleFrom(
                  backgroundColor: mainColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child:
                    state is RegisterLoading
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
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      style: const TextStyle(color: Color(0xFF413D60), fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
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

  Widget _buildSocialButton({
    required VoidCallback onTap,
    required String imagePath,
    required bool isMobile,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: isMobile ? 44 : 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Image.asset(
            imagePath,
            height: isMobile ? 24 : 28,
            fit: BoxFit.contain,
          ),
        ),
      ),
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
