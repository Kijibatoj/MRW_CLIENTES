import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../core/utils/responsive_utils.dart';
import '../Agencias/agencia_selector.dart';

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
  String? _destinatarioEstado;
  String? _destinatarioMunicipio;
  String? _destinatarioCiudad;

  int _tipoEntrega = 0; // 0: Agencia, 1: Domicilio, 2: Plataforma
  dynamic _selectedAgencia; // Agencia seleccionada para entrega

  // NUEVAS VARIABLES Y CONTROLADORES PARA EL NUEVO DISEÑO
  bool? _resguardo = false;

  final TextEditingController _destinatarioContenidoController =
      TextEditingController();
  final TextEditingController _destinatarioPesoController =
      TextEditingController();
  final TextEditingController _destinatarioMedidaController =
      TextEditingController();
  final TextEditingController _destinatarioNroCuponesController =
      TextEditingController();

  // Listas dinámicas para estados, municipios
  List<Map<String, dynamic>> _estados = [];
  List<Map<String, dynamic>> _municipios = [];
  Map<String, dynamic>? _selectedEstado;
  Map<String, dynamic>? _selectedMunicipio;

  // Campo manual para parroquia
  final TextEditingController _parroquiaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarDatosRemitente();
    _fetchEstados();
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

      print('Estados Response Status: ${response.statusCode}');
      print('Estados Response Body: ${response.body}');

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
        print('Estados cargados: $_estados');
      } else {
        print('Error fetching estados: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception fetching estados: $e');
    }
  }

  Future<void> _fetchMunicipios(int estadoId) async {
    try {
      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final response = await http.get(
        Uri.parse('$apiUrl/api/municipios?estado_id=$estadoId'),
      );

      print('Municipios Response Status: ${response.statusCode}');
      print('Municipios Response Body: ${response.body}');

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
        print('Municipios cargados para estado $estadoId: $_municipios');
      } else {
        print('Error fetching municipios: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception fetching municipios: $e');
    }
  }

  @override
  void dispose() {
    _destinatarioDocController.dispose();
    _destinatarioNombreController.dispose();
    _destinatarioApellidoController.dispose();
    _destinatarioTelefonoController.dispose();
    _destinatarioEmailController.dispose();
    _destinatarioDireccionController.dispose();
    _destinatarioContenidoController.dispose();
    _destinatarioPesoController.dispose();
    _destinatarioMedidaController.dispose();
    _destinatarioNroCuponesController.dispose();
    _parroquiaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Envío', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF413D60),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: Colors.white,
      body: NotificationListener<ScrollNotification>(
        onNotification: (scrollNotification) {
          // Prevenir rebuilds innecesarios que pueden causar errores de ParentDataWidget
          return true;
        },
        child: ResponsiveUtils.responsiveCenter(
          context: context,
          child: Container(
            color: Colors.white,
            child: Theme(
              data: ThemeData(
                colorScheme: ColorScheme.light(
                  primary: const Color(0xFF413D60),
                ),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveUtils.getResponsiveCardWidth(context),
                ),
                child: Builder(
                  builder: (context) {
                    return Stepper(
                      currentStep: _currentStep,
                      onStepContinue: () async {
                        if (_currentStep < 1) {
                          if (_formKey.currentState!.validate()) {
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
                          title: Text('Datos del Destinatario'),
                          content: _buildDestinatarioForm(),
                          isActive: _currentStep >= 0,
                        ),
                        Step(
                          title: Text('Confirmación'),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (_currentStep != 0)
                                        ElevatedButton(
                                          onPressed: details.onStepCancel,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF413D60,
                                            ),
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
                                          backgroundColor: const Color(
                                            0xFF413D60,
                                          ),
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
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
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
                                          backgroundColor: const Color(
                                            0xFF413D60,
                                          ),
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(150, 48),
                                        ),
                                        child: Text(
                                          _currentStep == 1
                                              ? 'Confirmar Envío'
                                              : 'Siguiente',
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                        );
                      },
                    );
                  },
                ),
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
            double width = constraints.maxWidth;
            bool isMobile = width < 500;
            return RepaintBoundary(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTipoEntrega(),
                  // Selector de agencia si el tipo de entrega es agencia
                  if (_tipoEntrega == 0) ...[
                    SizedBox(height: 16),
                    AgenciaSelector(
                      selectedAgencia: _selectedAgencia,
                      onAgenciaSelected: (agencia) {
                        setState(() {
                          _selectedAgencia = agencia;
                        });
                      },
                      label: 'Agencia de Entrega',
                      hint: 'Seleccionar agencia donde se entregará el paquete',
                      required: true,
                    ),
                  ],
                  SizedBox(height: 10),
                  Text(
                    'Datos Destinatario',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red[700],
                    ),
                  ),
                  SizedBox(height: 10),
                  isMobile
                      ? Column(
                        children: [
                          _buildDropdownField(
                            value: _destinatarioTipoDoc,
                            hint: 'Tipo Documento*',
                            items: ['V', 'E', 'J', 'P'],
                            onChanged:
                                (value) => setState(
                                  () => _destinatarioTipoDoc = value,
                                ),
                          ),
                          SizedBox(height: 10),
                          _buildTextFormField(
                            controller: _destinatarioDocController,
                            label: 'Cédula / RIF*',
                            hint: 'Ej: 12345678',
                            validator:
                                (value) =>
                                    value!.isEmpty ? 'Campo requerido' : null,
                          ),
                          SizedBox(height: 10),
                          _buildTextFormField(
                            controller: _destinatarioNombreController,
                            label: 'Nombre*',
                            validator:
                                (value) =>
                                    value!.isEmpty ? 'Campo requerido' : null,
                          ),
                        ],
                      )
                      : Row(
                        children: [
                          Flexible(
                            child: _buildDropdownField(
                              value: _destinatarioTipoDoc,
                              hint: 'Tipo Documento*',
                              items: ['V', 'E', 'J', 'P'],
                              onChanged:
                                  (value) => setState(
                                    () => _destinatarioTipoDoc = value,
                                  ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Flexible(
                            child: _buildTextFormField(
                              controller: _destinatarioDocController,
                              label: 'Cédula / RIF*',
                              hint: 'Ej: 12345678',
                              validator:
                                  (value) =>
                                      value!.isEmpty ? 'Campo requerido' : null,
                            ),
                          ),
                          SizedBox(width: 10),
                          Flexible(
                            child: _buildTextFormField(
                              controller: _destinatarioNombreController,
                              label: 'Nombre*',
                              validator:
                                  (value) =>
                                      value!.isEmpty ? 'Campo requerido' : null,
                            ),
                          ),
                        ],
                      ),
                  SizedBox(height: 15),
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
                          SizedBox(height: 10),
                          _buildTextFormField(
                            controller: _destinatarioEmailController,
                            label: 'Correo',
                            hint: 'Ej: correo@gmail.com',
                            keyboardType: TextInputType.emailAddress,
                          ),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              Checkbox(
                                value: _resguardo ?? false,
                                onChanged:
                                    (val) => setState(() => _resguardo = val),
                              ),
                              Text('Resguardo'),
                            ],
                          ),
                        ],
                      )
                      : Row(
                        children: [
                          Flexible(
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
                          SizedBox(width: 10),
                          Flexible(
                            child: _buildTextFormField(
                              controller: _destinatarioEmailController,
                              label: 'Correo',
                              hint: 'Ej: correo@gmail.com',
                              keyboardType: TextInputType.emailAddress,
                            ),
                          ),
                          SizedBox(width: 10),
                          Column(
                            children: [
                              Checkbox(
                                value: _resguardo ?? false,
                                onChanged:
                                    (val) => setState(() => _resguardo = val),
                              ),
                              Text('Resguardo'),
                            ],
                          ),
                        ],
                      ),
                  SizedBox(height: 15),
                  isMobile
                      ? Column(
                        children: [
                          _buildLocationSelectors(),
                          SizedBox(height: 10),
                          _buildTextFormField(
                            controller: _destinatarioDireccionController,
                            label: 'Dirección*',
                            validator:
                                (value) =>
                                    value!.isEmpty ? 'Campo requerido' : null,
                          ),
                        ],
                      )
                      : Row(
                        children: [
                          Flexible(child: _buildLocationSelectors()),
                          SizedBox(width: 10),
                          Flexible(
                            flex: 2,
                            child: _buildTextFormField(
                              controller: _destinatarioDireccionController,
                              label: 'Dirección*',
                              validator:
                                  (value) =>
                                      value!.isEmpty ? 'Campo requerido' : null,
                            ),
                          ),
                        ],
                      ),
                  SizedBox(height: 15),
                  isMobile
                      ? Column(
                        children: [
                          _buildTextFormField(
                            controller: _destinatarioContenidoController,
                            label: 'Contenido*',
                            validator:
                                (value) =>
                                    value!.isEmpty ? 'Campo requerido' : null,
                          ),
                        ],
                      )
                      : Row(
                        children: [
                          Flexible(
                            child: _buildTextFormField(
                              controller: _destinatarioContenidoController,
                              label: 'Declaracion de Contenido*',
                              validator:
                                  (value) =>
                                      value!.isEmpty ? 'Campo requerido' : null,
                            ),
                          ),
                        ],
                      ),
                  SizedBox(height: 15),
                ],
              ),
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
          Text(
            'Remitente',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          _buildResumenItem('Nombre:', _remitenteNombre),
          _buildResumenItem('Documento:', _remitenteDoc),
          _buildResumenItem('Ciudad:', _remitenteCiudad),
          _buildResumenItem('Teléfono:', _remitenteTelefono),
          _buildResumenItem('Email:', _remitenteEmail),

          SizedBox(height: 20),
          Divider(height: 1, color: Colors.grey[400]),
          SizedBox(height: 20),

          Text(
            'Destinatario',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          _buildResumenItem('Nombre:', _destinatarioNombreController.text),
          _buildResumenItem(
            'Documento:',
            '${_destinatarioTipoDoc ?? ''}-${_destinatarioDocController.text}',
          ),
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
          if (_resguardo == true) _buildResumenItem('Resguardo:', 'Sí'),
        ],
      ),
    );
  }

  Widget _buildResumenItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: RichText(
        text: TextSpan(
          style: TextStyle(color: Colors.black, fontSize: 16),
          children: [
            TextSpan(
              text: '$label ',
              style: TextStyle(fontWeight: FontWeight.bold),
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
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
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
      margin: EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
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
                            // No limpiar agencia si se selecciona entrega en agencia
                          });
                        },
                        title: Text('Entrega en Agencia'),
                      ),
                      RadioListTile(
                        value: 1,
                        groupValue: _tipoEntrega,
                        onChanged: (val) {
                          setState(() {
                            _tipoEntrega = val as int;
                            // Limpiar agencia seleccionada si se cambia a domicilio
                            _selectedAgencia = null;
                          });
                        },
                        title: Text('Entrega en Domicilio'),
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
                              // No limpiar agencia si se selecciona entrega en agencia
                            });
                          },
                          title: Text('Entrega en Agencia'),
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
                            });
                          },
                          title: Text('Entrega en Domicilio'),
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
                          title: Text('Entrega en Agencia Plataforma'),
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
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 15),
            decoration: BoxDecoration(
              border: Border.all(color: Color(0xFF413D60)),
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
                            ? Color(0xFF413D60)
                            : Colors.grey[700],
                    fontSize: 16,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Color(0xFF413D60),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 15),
        if (_selectedEstado != null)
          InkWell(
            onTap: () => _showLocationSelector('municipio'),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 15),
              decoration: BoxDecoration(
                border: Border.all(color: Color(0xFF413D60)),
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
                              ? Color(0xFF413D60)
                              : Colors.grey[700],
                      fontSize: 16,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Color(0xFF413D60),
                  ),
                ],
              ),
            ),
          ),
        if (_selectedMunicipio != null) ...[
          SizedBox(height: 15),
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
                      if (value != null) _fetchMunicipios(value['id']);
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
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'Envío Registrado',
              style: TextStyle(color: Color(0xFF413D60)),
            ),
            content: const Text(
              'El envío ha sido registrado exitosamente. Se ha enviado un correo de confirmación al remitente.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Cierra el diálogo
                  Navigator.pop(context); // Regresa a la pantalla anterior
                },
                child: const Text(
                  'Aceptar',
                  style: TextStyle(color: Color(0xFF413D60)),
                ),
              ),
            ],
          ),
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
    await prefs.setString('destinatario_estado', _destinatarioEstado ?? '');
    await prefs.setString(
      'destinatario_municipio',
      _destinatarioMunicipio ?? '',
    );
    await prefs.setString('destinatario_ciudad', _destinatarioCiudad ?? '');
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona una agencia para la entrega'),
          backgroundColor: Colors.red,
        ),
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
      "destinatario_direccion": _destinatarioDireccionController.text,
      "destinatario_estado": _selectedEstado?['nombre'],
      "destinatario_municipio": _selectedMunicipio?['nombre'],
      "destinatario_parroquia": _parroquiaController.text,
      "destinatario_parroquia_id": 8, // ID fijo como solicitaste
      "tipo_entrega": _tipoEntrega,
      "resguardo": _resguardo,
      "contenido": _destinatarioContenidoController.text,
      // Información de la agencia seleccionada (si aplica)
      if (_tipoEntrega == 0 && _selectedAgencia != null) ...{
        "agencia_entrega_id": _selectedAgencia['id'],
        "agencia_entrega_nombre": _selectedAgencia['nombre'],
        "agencia_entrega_direccion": _selectedAgencia['direccion'],
        "agencia_entrega_codigo": _selectedAgencia['codigo'],
      },
    };

    print('Enviando datos al backend:');
    print('URL: $apiUrl/api/envios');
    print('Data: ${jsonEncode(envioData)}');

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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), duration: Duration(seconds: 5)),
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
        title: Text(widget.title, style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF413D60),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.pop(context);
          },
        ),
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
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Buscar...',
                  hintStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.search, color: Colors.white),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.white),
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
