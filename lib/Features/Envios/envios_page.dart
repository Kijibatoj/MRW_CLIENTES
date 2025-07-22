import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/envios/envios_cubit.dart';
import '../../core/models/envio_externo.dart';
import '../../core/utils/responsive_utils.dart';
import '../../core/utils/alert_service.dart';
import 'envio_detail_page.dart';

class EnviosPage extends StatefulWidget {
  const EnviosPage({Key? key}) : super(key: key);

  @override
  State<EnviosPage> createState() => _EnviosPageState();
}

class _EnviosPageState extends State<EnviosPage> {
  late EnviosCubit _enviosCubit;
  final TextEditingController _searchController = TextEditingController();
  List<EnvioExterno> _filteredEnvios = [];
  List<EnvioExterno> _allEnvios = [];
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
    _enviosCubit = context.read<EnviosCubit>();
    _searchController.addListener(_onSearchChanged);
    _loadEnvios();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _loadEnvios() {
    _enviosCubit.consultarEnvios();
  }

  void _onSearchChanged() {
    setState(() {
      _searchTerm = _searchController.text.toLowerCase();
      _filterEnvios();
    });
  }

  void _filterEnvios() {
    if (_searchTerm.isEmpty) {
      _filteredEnvios = List.from(_allEnvios);
    } else {
      _filteredEnvios =
          _allEnvios.where((envio) {
            return envio.nroEnvio.toLowerCase().contains(_searchTerm) ||
                (envio.nombreRecep?.toLowerCase().contains(_searchTerm) ??
                    false) ||
                (envio.descripcion?.toLowerCase().contains(_searchTerm) ??
                    false) ||
                (envio.envioEstatus?.estatus.toLowerCase().contains(
                      _searchTerm,
                    ) ??
                    false);
          }).toList();
    }
  }

  void _showEnvioDetail(EnvioExterno envio) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => EnvioDetailPage(envio: envio)),
    );
  }

  Color _getStatusColor(String? estatus) {
    if (estatus == null) return Colors.grey;

    switch (estatus.toLowerCase()) {
      case 'entregado':
        return Colors.green;
      case 'en transito':
      case 'salida plataforma':
        return Colors.orange;
      case 'entrada plataforma':
        return Colors.blue;
      case 'pendiente':
        return Colors.grey;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String? estatus) {
    if (estatus == null) return Icons.help_outline;

    switch (estatus.toLowerCase()) {
      case 'entregado':
        return Icons.check_circle;
      case 'en transito':
      case 'salida plataforma':
        return Icons.local_shipping;
      case 'entrada plataforma':
        return Icons.warehouse;
      case 'pendiente':
        return Icons.schedule;
      case 'cancelado':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);
    final Color mainBlue = const Color(0xFF413D60);
    final Color mainRed = Colors.red;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: mainBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Volver',
        ),
        title: Row(
          children: [
            Icon(
              Icons.inbox_outlined,
              color: Colors.white,
              size: isMobile ? 20 : 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Mis Envíos',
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
            onPressed: _loadEnvios,
          ),
        ],
      ),
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          // Barra de búsqueda
          Container(
            padding: EdgeInsets.all(spacing),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por número, destinatario, descripción...',
                prefixIcon: Icon(Icons.search, color: mainBlue),
                suffixIcon:
                    _searchTerm.isNotEmpty
                        ? IconButton(
                          icon: Icon(Icons.clear, color: mainBlue),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged();
                          },
                        )
                        : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: mainBlue.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: mainBlue, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ),

          // Lista de envíos
          Expanded(
            child: BlocConsumer<EnviosCubit, EnviosState>(
              listener: (context, state) {
                if (state is EnviosError) {
                  AlertService.showInfo(
                    context,
                    title: 'Información',
                    message:
                        'No tienes envíos registrados en los últimos meses',
                  );
                }
              },
              builder: (context, state) {
                if (state is EnviosLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is EnviosEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          state.message,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadEnvios,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Actualizar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: mainBlue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (state is EnviosSuccess) {
                  _allEnvios =
                      state.envios
                          .map((e) => EnvioExterno.fromJson(e))
                          .toList();

                  if (_filteredEnvios.isEmpty && _searchTerm.isEmpty) {
                    _filteredEnvios = List.from(_allEnvios);
                  } else if (_searchTerm.isNotEmpty) {
                    _filterEnvios();
                  }

                  if (_filteredEnvios.isEmpty && _searchTerm.isNotEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No se encontraron envíos\nque coincidan con "$_searchTerm"',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      _loadEnvios();
                    },
                    child: ListView.builder(
                      padding: EdgeInsets.all(spacing),
                      itemCount: _filteredEnvios.length,
                      itemBuilder: (context, index) {
                        final envio = _filteredEnvios[index];
                        return _buildEnvioCard(
                          envio,
                          isMobile,
                          mainBlue,
                          mainRed,
                        );
                      },
                    ),
                  );
                }

                return const Center(child: Text('Error inesperado'));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnvioCard(
    EnvioExterno envio,
    bool isMobile,
    Color mainBlue,
    Color mainRed,
  ) {
    final statusColor = _getStatusColor(envio.envioEstatus?.estatus);
    final statusIcon = _getStatusIcon(envio.envioEstatus?.estatus);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showEnvioDetail(envio),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con número de envío y estado
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          envio.nroEnvio,
                          style: TextStyle(
                            fontSize: isMobile ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: mainBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Envío #${envio.envioId}',
                          style: TextStyle(
                            fontSize: isMobile ? 12 : 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 16, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          envio.envioEstatus?.estatus ?? 'Sin estado',
                          style: TextStyle(
                            fontSize: 12,
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Información del destinatario
              Row(
                children: [
                  Icon(Icons.person_outline, size: 18, color: mainBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      envio.nombreRecep ?? 'Sin nombre',
                      style: TextStyle(
                        fontSize: isMobile ? 14 : 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Fecha y descripción
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(envio.fecha),
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (envio.descripcion != null &&
                      envio.descripcion!.isNotEmpty) ...[
                    const SizedBox(width: 16),
                    Icon(
                      Icons.description_outlined,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        envio.descripcion!,
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 12),

              // Botón de ver detalles
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _showEnvioDetail(envio),
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    label: const Text('Ver detalles'),
                    style: TextButton.styleFrom(
                      foregroundColor: mainBlue,
                      textStyle: TextStyle(
                        fontSize: isMobile ? 12 : 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
