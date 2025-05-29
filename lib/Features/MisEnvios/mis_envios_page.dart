import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/utils/responsive_utils.dart';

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

  _Envio({
    required this.codigoGuia,
    required this.destinatario,
    required this.fechaEnvio,
    required this.estado,
  });
}

class _MisEnviosPageState extends State<MisEnviosPage> {
  final List<_Envio> _envios = [
    _Envio(
      codigoGuia: 'MRW123456',
      destinatario: 'Juan Pérez',
      fechaEnvio: DateTime(2025, 5, 20),
      estado: 'En tránsito',
    ),
    _Envio(
      codigoGuia: 'MRW654321',
      destinatario: 'María López',
      fechaEnvio: DateTime(2025, 5, 18),
      estado: 'Entregado',
    ),
    _Envio(
      codigoGuia: 'MRW789012',
      destinatario: 'Carlos Ruiz',
      fechaEnvio: DateTime(2025, 5, 15),
      estado: 'Cancelado',
    ),
  ];

  final Map<String, Map<String, dynamic>> _detallesEnvio = {
    'MRW123456': {
      'peso': '2.5 kg',
      'contenido': 'Documentos importantes',
      'fechaEstimada': DateTime(2025, 5, 23),
    },
    'MRW654321': {
      'peso': '1.2 kg',
      'contenido': 'Ropa',
      'fechaEstimada': DateTime(2025, 5, 20),
    },
    'MRW789012': {
      'peso': '3.0 kg',
      'contenido': 'Electrónica',
      'fechaEstimada': DateTime(2025, 5, 18),
    },
  };

  String _filtroEstado = 'Todos';
  String _filtroDestinatario = '';
  DateTimeRange? _filtroFecha;

  List<String> get _estados => [
    'Todos',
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
    final detalles = _detallesEnvio[envio.codigoGuia];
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
              width: MediaQuery.of(context).size.width * 0.90,
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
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
                  QrImageView(data: envio.codigoGuia, size: 200),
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
                  Text('Peso: ${detalles?['peso'] ?? '-'}'),
                  Text('Contenido: ${detalles?['contenido'] ?? '-'}'),
                  Text(
                    'Fecha de creación: '
                    '${envio.fechaEnvio.day}/${envio.fechaEnvio.month}/${envio.fechaEnvio.year}',
                  ),
                  Text(
                    'Fecha estimada de llegada: '
                    '${detalles?['fechaEstimada'] != null ? '${detalles!['fechaEstimada'].day}/${detalles['fechaEstimada'].month}/${detalles['fechaEstimada'].year}' : '-'}',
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
        title: const Text('Mis Envíos', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF413D60),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_off),
            tooltip: 'Limpiar filtros',
            onPressed: _limpiarFiltros,
            color: Colors.white,
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Column(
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
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownButton<String>(
                  value: _filtroEstado,
                  items:
                      _estados
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                  onChanged: (v) => setState(() => _filtroEstado = v!),
                  hint: const Text('Estado'),
                ),
                SizedBox(
                  width: isMobile ? 120 : 200,
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Destinatario',
                      prefixIcon: Icon(Icons.person),
                    ),
                    onChanged: (v) => setState(() => _filtroDestinatario = v),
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
                        icon: const Icon(Icons.clear, color: Color(0xFF413D60)),
                        tooltip: 'Quitar filtro de fecha',
                        onPressed: () => setState(() => _filtroFecha = null),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child:
                _enviosFiltrados.isEmpty
                    ? const Center(child: Text('No hay envíos para mostrar'))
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
                          shadowColor: const Color(
                            0xFF413D60,
                          ).withOpacity(0.25),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                QrImageView(
                                  data: envio.codigoGuia,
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
    );
  }

  Color _colorEstado(String estado) {
    switch (estado) {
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
