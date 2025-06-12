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
import 'dart:ui'; // <-- Asegura este import para Path de Flutter
import '../../core/utils/responsive_utils.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromArgs) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        // if ((args['nombre'] ?? '').isNotEmpty) {
        //   _nameController.text = args['nombre'] ?? '';
        // }
        // if ((args['cedula'] ?? '').isNotEmpty) {
        //   _documentController.text = args['cedula'] ?? '';
        // }
      }
      _initializedFromArgs = true;
    }
  }

  @override
  void initState() {
    super.initState();
    _addressController.addListener(() {
      _addressDebouncer.value = _addressController.text;
    });
    _addressDebouncer.values.listen((query) {
      _searchAddress(query);
    });
  }

  @override
  void dispose() {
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

  @override
  Widget build(BuildContext context) {
    final Color mainColor = const Color(0xFF413d60);
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);
    final isMobile = ResponsiveUtils.isMobile(context);

    return BlocProvider(
      create: (_) => RegisterCubit(),
      child: BlocConsumer<RegisterCubit, RegisterState>(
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
          return Scaffold(
            backgroundColor: Colors.white,
            resizeToAvoidBottomInset: false,
            body: Stack(
              children: [
                ClipPath(
                  clipper: WaveClipper(),
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.4,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF413D60), Color(0xFF534E7D)],
                      ),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Image.asset(
                          'assets/mrw-logo-blanco.png',
                          width: isMobile ? 260 : 220,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      left: padding.left,
                      right: padding.right,
                      top: MediaQuery.of(context).size.height * 0.32,
                      bottom:
                          padding.bottom +
                          MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Crear una cuenta',
                          style: Theme.of(context).textTheme.displayMedium
                              ?.copyWith(color: const Color(0xFF413D60)),
                        ),
                        SizedBox(height: spacing * 2),
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              _buildTextFormField(
                                controller: _nameController,
                                label: 'Nombre',
                                icon: Icons.person,
                                fillColor: Colors.white,
                                borderColor: Colors.red,
                                validator:
                                    (value) =>
                                        value == null || value.isEmpty
                                            ? 'Ingresa tu nombre'
                                            : null,
                              ),
                              SizedBox(height: spacing),
                              _buildTextFormField(
                                controller: _lastnameController,
                                label: 'Apellido',
                                icon: Icons.person_outline,
                                fillColor: Colors.white,
                                borderColor: Colors.red,
                                validator:
                                    (value) =>
                                        value == null || value.isEmpty
                                            ? 'Ingresa tu apellido'
                                            : null,
                              ),
                              SizedBox(height: spacing),
                              if (kIsWeb) ...[
                                _buildTextFormField(
                                  controller: _documentController,
                                  label: 'Cédula',
                                  icon: Icons.badge,
                                  keyboardType: TextInputType.number,
                                  fillColor: Colors.white,
                                  borderColor: Colors.red,
                                  validator:
                                      (value) =>
                                          value == null || value.isEmpty
                                              ? 'Ingresa tu cédula'
                                              : null,
                                ),
                                SizedBox(height: spacing),
                              ],
                              _buildTextFormField(
                                controller: _phoneController,
                                label: 'Teléfono',
                                icon: Icons.phone,
                                keyboardType: TextInputType.phone,
                                fillColor: Colors.white,
                                borderColor: Colors.red,
                                validator:
                                    (value) =>
                                        value == null || value.isEmpty
                                            ? 'Ingresa tu teléfono'
                                            : null,
                              ),
                              SizedBox(height: spacing),
                              _buildTextFormField(
                                controller: _emailController,
                                label: 'Correo electrónico',
                                icon: Icons.email,
                                keyboardType: TextInputType.emailAddress,
                                fillColor: Colors.white,
                                borderColor: Colors.red,
                                validator:
                                    (value) =>
                                        value == null || value.isEmpty
                                            ? 'Ingresa tu correo'
                                            : null,
                              ),
                              SizedBox(height: spacing),
                              _buildTextFormField(
                                controller: _passwordController,
                                label: 'Contraseña',
                                icon: Icons.lock,
                                obscureText: _obscurePassword,
                                fillColor: Colors.white,
                                borderColor: Colors.red,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.red,
                                  ),
                                  onPressed:
                                      () => setState(
                                        () =>
                                            _obscurePassword =
                                                !_obscurePassword,
                                      ),
                                ),
                                validator:
                                    (value) =>
                                        value == null || value.isEmpty
                                            ? 'Ingresa tu contraseña'
                                            : null,
                              ),
                              SizedBox(height: spacing),
                              _buildTextFormField(
                                controller: _addressController,
                                label: 'Dirección',
                                icon: Icons.location_on,
                                maxLines: 2,
                                fillColor: Colors.white,
                                borderColor: Colors.red,
                                validator:
                                    (value) =>
                                        value == null || value.isEmpty
                                            ? 'Ingresa tu dirección'
                                            : null,
                                suffixIcon: IconButton(
                                  icon: const Icon(
                                    Icons.map,
                                    color: Colors.red,
                                  ),
                                  onPressed: _openMapPicker,
                                ),
                              ),
                              if (_addressSuggestions.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(color: Colors.red),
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
                                          style: const TextStyle(
                                            color: Color(0xFF413D60),
                                          ),
                                        ),
                                        onTap: () {
                                          setState(() {
                                            _addressController.text =
                                                item['display_name'];
                                            _addressSuggestions = [];
                                          });
                                        },
                                      );
                                    },
                                  ),
                                ),
                              SizedBox(height: spacing),
                              _buildTextFormField(
                                controller: _birthdateController,
                                label: 'Fecha de nacimiento',
                                icon: Icons.cake,
                                readOnly: true,
                                fillColor: Colors.white,
                                borderColor: Colors.red,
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
                                        value == null || value.isEmpty
                                            ? 'Selecciona tu fecha de nacimiento'
                                            : null,
                              ),
                              SizedBox(height: spacing),
                              DropdownButtonFormField<String>(
                                value:
                                    _genderController.text.isNotEmpty
                                        ? _genderController.text
                                        : null,
                                items: [
                                  DropdownMenuItem(
                                    value: 'M',
                                    child: Text('Masculino'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'F',
                                    child: Text('Femenino'),
                                  ),
                                ],
                                onChanged:
                                    (val) => setState(
                                      () => _genderController.text = val ?? '',
                                    ),
                                decoration: InputDecoration(
                                  labelText: 'Género',
                                  prefixIcon: Icon(Icons.wc, color: Colors.red),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                validator:
                                    (value) =>
                                        value == null || value.isEmpty
                                            ? 'Selecciona tu género'
                                            : null,
                              ),
                              SizedBox(height: spacing),
                              DropdownButtonFormField<String>(
                                value:
                                    _docTypeController.text.isNotEmpty
                                        ? _docTypeController.text
                                        : 'V',
                                items: [
                                  DropdownMenuItem(
                                    value: 'V',
                                    child: Text('V'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'E',
                                    child: Text('E'),
                                  ),
                                ],
                                onChanged:
                                    (val) => setState(
                                      () =>
                                          _docTypeController.text = val ?? 'V',
                                    ),
                                decoration: InputDecoration(
                                  labelText: 'Tipo de documento',
                                  prefixIcon: Icon(
                                    Icons.credit_card,
                                    color: Colors.red,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                validator:
                                    (value) =>
                                        value == null || value.isEmpty
                                            ? 'Selecciona el tipo de documento'
                                            : null,
                              ),
                              SizedBox(height: spacing * 2),
                              SizedBox(
                                width: double.infinity,
                                height: isMobile ? 44 : 48,
                                child:
                                    state is RegisterLoading
                                        ? Center(
                                          child: CircularProgressIndicator(),
                                        )
                                        : ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: mainColor,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                          onPressed: () {
                                            if (_formKey.currentState!
                                                .validate()) {
                                              final data = {
                                                "nombre": _nameController.text,
                                                "apellido":
                                                    _lastnameController.text,
                                                "correo": _emailController.text,
                                                "contrasena":
                                                    _passwordController.text,
                                                "telefono":
                                                    _phoneController.text,
                                                "direccion":
                                                    _addressController.text,
                                                "fechaNacimiento":
                                                    _birthdateController.text,
                                                "genero":
                                                    _genderController.text,
                                                "documento":
                                                    _documentController.text,
                                                "tipoDocumento":
                                                    _docTypeController.text,
                                                "rol": "usuario",
                                              };
                                              context
                                                  .read<RegisterCubit>()
                                                  .registerUser(data);
                                            }
                                          },
                                          child: Text(
                                            'Registrarse',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: isMobile ? 16 : 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                              ),
                              SizedBox(height: spacing * 2),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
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
    Color fillColor = Colors.white,
    Color borderColor = Colors.red,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: Color(0xFF413D60)),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: borderColor),
        labelText: label,
        labelStyle: TextStyle(color: borderColor.withOpacity(0.7)),
        filled: true,
        fillColor: fillColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 16,
        ),
      ),
      validator: validator,
      readOnly: readOnly,
      onTap: onTap,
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
