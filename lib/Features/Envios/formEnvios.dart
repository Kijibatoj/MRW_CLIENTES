import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  // NUEVAS VARIABLES Y CONTROLADORES PARA EL NUEVO DISEÑO
  bool? _resguardo = false;
  String? _destinatarioAgencia;
  String? _destinatarioPoblacion;
  String? _destinatarioParroquia;
  String? _destinatarioTipoCupon;
  final TextEditingController _destinatarioContenidoController =
      TextEditingController();
  final TextEditingController _destinatarioPesoController =
      TextEditingController();
  final TextEditingController _destinatarioMedidaController =
      TextEditingController();
  final TextEditingController _destinatarioNroCuponesController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarDatosRemitente();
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

  @override
  void dispose() {
    _destinatarioDocController.dispose();
    _destinatarioNombreController.dispose();
    _destinatarioApellidoController.dispose();
    _destinatarioTelefonoController.dispose();
    _destinatarioEmailController.dispose();
    _destinatarioDireccionController.dispose();
    // NUEVOS CONTROLADORES
    _destinatarioContenidoController.dispose();
    _destinatarioPesoController.dispose();
    _destinatarioMedidaController.dispose();
    _destinatarioNroCuponesController.dispose();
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
      backgroundColor: Colors.white, // Fondo blanco para toda la pantalla
      body: Container(
        color: Colors.white, // Asegura fondo blanco en todo el body
        child: Theme(
          data: ThemeData(
            colorScheme: ColorScheme.light(primary: const Color(0xFF413D60)),
          ),
          child: Stepper(
            currentStep: _currentStep,
            onStepContinue: () async {
              if (_currentStep < 1) {
                if (_formKey.currentState!.validate()) {
                  setState(() => _currentStep += 1);
                }
              } else {
                if (_formKey.currentState!.validate()) {
                  await _guardarDatosDestinatario();
                  _mostrarConfirmacion(context);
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
                child: Row(
                  children: [
                    if (_currentStep != 0)
                      ElevatedButton(
                        onPressed: details.onStepCancel,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF413D60),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Atrás'),
                      ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: details.onStepContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF413D60),
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        _currentStep == 1 ? 'Confirmar Envío' : 'Siguiente',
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
    );
  }

  Widget _buildDestinatarioForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: LayoutBuilder(
          builder: (context, constraints) {
            double width = constraints.maxWidth;
            bool isMobile = width < 500;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTipoEntrega(),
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
                              (value) =>
                                  setState(() => _destinatarioTipoDoc = value),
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
                        Expanded(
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
                        SizedBox(width: 10),
                        Expanded(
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
                        SizedBox(width: 10),
                        Expanded(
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
                        _buildDropdownField(
                          value: _destinatarioAgencia,
                          hint: 'Agencia',
                          items: ['--Seleccionar--'],
                          onChanged:
                              (value) =>
                                  setState(() => _destinatarioAgencia = value),
                        ),
                        SizedBox(height: 10),
                        _buildDropdownField(
                          value: _destinatarioEstado,
                          hint: 'Estado',
                          items: [
                            '--Seleccionar--',
                            'Distrito Capital',
                            'Carabobo',
                            'Zulia',
                            'Lara',
                          ],
                          onChanged:
                              (value) =>
                                  setState(() => _destinatarioEstado = value),
                        ),
                        SizedBox(height: 10),
                        _buildDropdownField(
                          value: _destinatarioPoblacion,
                          hint: 'Población',
                          items: ['--Seleccionar--'],
                          onChanged:
                              (value) => setState(
                                () => _destinatarioPoblacion = value,
                              ),
                        ),
                      ],
                    )
                    : Row(
                      children: [
                        Expanded(
                          child: _buildDropdownField(
                            value: _destinatarioAgencia,
                            hint: 'Agencia',
                            items: ['--Seleccionar--'],
                            onChanged:
                                (value) => setState(
                                  () => _destinatarioAgencia = value,
                                ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _buildDropdownField(
                            value: _destinatarioEstado,
                            hint: 'Estado',
                            items: [
                              '--Seleccionar--',
                              'Distrito Capital',
                              'Carabobo',
                              'Zulia',
                              'Lara',
                            ],
                            onChanged:
                                (value) =>
                                    setState(() => _destinatarioEstado = value),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _buildDropdownField(
                            value: _destinatarioPoblacion,
                            hint: 'Población',
                            items: ['--Seleccionar--'],
                            onChanged:
                                (value) => setState(
                                  () => _destinatarioPoblacion = value,
                                ),
                          ),
                        ),
                      ],
                    ),
                SizedBox(height: 15),
                isMobile
                    ? Column(
                      children: [
                        _buildDropdownField(
                          value: _destinatarioMunicipio,
                          hint: 'Municipio',
                          items: [
                            '--Seleccionar--',
                            'Libertador',
                            'Guacara',
                            'Maracaibo',
                            'Iribarren',
                          ],
                          onChanged:
                              (value) => setState(
                                () => _destinatarioMunicipio = value,
                              ),
                        ),
                        SizedBox(height: 10),
                        _buildDropdownField(
                          value: _destinatarioParroquia,
                          hint: 'Parroquia',
                          items: ['--Seleccionar--'],
                          onChanged:
                              (value) => setState(
                                () => _destinatarioParroquia = value,
                              ),
                        ),
                        SizedBox(height: 10),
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
                        Expanded(
                          child: _buildDropdownField(
                            value: _destinatarioMunicipio,
                            hint: 'Municipio',
                            items: [
                              '--Seleccionar--',
                              'Libertador',
                              'Guacara',
                              'Maracaibo',
                              'Iribarren',
                            ],
                            onChanged:
                                (value) => setState(
                                  () => _destinatarioMunicipio = value,
                                ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _buildDropdownField(
                            value: _destinatarioParroquia,
                            hint: 'Parroquia',
                            items: ['--Seleccionar--'],
                            onChanged:
                                (value) => setState(
                                  () => _destinatarioParroquia = value,
                                ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _buildTextFormField(
                            controller: _destinatarioContenidoController,
                            label: 'Contenido*',
                            validator:
                                (value) =>
                                    value!.isEmpty ? 'Campo requerido' : null,
                          ),
                        ),
                      ],
                    ),
                SizedBox(height: 15),
                _buildDropdownField(
                  value: _destinatarioTipoCupon,
                  hint: 'Seleccionar tipo de cupón',
                  items: ['--Seleccionar--', 'Tipo A'],
                  onChanged:
                      (value) => setState(() => _destinatarioTipoCupon = value),
                ),
                SizedBox(height: 15),
                isMobile
                    ? Column(
                      children: [
                        _buildTextFormField(
                          controller: _destinatarioPesoController,
                          label: 'Peso (gs)*',
                          keyboardType: TextInputType.number,
                          validator:
                              (value) =>
                                  value!.isEmpty ? 'Campo requerido' : null,
                        ),
                        SizedBox(height: 10),
                        _buildTextFormField(
                          controller: _destinatarioMedidaController,
                          label: 'Medida (cms)*',
                          keyboardType: TextInputType.number,
                          validator:
                              (value) =>
                                  value!.isEmpty ? 'Campo requerido' : null,
                        ),
                      ],
                    )
                    : Row(
                      children: [
                        Expanded(
                          child: _buildTextFormField(
                            controller: _destinatarioPesoController,
                            label: 'Peso (gs)*',
                            keyboardType: TextInputType.number,
                            validator:
                                (value) =>
                                    value!.isEmpty ? 'Campo requerido' : null,
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _buildTextFormField(
                            controller: _destinatarioMedidaController,
                            label: 'Medida (cms)*',
                            keyboardType: TextInputType.number,
                            validator:
                                (value) =>
                                    value!.isEmpty ? 'Campo requerido' : null,
                          ),
                        ),
                      ],
                    ),
                SizedBox(height: 15),
                _buildTextFormField(
                  controller: _destinatarioNroCuponesController,
                  label: 'Nro. Cupones*',
                  keyboardType: TextInputType.number,
                  validator:
                      (value) => value!.isEmpty ? 'Campo requerido' : null,
                ),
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
          Text(
            'Remitente',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          _buildResumenItem('Nombre:', _remitenteNombre),
          _buildResumenItem('Documento:', _remitenteDoc),
          _buildResumenItem('Ciudad:', _remitenteCiudad),
          _buildResumenItem('Teléfono:', _remitenteTelefono),

          SizedBox(height: 20),
          Divider(height: 1, color: Colors.grey[400]),
          SizedBox(height: 20),

          Text(
            'Destinatario',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          _buildResumenItem(
            'Nombre:',
            '${_destinatarioNombreController.text} ${_destinatarioApellidoController.text}',
          ),
          _buildResumenItem(
            'Documento:',
            '${_destinatarioTipoDoc}-${_destinatarioDocController.text}',
          ),
          _buildResumenItem(
            'Ubicación:',
            '${_destinatarioEstado}, ${_destinatarioMunicipio}, ${_destinatarioCiudad}',
          ),
          _buildResumenItem(
            'Dirección:',
            _destinatarioDireccionController.text,
          ),
          _buildResumenItem('Teléfono:', _destinatarioTelefonoController.text),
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
            return DropdownMenuItem<String>(value: value, child: Text(value));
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
                        onChanged:
                            (val) => setState(() => _tipoEntrega = val as int),
                        title: Text('Entrega en Agencia'),
                      ),
                      RadioListTile(
                        value: 1,
                        groupValue: _tipoEntrega,
                        onChanged:
                            (val) => setState(() => _tipoEntrega = val as int),
                        title: Text('Entrega en Domicilio'),
                      ),
                    ],
                  );
                } else {
                  return Row(
                    children: [
                      Expanded(
                        child: RadioListTile(
                          value: 0,
                          groupValue: _tipoEntrega,
                          onChanged:
                              (val) =>
                                  setState(() => _tipoEntrega = val as int),
                          title: Text('Entrega en Agencia'),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile(
                          value: 1,
                          groupValue: _tipoEntrega,
                          onChanged:
                              (val) =>
                                  setState(() => _tipoEntrega = val as int),
                          title: Text('Entrega en Domicilio'),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile(
                          value: 2,
                          groupValue: _tipoEntrega,
                          onChanged:
                              (val) =>
                                  setState(() => _tipoEntrega = val as int),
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
}
