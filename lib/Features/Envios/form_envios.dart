import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../core/utils/responsive_utils.dart';
import '../Agencias/agencia_selector.dart';
import 'package:debounce_throttle/debounce_throttle.dart';
import '../../core/utils/alert_service.dart';

class ConsolidacionEnvioScreen extends StatefulWidget {
  const ConsolidacionEnvioScreen({Key? key}) : super(key: key);

  @override
  _ConsolidacionEnvioScreenState createState() =>
      _ConsolidacionEnvioScreenState();
}

class _ConsolidacionEnvioScreenState extends State<ConsolidacionEnvioScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  String _remitenteNombre = '';
  String _remitenteDoc = '';
  String _remitenteTelefono = '';
  String _remitenteEmail = '';
  String _remitenteCiudad = '';

  // Controladores para los campos del destinatario
  final TextEditingController _destinatarioDocController =
      TextEditingController();
  final TextEditingController _destinatarioNombreController =
      TextEditingController();
  final TextEditingController _destinatarioApellidoController =
      TextEditingController();
  final TextEditingController _destinatarioTelefonoController =
      TextEditingController();
  final TextEditingController _destinatarioEmailController =
      TextEditingController();
  final TextEditingController _destinatarioDireccionController =
      TextEditingController();

  String? _destinatarioTipoDoc;

  int _tipoEntrega = 1; // 0: Agencia, 1: Domicilio, 2: Plataforma
  dynamic _selectedAgencia; // Agencia seleccionada para entrega

  // NUEVAS VARIABLES Y CONTROLADORES PARA EL NUEVO DISEÑO
  bool _resguardo = false;
  final TextEditingController _valorDeclaradoController =
      TextEditingController();

  final TextEditingController _destinatarioContenidoController =
      TextEditingController();

  // Listas dinámicas para estados, municipios
  List<Map<String, dynamic>> _estados = [];
  List<Map<String, dynamic>> _municipios = [];
  Map<String, dynamic>? _selectedEstado;
  Map<String, dynamic>? _selectedMunicipio;

  // Campo manual para parroquia
  final TextEditingController _parroquiaController = TextEditingController();

  // Variables para búsqueda automática de usuarios
  bool _isSearchingUser = false;
  bool _userFound = false;
  bool _userVerified = false;
  String _userSearchMessage = '';
  Map<String, dynamic>? _foundUser;
  final Debouncer<String> _emailDebouncer = Debouncer<String>(
    const Duration(milliseconds: 500),
    initialValue: "",
    onChanged: (_) {},
  );

  @override
  void initState() {
    super.initState();
    _cargarDatosRemitente();
    _fetchEstados();

    // Configurar listener para búsqueda automática de usuarios
    _destinatarioEmailController.addListener(() {
      _emailDebouncer.value = _destinatarioEmailController.text;
    });
    _emailDebouncer.values.listen((email) {
      if (email.isNotEmpty && email.contains('@')) {
        _searchUserByEmail(email);
      } else {
        _clearUserSearch();
      }
    });
  }

  Future<void> _cargarDatosRemitente() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _remitenteNombre = prefs.getString('user_name') ?? '';
      _remitenteDoc = prefs.getString('documento') ?? '';
      _remitenteTelefono = prefs.getString('telefono') ?? '';
      _remitenteEmail = prefs.getString('user_email') ?? '';
      _remitenteCiudad = prefs.getString('ciudad') ?? '';
    });
  }

  Future<void> _fetchEstados() async {
    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final response = await http.get(Uri.parse('$apiUrl/api/estados'));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          _estados =
              data
                  .map<Map<String, dynamic>>(
                    (e) => {'id': e['id'], 'nombre': e['Nombre']},
                  )
                  .toList();
        });
      }
    } catch (e) {
      // Error fetching estados
    }
  }

  Future<void> _fetchMunicipios(int estadoId) async {
    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final response = await http.get(
        Uri.parse('$apiUrl/api/municipios?estado_id=$estadoId'),
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          _municipios =
              data
                  .map<Map<String, dynamic>>(
                    (e) => {'id': e['id'], 'nombre': e['Nombre']},
                  )
                  .toList();
        });
      }
    } catch (e) {
      // Error fetching municipios
    }
  }

  Future<void> _fetchAgencias(int estadoId) async {
    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final response = await http.get(
        Uri.parse('$apiUrl/api/agencias?estado_id=$estadoId'),
      );

      if (response.statusCode == 200) {
        // Agencias fetched successfully
      }
    } catch (e) {
      // Error fetching agencias
    }
  }

  Future<void> _searchUserByEmail(String email) async {
    if (email.isEmpty || !email.contains('@')) return;

    setState(() {
      _isSearchingUser = true;
      _userSearchMessage = 'Buscando usuario...';
    });

    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final response = await http.get(
        Uri.parse('$apiUrl/api/user/check?email=$email'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['existe'] == true) {
          setState(() {
            _userFound = true;
            _userVerified = data['email_verificado'] == true;
            _foundUser = data['usuario'];

            if (_userVerified) {
              _userSearchMessage = '✅ Usuario encontrado y verificado';
              // Auto-rellenar campos si el usuario está verificado
              _autoFillUserData(_foundUser!);
            } else {
              _userSearchMessage = '⚠️ Usuario encontrado pero no verificado';
            }
          });
        } else {
          setState(() {
            _userFound = false;
            _userVerified = false;
            _foundUser = null;
            _userSearchMessage = '📝 Usuario no registrado';
          });
        }
      } else {
        setState(() {
          _userFound = false;
          _userVerified = false;
          _foundUser = null;
          _userSearchMessage = 'Error al buscar usuario';
        });
      }
    } catch (e) {
      setState(() {
        _userFound = false;
        _userVerified = false;
        _foundUser = null;
        _userSearchMessage = 'Error de conexión';
      });
    } finally {
      setState(() {
        _isSearchingUser = false;
      });
    }
  }

  void _autoFillUserData(Map<String, dynamic> user) {
    _destinatarioNombreController.text = user['nombre'] ?? '';
    _destinatarioApellidoController.text = user['apellido'] ?? '';
    _destinatarioTelefonoController.text = user['telefono'] ?? '';

    // Extraer tipo de documento y número del campo documento
    String documento = user['documento'] ?? '';
    if (documento.contains('-')) {
      List<String> parts = documento.split('-');
      if (parts.length == 2) {
        setState(() {
          _destinatarioTipoDoc = parts[0];
        });
        _destinatarioDocController.text = parts[1];
      }
    }
  }

  void _clearUserSearch() {
    setState(() {
      _isSearchingUser = false;
      _userFound = false;
      _userVerified = false;
      _foundUser = null;
      _userSearchMessage = '';
    });
  }

  @override
  void dispose() {
    _emailDebouncer.cancel();
    _destinatarioDocController.dispose();
    _destinatarioNombreController.dispose();
    _destinatarioApellidoController.dispose();
    _destinatarioTelefonoController.dispose();
    _destinatarioEmailController.dispose();
    _destinatarioDireccionController.dispose();
    _destinatarioContenidoController.dispose();
    _valorDeclaradoController.dispose();
    _parroquiaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF413D60),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Volver',
        ),
        title: Row(
          children: [
            const Icon(Icons.add_shopping_cart, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            Text(
              'Nuevo Envío',
              style: TextStyle(
                color: Colors.white,
                fontSize: ResponsiveUtils.isMobile(context) ? 18 : 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: const Icon(
              Icons.help_outline,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: ResponsiveUtils.responsiveCenter(
        context: context,
        child: Container(
          color: Colors.white,
          child: Theme(
            data: ThemeData(
              colorScheme: ColorScheme.light(primary: const Color(0xFF413D60)),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: ResponsiveUtils.getResponsiveCardWidth(context),
              ),
              child: Stepper(
                currentStep: _currentStep,
                onStepContinue: () async {
                  if (_currentStep < 1) {
                    if (_formKey.currentState!.validate()) {
                      // Validar que se haya seleccionado una agencia si el tipo de entrega es agencia
                      if (_tipoEntrega == 0 && _selectedAgencia == null) {
                        AlertService.showError(
                          context,
                          message:
                              'Por favor selecciona una agencia para la entrega',
                          title: 'Agencia Requerida',
                        );
                        return;
                      }

                      // Validar ubicación solo si NO es entrega en agencia
                      if (_tipoEntrega != 0) {
                        if (_selectedEstado == null ||
                            _selectedMunicipio == null ||
                            _parroquiaController.text.isEmpty) {
                          AlertService.showError(
                            context,
                            message:
                                'Por favor completa la información de ubicación (estado, municipio y parroquia)',
                            title: 'Ubicación Requerida',
                          );
                          return;
                        }
                      }

                      setState(() => _currentStep += 1);
                    }
                  } else {
                    if (_formKey.currentState!.validate()) {
                      await _guardarDatosDestinatario();
                      await _enviarEnvioAlBackend();
                    }
                  }
                },
                onStepCancel: () {
                  if (_currentStep > 0) {
                    setState(() => _currentStep -= 1);
                  }
                },
                steps: [
                  Step(
                    title: const Text('Datos del Destinatario'),
                    content: _buildDestinatarioForm(),
                    isActive: _currentStep >= 0,
                  ),
                  Step(
                    title: const Text('Confirmación'),
                    content: _buildResumen(),
                    isActive: _currentStep >= 1,
                  ),
                ],
                controlsBuilder: (context, details) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child:
                        ResponsiveUtils.isMobile(context)
                            ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_currentStep != 0)
                                  ElevatedButton(
                                    onPressed: details.onStepCancel,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF413D60),
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(
                                        double.infinity,
                                        48,
                                      ),
                                    ),
                                    child: const Text('Atrás'),
                                  ),
                                if (_currentStep != 0)
                                  const SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: details.onStepContinue,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF413D60),
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(
                                      double.infinity,
                                      48,
                                    ),
                                  ),
                                  child: Text(
                                    _currentStep == 1
                                        ? 'Confirmar Envío'
                                        : 'Siguiente',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            )
                            : Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (_currentStep != 0)
                                  ElevatedButton(
                                    onPressed: details.onStepCancel,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(120, 48),
                                    ),
                                    child: const Text('Atrás'),
                                  ),
                                if (_currentStep != 0)
                                  const SizedBox(width: 15),
                                ElevatedButton(
                                  onPressed: details.onStepContinue,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF413D60),
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(150, 48),
                                  ),
                                  child: Text(
                                    _currentStep == 1
                                        ? 'Confirmar Envío'
                                        : 'Siguiente',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDestinatarioForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            bool isMobile = constraints.maxWidth < 500;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTipoEntrega(),
                const SizedBox(height: 16),
                Text(
                  'Datos Destinatario',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
                const SizedBox(height: 16),

                // Tipo de documento y cédula
                isMobile
                    ? Column(
                      children: [
                        _buildDropdownField(
                          value: _destinatarioTipoDoc,
                          hint: 'Tipo Documento*',
                          items: const ['V', 'E', 'J', 'P', 'G'],
                          onChanged:
                              (value) =>
                                  setState(() => _destinatarioTipoDoc = value),
                        ),
                        const SizedBox(height: 16),
                        _buildTextFormField(
                          controller: _destinatarioDocController,
                          label: 'Cédula / RIF*',
                          hint: 'Ej: 12345678',
                          validator:
                              (value) =>
                                  value!.isEmpty ? 'Campo requerido' : null,
                        ),
                      ],
                    )
                    : Row(
                      children: [
                        Expanded(
                          child: _buildDropdownField(
                            value: _destinatarioTipoDoc,
                            hint: 'Tipo Documento*',
                            items: const ['V', 'E', 'J', 'P', 'G'],
                            onChanged:
                                (value) => setState(
                                  () => _destinatarioTipoDoc = value,
                                ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextFormField(
                            controller: _destinatarioDocController,
                            label: 'Cédula / RIF*',
                            hint: 'Ej: 12345678',
                            validator:
                                (value) =>
                                    value!.isEmpty ? 'Campo requerido' : null,
                          ),
                        ),
                      ],
                    ),
                const SizedBox(height: 16),

                // Nombre y apellido
                isMobile
                    ? Column(
                      children: [
                        _buildTextFormField(
                          controller: _destinatarioNombreController,
                          label: 'Nombre*',
                          validator:
                              (value) =>
                                  value!.isEmpty ? 'Campo requerido' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildTextFormField(
                          controller: _destinatarioApellidoController,
                          label: 'Apellido',
                        ),
                      ],
                    )
                    : Row(
                      children: [
                        Expanded(
                          child: _buildTextFormField(
                            controller: _destinatarioNombreController,
                            label: 'Nombre*',
                            validator:
                                (value) =>
                                    value!.isEmpty ? 'Campo requerido' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextFormField(
                            controller: _destinatarioApellidoController,
                            label: 'Apellido',
                          ),
                        ),
                      ],
                    ),
                const SizedBox(height: 16),

                // Teléfono y email
                isMobile
                    ? Column(
                      children: [
                        _buildTextFormField(
                          controller: _destinatarioTelefonoController,
                          label: 'Teléfono*',
                          hint: 'Ej: 04245555555',
                          keyboardType: TextInputType.phone,
                          validator:
                              (value) =>
                                  value!.isEmpty ? 'Campo requerido' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildTextFormField(
                          controller: _destinatarioEmailController,
                          label: 'Correo',
                          hint: 'Ej: correo@gmail.com',
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ],
                    )
                    : Row(
                      children: [
                        Expanded(
                          child: _buildTextFormField(
                            controller: _destinatarioTelefonoController,
                            label: 'Teléfono*',
                            hint: 'Ej: 04245555555',
                            keyboardType: TextInputType.phone,
                            validator:
                                (value) =>
                                    value!.isEmpty ? 'Campo requerido' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildTextFormField(
                                controller: _destinatarioEmailController,
                                label: 'Correo',
                                hint: 'Ej: correo@gmail.com',
                                keyboardType: TextInputType.emailAddress,
                                suffixIcon:
                                    _isSearchingUser
                                        ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                        : _userFound
                                        ? Icon(
                                          _userVerified
                                              ? Icons.check_circle
                                              : Icons.warning,
                                          color:
                                              _userVerified
                                                  ? Colors.green
                                                  : Colors.orange,
                                        )
                                        : null,
                              ),
                              if (_userSearchMessage.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  _userSearchMessage,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        _userVerified
                                            ? Colors.green
                                            : _userFound
                                            ? Colors.orange
                                            : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                const SizedBox(height: 16),

                // Debug print
                // print('Tipo de entrega actual: $_tipoEntrega');

                // Selectores de ubicación (solo si NO es entrega en agencia)
                if (_tipoEntrega != 0) ...[
                  _buildLocationSelectors(),
                  const SizedBox(height: 16),
                ],

                // Dirección (solo si NO es entrega en agencia)
                if (_tipoEntrega != 0) ...[
                  _buildTextFormField(
                    controller: _destinatarioDireccionController,
                    label: 'Dirección*',
                    validator:
                        (value) => value!.isEmpty ? 'Campo requerido' : null,
                  ),
                  const SizedBox(height: 16),
                ],

                // Selector de agencia (solo si tipo de entrega es agencia)
                if (_tipoEntrega == 0) ...[
                  AgenciaSelector(
                    selectedAgencia: _selectedAgencia,
                    onAgenciaSelected: (agencia) {
                      setState(() {
                        _selectedAgencia = agencia;
                      });
                    },
                    label: 'Agencia de Entrega*',
                    hint: 'Buscar agencia por código, nombre o estado',
                    required: true,
                  ),
                  const SizedBox(height: 16),
                ],

                // Contenido y resguardo
                Row(
                  children: [
                    Expanded(
                      child: _buildTextFormField(
                        controller: _destinatarioContenidoController,
                        label: 'Declaración de Contenido*',
                        validator:
                            (value) =>
                                value!.isEmpty ? 'Campo requerido' : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      children: [
                        Checkbox(
                          value: _resguardo,
                          onChanged:
                              (val) =>
                                  setState(() => _resguardo = val ?? false),
                          activeColor: const Color(0xFF413D60),
                        ),
                        const Text('Resguardo'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Campo de valor declarado (solo si se selecciona resguardo)
                if (_resguardo)
                  Column(
                    children: [
                      _buildTextFormField(
                        controller: _valorDeclaradoController,
                        label: 'Valor Declarado (Bs.)*',
                        hint: 'Ingrese el valor del artículo a asegurar',
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (_resguardo && (value == null || value.isEmpty)) {
                            return 'El valor declarado es obligatorio para resguardo';
                          }
                          if (_resguardo && value != null && value.isNotEmpty) {
                            final numValue = double.tryParse(value);
                            if (numValue == null || numValue <= 0) {
                              return 'Ingrese un valor válido mayor a 0';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                const SizedBox(height: 4),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildResumen() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Remitente',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildResumenItem('Nombre:', _remitenteNombre),
          _buildResumenItem('Documento:', _remitenteDoc),
          _buildResumenItem('Ciudad:', _remitenteCiudad),
          _buildResumenItem('Teléfono:', _remitenteTelefono),
          _buildResumenItem('Email:', _remitenteEmail),

          const SizedBox(height: 20),
          Divider(height: 1, color: Colors.grey[400]),
          const SizedBox(height: 20),

          const Text(
            'Destinatario',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildResumenItem('Nombre:', _destinatarioNombreController.text),
          _buildResumenItem(
            'Documento:',
            '${_destinatarioTipoDoc ?? ''}-${_destinatarioDocController.text}',
          ),
          // Mostrar ubicación solo si NO es entrega en agencia
          if (_tipoEntrega != 0) ...[
            _buildResumenItem(
              'Ubicación:',
              [
                _selectedEstado?['nombre'],
                _selectedMunicipio?['nombre'],
                _parroquiaController.text.isNotEmpty
                    ? _parroquiaController.text
                    : null,
              ].where((e) => e != null).join(', '),
            ),
            _buildResumenItem(
              'Dirección:',
              _destinatarioDireccionController.text,
            ),
          ],
          _buildResumenItem('Teléfono:', _destinatarioTelefonoController.text),
          _buildResumenItem('Email:', _destinatarioEmailController.text),
          _buildResumenItem(
            'Tipo de Entrega:',
            _tipoEntrega == 0
                ? 'Entrega en Agencia'
                : _tipoEntrega == 1
                ? 'Entrega en Domicilio'
                : 'Entrega en Agencia Plataforma',
          ),
          // Mostrar información de la agencia seleccionada si aplica
          if (_tipoEntrega == 0 && _selectedAgencia != null) ...[
            _buildResumenItem(
              'Agencia Seleccionada:',
              _selectedAgencia['nombre'] ?? 'No especificada',
            ),
            if (_selectedAgencia['direccion'] != null)
              _buildResumenItem(
                'Dirección de Agencia:',
                _selectedAgencia['direccion'].toString(),
              ),
            if (_selectedAgencia['ciudad'] != null)
              _buildResumenItem(
                'Ciudad de Agencia:',
                _selectedAgencia['ciudad'].toString(),
              ),
          ],
          _buildResumenItem(
            'Contenido:',
            _destinatarioContenidoController.text,
          ),
          if (_resguardo) ...[
            _buildResumenItem('Resguardo:', 'Sí'),
            _buildResumenItem(
              'Valor Declarado:',
              '${_valorDeclaradoController.text} Bs.',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResumenItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black, fontSize: 16),
          children: [
            TextSpan(
              text: '$label ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value.isNotEmpty ? value : 'No especificado'),
          ],
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: suffixIcon,
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF413D60)),
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF413D60)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF413D60), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        labelStyle: TextStyle(color: Colors.grey[700]),
      ),
      style: const TextStyle(color: Color(0xFF413D60)),
      keyboardType: keyboardType,
      validator: validator,
      maxLines: maxLines,
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required String hint,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      menuMaxHeight: MediaQuery.of(context).size.height * 0.5,
      decoration: InputDecoration(
        labelText: hint,
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF413D60)),
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF413D60)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF413D60), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        labelStyle: TextStyle(color: Colors.grey[700]),
      ),
      dropdownColor: Colors.white,
      style: const TextStyle(color: Color(0xFF413D60)),
      items:
          items.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                overflow: TextOverflow.visible,
                softWrap: true,
              ),
            );
          }).toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? 'Campo requerido' : null,
    );
  }

  Widget _buildTipoEntrega() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tipo de entrega',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                // Si el ancho es menor a 500, apila en columna
                if (constraints.maxWidth < 500) {
                  return Column(
                    children: [
                      RadioListTile(
                        value: 0,
                        groupValue: _tipoEntrega,
                        onChanged: (val) {
                          setState(() {
                            _tipoEntrega = val as int;
                            // Limpiar campos de ubicación si se cambia a agencia
                            _selectedEstado = null;
                            _selectedMunicipio = null;
                            _parroquiaController.clear();
                            _destinatarioDireccionController.clear();
                            print(
                              'Cambiado a Entrega en Agencia: $_tipoEntrega',
                            );
                          });
                        },
                        title: const Text('Entrega en Agencia'),
                        activeColor: const Color(0xFF413D60),
                      ),
                      RadioListTile(
                        value: 1,
                        groupValue: _tipoEntrega,
                        onChanged: (val) {
                          setState(() {
                            _tipoEntrega = val as int;
                            // Limpiar agencia seleccionada si se cambia a domicilio
                            _selectedAgencia = null;
                            print(
                              'Cambiado a Entrega en Domicilio: $_tipoEntrega',
                            );
                          });
                        },
                        title: const Text('Entrega en Domicilio'),
                        activeColor: const Color(0xFF413D60),
                      ),
                    ],
                  );
                } else {
                  return Row(
                    children: [
                      Flexible(
                        child: RadioListTile(
                          value: 0,
                          groupValue: _tipoEntrega,
                          onChanged: (val) {
                            setState(() {
                              _tipoEntrega = val as int;
                              // Limpiar campos de ubicación si se cambia a agencia
                              _selectedEstado = null;
                              _selectedMunicipio = null;
                              _parroquiaController.clear();
                              _destinatarioDireccionController.clear();
                              print(
                                'Cambiado a Entrega en Agencia: $_tipoEntrega',
                              );
                            });
                          },
                          title: const Text('Entrega en Agencia'),
                          activeColor: const Color(0xFF413D60),
                        ),
                      ),
                      Flexible(
                        child: RadioListTile(
                          value: 1,
                          groupValue: _tipoEntrega,
                          onChanged: (val) {
                            setState(() {
                              _tipoEntrega = val as int;
                              // Limpiar agencia seleccionada si se cambia a domicilio
                              _selectedAgencia = null;
                              print(
                                'Cambiado a Entrega en Domicilio: $_tipoEntrega',
                              );
                            });
                          },
                          title: const Text('Entrega en Domicilio'),
                          activeColor: const Color(0xFF413D60),
                        ),
                      ),
                      Flexible(
                        child: RadioListTile(
                          value: 2,
                          groupValue: _tipoEntrega,
                          onChanged: (val) {
                            setState(() {
                              _tipoEntrega = val as int;
                              // Limpiar agencia seleccionada si se cambia a plataforma
                              _selectedAgencia = null;
                            });
                          },
                          title: const Text('Entrega en Agencia Plataforma'),
                          activeColor: const Color(0xFF413D60),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationSelectors() {
    return Column(
      children: [
        InkWell(
          onTap: () => _showLocationSelector('estado'),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF413D60)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedEstado?['nombre'] ?? 'Seleccionar Estado*',
                  style: TextStyle(
                    color:
                        _selectedEstado != null
                            ? const Color(0xFF413D60)
                            : Colors.grey[700],
                    fontSize: 16,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Color(0xFF413D60),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        if (_selectedEstado != null)
          InkWell(
            onTap: () => _showLocationSelector('municipio'),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF413D60)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedMunicipio?['nombre'] ?? 'Seleccionar Municipio*',
                    style: TextStyle(
                      color:
                          _selectedMunicipio != null
                              ? const Color(0xFF413D60)
                              : Colors.grey[700],
                      fontSize: 16,
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Color(0xFF413D60),
                  ),
                ],
              ),
            ),
          ),
        if (_selectedMunicipio != null) ...[
          const SizedBox(height: 15),
          _buildTextFormField(
            controller: _parroquiaController,
            label: 'Parroquia*',
            hint: 'Escriba la parroquia',
            validator:
                (value) => value?.isEmpty ?? true ? 'Campo requerido' : null,
          ),
        ],
      ],
    );
  }

  void _showLocationSelector(String type) {
    List<Map<String, dynamic>> items = [];
    String title = '';

    switch (type) {
      case 'estado':
        items = _estados;
        title = 'Seleccionar Estado';
        break;
      case 'municipio':
        items = _municipios;
        title = 'Seleccionar Municipio';
        break;
    }

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder:
            (context, animation, secondaryAnimation) => LocationSelectorScreen(
              title: title,
              items: items,
              selectedValue:
                  type == 'estado' ? _selectedEstado : _selectedMunicipio,
              onSelect: (value) {
                setState(() {
                  switch (type) {
                    case 'estado':
                      _selectedEstado = value;
                      _selectedMunicipio = null;
                      _municipios = [];
                      _parroquiaController.clear();
                      _selectedAgencia = null;
                      _fetchMunicipios(value['id']);
                      _fetchAgencias(value['id']);
                      break;
                    case 'municipio':
                      _selectedMunicipio = value;
                      _parroquiaController.clear();
                      break;
                  }
                });
                Navigator.pop(context);
              },
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);
          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    );
  }

  void _mostrarConfirmacion(BuildContext context) {
    AlertService.showAlert(
      context,
      type: AlertType.success,
      title: 'Envío Registrado',
      message:
          'El envío ha sido registrado exitosamente. Se ha enviado un correo de confirmación al remitente.',
      actions: [
        AlertAction(
          text: 'Aceptar',
          onPressed: () {
            AlertService.hideCurrentAlert();
            Navigator.pop(context); // Regresa a la pantalla anterior
          },
          isDestructive: true,
        ),
      ],
    );
  }

  Future<void> _guardarDatosDestinatario() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('destinatario_tipo_doc', _destinatarioTipoDoc ?? '');
    await prefs.setString('destinatario_doc', _destinatarioDocController.text);
    await prefs.setString(
      'destinatario_nombre',
      _destinatarioNombreController.text,
    );
    await prefs.setString(
      'destinatario_apellido',
      _destinatarioApellidoController.text,
    );
    await prefs.setString(
      'destinatario_estado',
      _selectedEstado?['nombre'] ?? '',
    );
    await prefs.setString(
      'destinatario_municipio',
      _selectedMunicipio?['nombre'] ?? '',
    );
    await prefs.setString('destinatario_ciudad', '');
    await prefs.setString(
      'destinatario_telefono',
      _destinatarioTelefonoController.text,
    );
    await prefs.setString(
      'destinatario_email',
      _destinatarioEmailController.text,
    );
    await prefs.setString(
      'destinatario_direccion',
      _destinatarioDireccionController.text,
    );
  }

  Future<void> _enviarEnvioAlBackend() async {
    // Validar que se haya seleccionado una agencia si el tipo de entrega es agencia
    if (_tipoEntrega == 0 && _selectedAgencia == null) {
      AlertService.showError(
        context,
        message: 'Por favor selecciona una agencia para la entrega',
        title: 'Agencia Requerida',
      );
      return;
    }

    final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
    final envioData = {
      "remitente_nombre": _remitenteNombre,
      "remitente_doc": _remitenteDoc,
      "remitente_telefono": _remitenteTelefono,
      "remitente_email": _remitenteEmail,
      "remitente_ciudad": _remitenteCiudad,
      "destinatario_tipo_doc": _destinatarioTipoDoc,
      "destinatario_doc": _destinatarioDocController.text,
      "destinatario_nombre": _destinatarioNombreController.text,
      "destinatario_apellido": _destinatarioApellidoController.text,
      "destinatario_telefono": _destinatarioTelefonoController.text,
      "destinatario_email": _destinatarioEmailController.text,
      "tipo_entrega": _tipoEntrega,
      "resguardo": _resguardo,
      "contenido": _destinatarioContenidoController.text,
      if (_resguardo) "valor_declarado": _valorDeclaradoController.text,

      // Información de ubicación (solo si NO es entrega en agencia)
      if (_tipoEntrega != 0) ...{
        "destinatario_direccion": _destinatarioDireccionController.text,
        "destinatario_estado": _selectedEstado?['nombre'],
        "destinatario_municipio": _selectedMunicipio?['nombre'],
        "destinatario_parroquia": _parroquiaController.text,
        "destinatario_parroquia_id": 8, // ID fijo como solicitaste
      },

      // Información de la agencia seleccionada (si es entrega en agencia)
      if (_tipoEntrega == 0 && _selectedAgencia != null) ...{
        "agencia_entrega_id": _selectedAgencia['id'],
        "agencia_entrega_nombre": _selectedAgencia['nombre'],
        "agencia_entrega_direccion": _selectedAgencia['direccion'],
        "agencia_entrega_codigo": _selectedAgencia['codigo'],
        // Para entrega en agencia, usar los datos de la agencia como ubicación
        "destinatario_direccion": _selectedAgencia['direccion'],
        "destinatario_estado": "",
        "destinatario_municipio": "",
        "destinatario_parroquia": "",
      },
    };

    final response = await http.post(
      Uri.parse('$apiUrl/api/envios'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(envioData),
    );

    if (response.statusCode == 201) {
      _mostrarConfirmacion(context);
    } else {
      String errorMessage = 'Error al registrar el envío';
      try {
        final errorData = jsonDecode(response.body);
        errorMessage = errorData['error'] ?? errorMessage;
        if (errorData['details'] != null) {
          errorMessage += '\nDetalles: ${errorData['details']}';
        }
      } catch (e) {
        errorMessage += '\nStatus: ${response.statusCode}';
      }

      AlertService.showError(
        context,
        message: errorMessage,
        title: 'Error al Registrar Envío',
      );
    }
  }
}

class LocationSelectorScreen extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> items;
  final Map<String, dynamic>? selectedValue;
  final Function(Map<String, dynamic>) onSelect;

  const LocationSelectorScreen({
    Key? key,
    required this.title,
    required this.items,
    required this.selectedValue,
    required this.onSelect,
  }) : super(key: key);

  @override
  State<LocationSelectorScreen> createState() => _LocationSelectorScreenState();
}

class _LocationSelectorScreenState extends State<LocationSelectorScreen> {
  late List<Map<String, dynamic>> filteredItems;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    filteredItems = List.from(widget.items);
  }

  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredItems = List.from(widget.items);
      } else {
        filteredItems =
            widget.items
                .where(
                  (item) => item['nombre'].toLowerCase().contains(
                    query.toLowerCase(),
                  ),
                )
                .toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF413D60),
      appBar: AppBar(
        backgroundColor: const Color(0xFF413D60),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.pop(context);
          },
          tooltip: 'Volver',
        ),
        title: Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              widget.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: const Icon(Icons.search, color: Colors.white, size: 20),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _filterItems,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Buscar...',
                  hintStyle: const TextStyle(color: Colors.white70),
                  prefixIcon: const Icon(Icons.search, color: Colors.white),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.white),
                  ),
                ),
              ),
            ),
            Flexible(
              child: NotificationListener<OverscrollIndicatorNotification>(
                onNotification: (overscroll) {
                  overscroll.disallowIndicator();
                  return true;
                },
                child: ListView.builder(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.only(
                    bottom: 16,
                    left: 16,
                    right: 16,
                  ),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    final isSelected =
                        widget.selectedValue?['id'] == item['id'];

                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.white24,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        title: Text(
                          item['nombre'],
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight:
                                isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                          ),
                        ),
                        leading: Icon(
                          isSelected
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: Colors.white,
                        ),
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          widget.onSelect(item);
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
