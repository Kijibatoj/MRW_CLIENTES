import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/agencias/agencias_cubit.dart';
import '../../core/utils/responsive_utils.dart';
import 'agencia_map_view.dart';

class AgenciasPage extends StatefulWidget {
  const AgenciasPage({Key? key}) : super(key: key);

  @override
  State<AgenciasPage> createState() => _AgenciasPageState();
}

class _AgenciasPageState extends State<AgenciasPage> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _allAgencias = [];
  List<dynamic> _filteredAgencias = [];
  String _searchTerm = '';
  String? _selectedEstado;
  List<String> _availableEstados = [];

  @override
  void initState() {
    super.initState();
    // Cargar agencias al inicializar la página
    context.read<AgenciasCubit>().getAgencias();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchTerm = _searchController.text.toLowerCase();
      _filterAgencias();
    });
  }

  void _onEstadoChanged(String? estado) {
    setState(() {
      _selectedEstado = estado;
      _filterAgencias();
    });
  }

  void _filterAgencias() {
    List<dynamic> tempFiltered = List.from(_allAgencias);

    // Filtrar por estado primero
    if (_selectedEstado != null && _selectedEstado!.isNotEmpty) {
      tempFiltered =
          tempFiltered.where((agencia) {
            final agenciaEstado =
                (agencia['estado'] ?? '').toString().toLowerCase();
            return agenciaEstado == _selectedEstado!.toLowerCase();
          }).toList();
    }

    // Luego filtrar por término de búsqueda
    if (_searchTerm.isNotEmpty) {
      tempFiltered =
          tempFiltered.where((agencia) {
            final nombre = (agencia['nombre'] ?? '').toString().toLowerCase();
            final direccion =
                (agencia['direccion'] ?? '').toString().toLowerCase();
            final ciudad = (agencia['ciudad'] ?? '').toString().toLowerCase();
            final estado = (agencia['estado'] ?? '').toString().toLowerCase();

            return nombre.contains(_searchTerm) ||
                direccion.contains(_searchTerm) ||
                ciudad.contains(_searchTerm) ||
                estado.contains(_searchTerm);
          }).toList();
    }

    _filteredAgencias = tempFiltered;
  }

  void _updateAvailableEstados() {
    final Set<String> estados = {};
    for (final agencia in _allAgencias) {
      final estado = (agencia['estado'] ?? '').toString().trim();
      if (estado.isNotEmpty) {
        estados.add(estado);
      }
    }

    _availableEstados = estados.toList()..sort();
  }

  void _showAgenciaOnMap(dynamic agencia) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => AgenciaMapView(agencia: agencia)),
    );
  }

  void _selectAgencia(dynamic agencia) {
    Navigator.of(context).pop(agencia);
  }

  @override
  Widget build(BuildContext context) {
    final Color mainBlue = const Color(0xFF413D60);
    final Color mainRed = Colors.red;
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final isMobile = ResponsiveUtils.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.white,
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
            const Icon(Icons.store, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            Text(
              'Buscar Agencias',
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
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: const Icon(
              Icons.location_on_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
      body: BlocListener<AgenciasCubit, AgenciasState>(
        listener: (context, state) {
          if (state is AgenciasSuccess) {
            setState(() {
              // Manejar diferentes estructuras de respuesta
              if (state.agencias is List) {
                _allAgencias = state.agencias;
              } else if (state.agencias is Map) {
                _allAgencias =
                    state.agencias['agencias'] ??
                    state.agencias['data'] ??
                    [state.agencias];
              } else {
                _allAgencias = [state.agencias];
              }
              _filterAgencias();
              _updateAvailableEstados(); // Update available states after data is loaded
            });
          }
        },
        child: Column(
          children: [
            // Barra de búsqueda
            Container(
              padding: padding,
              decoration: BoxDecoration(
                color: mainBlue,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre, dirección, ciudad...',
                  hintStyle: TextStyle(
                    color: Colors.grey[600],
                    fontSize: isMobile ? 14 : 16,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: mainBlue,
                    size: isMobile ? 20 : 24,
                  ),
                  suffixIcon:
                      _searchTerm.isNotEmpty
                          ? IconButton(
                            icon: Icon(
                              Icons.clear,
                              color: mainBlue,
                              size: isMobile ? 20 : 24,
                            ),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                          : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: mainRed, width: 2),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: isMobile ? 12 : 16,
                  ),
                ),
                style: TextStyle(fontSize: isMobile ? 14 : 16, color: mainBlue),
              ),
            ),

            // Filtro por estado
            if (_availableEstados.isNotEmpty)
              Container(
                padding: EdgeInsets.fromLTRB(padding.left, 8, padding.right, 8),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[300]!, width: 1),
                  ),
                ),
                child: DropdownButtonFormField<String>(
                  value: _selectedEstado,
                  decoration: InputDecoration(
                    labelText: 'Filtrar por Estado',
                    prefixIcon: Icon(
                      Icons.location_on_outlined,
                      color: mainBlue,
                    ),
                    suffixIcon:
                        _selectedEstado != null
                            ? IconButton(
                              icon: Icon(Icons.clear, color: mainRed),
                              onPressed: () => _onEstadoChanged(null),
                            )
                            : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: mainBlue.withOpacity(0.3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: mainBlue.withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: mainBlue, width: 2),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: isMobile ? 8 : 12,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    color: mainBlue,
                  ),
                  dropdownColor: Colors.white,
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text(
                        'Todos los estados',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    ..._availableEstados.map(
                      (estado) => DropdownMenuItem<String>(
                        value: estado,
                        child: Text(estado),
                      ),
                    ),
                  ],
                  onChanged: _onEstadoChanged,
                  isExpanded: true,
                ),
              ),

            // Contenido principal
            Expanded(
              child: BlocBuilder<AgenciasCubit, AgenciasState>(
                builder: (context, state) {
                  if (state is AgenciasLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF413D60),
                        ),
                      ),
                    );
                  }

                  if (state is AgenciasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: isMobile ? 64 : 80,
                            color: mainRed,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error',
                            style: TextStyle(
                              fontSize: isMobile ? 20 : 24,
                              fontWeight: FontWeight.bold,
                              color: mainBlue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: padding,
                            child: Text(
                              state.message,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isMobile ? 14 : 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: mainBlue,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: isMobile ? 12 : 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              context.read<AgenciasCubit>().getAgencias();
                            },
                            child: Text(
                              'Reintentar',
                              style: TextStyle(
                                fontSize: isMobile ? 14 : 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (_filteredAgencias.isEmpty && _allAgencias.isNotEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: isMobile ? 64 : 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No se encontraron resultados',
                            style: TextStyle(
                              fontSize: isMobile ? 18 : 22,
                              fontWeight: FontWeight.bold,
                              color: mainBlue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Intenta con otros términos de búsqueda',
                            style: TextStyle(
                              fontSize: isMobile ? 14 : 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (_filteredAgencias.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.store_outlined,
                            size: isMobile ? 64 : 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No hay agencias disponibles',
                            style: TextStyle(
                              fontSize: isMobile ? 18 : 22,
                              fontWeight: FontWeight.bold,
                              color: mainBlue,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: padding,
                    itemCount: _filteredAgencias.length,
                    itemBuilder: (context, index) {
                      final agencia = _filteredAgencias[index];
                      return _AgenciaCard(
                        agencia: agencia,
                        isMobile: isMobile,
                        mainBlue: mainBlue,
                        mainRed: mainRed,
                        onMapTap: () => _showAgenciaOnMap(agencia),
                        onSelectTap: () => _selectAgencia(agencia),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgenciaCard extends StatelessWidget {
  final dynamic agencia;
  final bool isMobile;
  final Color mainBlue;
  final Color mainRed;
  final VoidCallback? onMapTap;
  final VoidCallback? onSelectTap;

  const _AgenciaCard({
    required this.agencia,
    required this.isMobile,
    required this.mainBlue,
    required this.mainRed,
    this.onMapTap,
    this.onSelectTap,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.grey[50]!],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 16 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: mainBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.store,
                      color: mainBlue,
                      size: isMobile ? 20 : 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      agencia['nombre'] ?? 'Agencia sin nombre',
                      style: TextStyle(
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: FontWeight.bold,
                        color: mainBlue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (agencia['direccion'] != null) ...[
                _InfoRow(
                  icon: Icons.location_on,
                  label: 'Dirección',
                  value: agencia['direccion'].toString(),
                  isMobile: isMobile,
                  mainBlue: mainBlue,
                ),
                const SizedBox(height: 8),
              ],
              if (agencia['ciudad'] != null) ...[
                _InfoRow(
                  icon: Icons.location_city,
                  label: 'Ciudad',
                  value: agencia['ciudad'].toString(),
                  isMobile: isMobile,
                  mainBlue: mainBlue,
                ),
                const SizedBox(height: 8),
              ],
              if (agencia['estado'] != null) ...[
                _InfoRow(
                  icon: Icons.map,
                  label: 'Estado',
                  value: agencia['estado'].toString(),
                  isMobile: isMobile,
                  mainBlue: mainBlue,
                ),
                const SizedBox(height: 8),
              ],
              if (agencia['telefono'] != null) ...[
                _InfoRow(
                  icon: Icons.phone,
                  label: 'Teléfono',
                  value: agencia['telefono'].toString(),
                  isMobile: isMobile,
                  mainBlue: mainBlue,
                ),
                const SizedBox(height: 8),
              ],
              if (agencia['horario'] != null) ...[
                _InfoRow(
                  icon: Icons.access_time,
                  label: 'Horario',
                  value: agencia['horario'].toString(),
                  isMobile: isMobile,
                  mainBlue: mainBlue,
                ),
                const SizedBox(height: 16),
              ],
              // Botones de acción
              Row(
                children: [
                  if (onMapTap != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mainBlue,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: isMobile ? 8 : 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: onMapTap,
                        icon: Icon(Icons.map, size: isMobile ? 16 : 18),
                        label: Text(
                          'Ver en Mapa',
                          style: TextStyle(
                            fontSize: isMobile ? 12 : 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  if (onMapTap != null && onSelectTap != null)
                    const SizedBox(width: 8),
                  if (onSelectTap != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: mainBlue,
                          side: BorderSide(color: mainBlue, width: 1.5),
                          padding: EdgeInsets.symmetric(
                            vertical: isMobile ? 8 : 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: onSelectTap,
                        icon: Icon(Icons.check, size: isMobile ? 16 : 18),
                        label: Text(
                          'Seleccionar',
                          style: TextStyle(
                            fontSize: isMobile ? 12 : 14,
                            fontWeight: FontWeight.w600,
                          ),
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
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isMobile;
  final Color mainBlue;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isMobile,
    required this.mainBlue,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: isMobile ? 16 : 18, color: mainBlue.withAlpha(178)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 14 : 15,
              color: Colors.grey[700],
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}
