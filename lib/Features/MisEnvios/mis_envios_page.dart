import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../core/utils/responsive_utils.dart';
import '../../core/utils/auth_utils.dart';
import '../../core/utils/alert_service.dart';

class MisEnviosPage extends StatefulWidget {
  const MisEnviosPage({Key? key}) : super(key: key);

  @override
  State<MisEnviosPage> createState() => _MisEnviosPageState();
}

class _Envio {
  final String codigoGuia;
  final String destinatario;
  final DateTime fechaEnvio;
  final String estado;
  final String qrData;

  _Envio({
    required this.codigoGuia,
    required this.destinatario,
    required this.fechaEnvio,
    required this.estado,
    required this.qrData,
  });

  factory _Envio.fromJson(Map<String, dynamic> json) {
    return _Envio(
      codigoGuia: 'MRW${json['id'].toString().padLeft(6, '0')}',
      destinatario: json['destinatario_nombre'] ?? '',
      fechaEnvio: DateTime.parse(json['fecha_envio']),
      estado: json['estado'] ?? 'En proceso',
      qrData: json['QRData'] ?? '',
    );
  }
}

class _MisEnviosPageState extends State<MisEnviosPage> {
  List<_Envio> _envios = [];
  String _tipoEnvio = 'precargados';
  bool _isLoading = true;

  String _filtroEstado = 'Todos';
  String _filtroDestinatario = '';
  DateTimeRange? _filtroFecha;

  List<String> get _estados => [
    'Todos',
    'En proceso',
    'En tránsito',
    'Entregado',
    'Cancelado',
  ];

  List<_Envio> get _enviosFiltrados {
    return _envios.where((e) {
      final matchEstado = _filtroEstado == 'Todos' || e.estado == _filtroEstado;
      final matchDest =
          _filtroDestinatario.isEmpty ||
          e.destinatario.toLowerCase().contains(
            _filtroDestinatario.toLowerCase(),
          );
      final matchFecha =
          _filtroFecha == null ||
          (e.fechaEnvio.isAfter(
                _filtroFecha!.start.subtract(const Duration(days: 1)),
              ) &&
              e.fechaEnvio.isBefore(
                _filtroFecha!.end.add(const Duration(days: 1)),
              ));
      return matchEstado && matchDest && matchFecha;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    // Obtener el tipo de envío se hará en didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Obtener argumentos de la ruta
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final tipo = args?['tipo'] ?? 'precargados';

    if (_tipoEnvio != tipo) {
      setState(() {
        _tipoEnvio = tipo;
        _isLoading = true;
        _envios = [];
      });
      _fetchEnvios();
    } else if (_envios.isEmpty && _isLoading) {
      _fetchEnvios();
    }
  }

  Future<void> _fetchEnvios() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userEmail = await AuthUtils.getUserEmail();

      if (userEmail == null || userEmail.isEmpty) {
        setState(() {
          _isLoading = false;
        });
        if (mounted) {
          AlertService.showError(
            context,
            message:
                'No se pudo obtener el correo del usuario. Inicia sesión nuevamente.',
            title: 'Error de Autenticación',
          );
        }
        return;
      }

      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final endpoint =
          _tipoEnvio == 'precargados' ? 'precargados' : 'realizados';

      final uri = Uri.parse(
        '$apiUrl/api/envios/$endpoint',
      ).replace(queryParameters: {'email': userEmail});

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          _envios = data.map<_Envio>((e) => _Envio.fromJson(e)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        // No mostrar error 500, mostrar mensaje informativo
        if (mounted) {
          AlertService.showInfo(
            context,
            message:
                _tipoEnvio == 'precargados'
                    ? 'No tienes envíos precargados en los últimos meses'
                    : 'No tienes envíos realizados en los últimos meses',
            title: 'Información',
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        AlertService.showInfo(
          context,
          message:
              _tipoEnvio == 'precargados'
                  ? 'No tienes envíos precargados en los últimos meses'
                  : 'No tienes envíos realizados en los últimos meses',
          title: 'Información',
        );
      }
    }
  }

  Future<void> _seleccionarRangoFecha() async {
    final rango = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime.now(),
      initialDateRange: _filtroFecha,
      locale: const Locale('es', ''),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFF413D60),
              onPrimary: Colors.white,
              onSurface: Color(0xFF413D60),
              surface: Colors.white,
              background: Colors.white,
              secondary: Color(0xFF413D60),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Color(0xFF413D60)),
            ),
          ),
          child: child!,
        );
      },
    );
    setState(() => _filtroFecha = rango);
  }

  void _limpiarFiltros() {
    setState(() {
      _filtroEstado = 'Todos';
      _filtroDestinatario = '';
      _filtroFecha = null;
    });
  }

  void _mostrarDetallesEnvio(_Envio envio) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Cerrar',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return Align(
          alignment: Alignment.center,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: ResponsiveUtils.getResponsiveModalWidth(context),
              constraints: BoxConstraints(
                maxWidth:
                    ResponsiveUtils.isMobile(context)
                        ? MediaQuery.of(context).size.width * 0.95
                        : 500,
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              padding: ResponsiveUtils.getResponsivePadding(context),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.isMobile(context) ? 16 : 24,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // El QR debe mostrar el JSON del envío, no solo el código
                  QrImageView(
                    data:
                        envio.qrData.isNotEmpty
                            ? envio.qrData
                            : envio.codigoGuia,
                    size: 200,
                  ),
                  const SizedBox(height: 22),
                  Text(
                    envio.codigoGuia,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('Destinatario: ${envio.destinatario}'),
                  Text('Estado: ${envio.estado}'),
                  Text(
                    'Fecha de creación: '
                    '${envio.fechaEnvio.day}/${envio.fechaEnvio.month}/${envio.fechaEnvio.year}',
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF413D60),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);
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
            Icon(
              _tipoEnvio == 'precargados'
                  ? Icons.send_outlined
                  : Icons.inbox_outlined,
              color: Colors.white,
              size: isMobile ? 20 : 24,
            ),
            const SizedBox(width: 8),
            Text(
              _tipoEnvio == 'precargados'
                  ? 'Envíos Precargados'
                  : 'Envíos Realizados',
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 18 : 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white, size: 22),
            tooltip: 'Actualizar',
            onPressed: _fetchEnvios,
          ),
          IconButton(
            icon: const Icon(
              Icons.filter_alt_off,
              color: Colors.white,
              size: 22,
            ),
            tooltip: 'Limpiar filtros',
            onPressed: _limpiarFiltros,
          ),
        ],
      ),
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: ResponsiveUtils.responsiveCenter(
        context: context,
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.all(spacing),
              padding: EdgeInsets.all(spacing),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Color(0xFF413D60), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF413D60).withOpacity(0.10),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child:
                  isMobile
                      ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButton<String>(
                            value: _filtroEstado,
                            isExpanded: true,
                            items:
                                _estados
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e),
                                      ),
                                    )
                                    .toList(),
                            onChanged:
                                (v) => setState(() => _filtroEstado = v!),
                            hint: const Text('Estado'),
                          ),
                          SizedBox(height: spacing),
                          TextField(
                            decoration: const InputDecoration(
                              labelText: 'Destinatario',
                              prefixIcon: Icon(Icons.person),
                              border: OutlineInputBorder(),
                            ),
                            onChanged:
                                (v) => setState(() => _filtroDestinatario = v),
                          ),
                          SizedBox(height: spacing),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.date_range),
                                  label: Text(
                                    _filtroFecha == null
                                        ? 'Fecha'
                                        : '${_filtroFecha!.start.day}/${_filtroFecha!.start.month}/${_filtroFecha!.start.year} - ${_filtroFecha!.end.day}/${_filtroFecha!.end.month}/${_filtroFecha!.end.year}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  onPressed: _seleccionarRangoFecha,
                                ),
                              ),
                              if (_filtroFecha != null)
                                IconButton(
                                  icon: const Icon(
                                    Icons.clear,
                                    color: Color(0xFF413D60),
                                  ),
                                  tooltip: 'Quitar filtro de fecha',
                                  onPressed:
                                      () => setState(() => _filtroFecha = null),
                                ),
                            ],
                          ),
                        ],
                      )
                      : Wrap(
                        spacing: spacing * 2,
                        runSpacing: spacing,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(minWidth: 150),
                            child: DropdownButton<String>(
                              value: _filtroEstado,
                              items:
                                  _estados
                                      .map(
                                        (e) => DropdownMenuItem(
                                          value: e,
                                          child: Text(e),
                                        ),
                                      )
                                      .toList(),
                              onChanged:
                                  (v) => setState(() => _filtroEstado = v!),
                              hint: const Text('Estado'),
                            ),
                          ),
                          SizedBox(
                            width: 250,
                            child: TextField(
                              decoration: const InputDecoration(
                                labelText: 'Destinatario',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(),
                              ),
                              onChanged:
                                  (v) =>
                                      setState(() => _filtroDestinatario = v),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              OutlinedButton.icon(
                                icon: const Icon(Icons.date_range),
                                label: Text(
                                  _filtroFecha == null
                                      ? 'Fecha'
                                      : '${_filtroFecha!.start.day}/${_filtroFecha!.start.month}/${_filtroFecha!.start.year} - ${_filtroFecha!.end.day}/${_filtroFecha!.end.month}/${_filtroFecha!.end.year}',
                                ),
                                onPressed: _seleccionarRangoFecha,
                              ),
                              if (_filtroFecha != null)
                                IconButton(
                                  icon: const Icon(
                                    Icons.clear,
                                    color: Color(0xFF413D60),
                                  ),
                                  tooltip: 'Quitar filtro de fecha',
                                  onPressed:
                                      () => setState(() => _filtroFecha = null),
                                ),
                            ],
                          ),
                        ],
                      ),
            ),
            Expanded(
              child:
                  _isLoading
                      ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF413D60),
                              ),
                            ),
                            SizedBox(height: 16),
                            Text('Cargando envíos...'),
                          ],
                        ),
                      )
                      : _enviosFiltrados.isEmpty
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _tipoEnvio == 'precargados'
                                  ? Icons.send_outlined
                                  : Icons.inbox_outlined,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _tipoEnvio == 'precargados'
                                  ? 'No tienes envíos precargados en los últimos meses'
                                  : 'No tienes envíos realizados en los últimos meses',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                      : ListView.separated(
                        padding: EdgeInsets.all(spacing),
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemCount: _enviosFiltrados.length,
                        itemBuilder: (context, i) {
                          final envio = _enviosFiltrados[i];
                          return Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(
                                color: Color(0xFF413D60), // Azul MRW
                                width: 2,
                              ),
                            ),
                            shadowColor: const Color(0xFF413D60).withAlpha(64),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // El QR debe mostrar el JSON del envío, no solo el código
                                  QrImageView(
                                    data:
                                        envio.qrData.isNotEmpty
                                            ? envio.qrData
                                            : envio.codigoGuia,
                                    size: isMobile ? 54 : 70,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          envio.codigoGuia,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          'Destinatario: ${envio.destinatario}',
                                        ),
                                        Text(
                                          'Fecha: ${envio.fechaEnvio.day}/${envio.fechaEnvio.month}/${envio.fechaEnvio.year}',
                                        ),
                                        Text(
                                          'Estado: ${envio.estado}',
                                          style: TextStyle(
                                            color: _colorEstado(envio.estado),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF413D60),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      _mostrarDetallesEnvio(envio);
                                    },
                                    child: const Text('Ver detalles'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'En proceso':
        return Colors.blue;
      case 'En tránsito':
        return Colors.orange;
      case 'Entregado':
        return Colors.green;
      case 'Cancelado':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }
}
