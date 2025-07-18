import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/agencias/agencias_cubit.dart';
import '../../core/utils/responsive_utils.dart';
import 'agencia_map_view.dart';
import 'package:debounce_throttle/debounce_throttle.dart';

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
  bool _isSearching = false;

  // Debouncer para la búsqueda
  late final Debouncer<String> _searchDebouncer;

  @override
  void initState() {
    super.initState();
    // Inicializar el debouncer
    _searchDebouncer = Debouncer<String>(
      const Duration(milliseconds: 500),
      initialValue: "",
      onChanged: (value) {
        _performSearch(value);
      },
    );

    // Cargar agencias al inicializar la página
    context.read<AgenciasCubit>().getAgencias();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchDebouncer.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    String newSearchTerm = _searchController.text.trim();
    setState(() {
      _searchTerm = newSearchTerm;
    });

    if (newSearchTerm.isEmpty) {
      // Si no hay término de búsqueda, mostrar todas las agencias
      context.read<AgenciasCubit>().getAgencias();
    } else {
      // Usar el debouncer para evitar muchas llamadas
      _searchDebouncer.value = newSearchTerm;
    }
  }

  void _performSearch(String searchTerm) {
    if (searchTerm.isEmpty) {
      context.read<AgenciasCubit>().getAgencias();
      return;
    }

    setState(() {
      _isSearching = true;
    });

    // Realizar búsqueda en el backend
    context.read<AgenciasCubit>().searchAgencias(searchTerm);
  }

  void _onEstadoChanged(String? estado) {
    setState(() {
      _selectedEstado = estado;
    });

    // Filtrar por estado en el backend
    context.read<AgenciasCubit>().filterByEstado(estado);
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

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchTerm = '';
      _isSearching = false;
    });
    context.read<AgenciasCubit>().getAgencias();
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
              _isSearching = false;
              // Manejar diferentes estructuras de respuesta
              if (state.agencias is List) {
                _allAgencias = state.agencias;
                _filteredAgencias = state.agencias;
              } else if (state.agencias is Map) {
                _allAgencias =
                    state.agencias['agencias'] ??
                    state.agencias['data'] ??
                    [state.agencias];
                _filteredAgencias = _allAgencias;
              } else {
                _allAgencias = [state.agencias];
                _filteredAgencias = _allAgencias;
              }
              _updateAvailableEstados();
            });
          } else if (state is AgenciasError) {
            setState(() {
              _isSearching = false;
            });
          } else if (state is AgenciasLoading) {
            setState(() {
              _isSearching = true;
            });
          }
        },
        child: Column(
          children: [
            // Barra de búsqueda mejorada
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
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText:
                          'Buscar por código, nombre, dirección o estado...',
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
                                onPressed: _clearSearch,
                              )
                              : _isSearching
                              ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    mainBlue,
                                  ),
                                ),
                              )
                              : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: mainBlue, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Información de búsqueda
                  if (_searchTerm.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Buscando: "$_searchTerm"',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: isMobile ? 12 : 14,
                              ),
                            ),
                          ),
                          Text(
                            '${_filteredAgencias.length} resultado(s)',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isMobile ? 12 : 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            // Lista de agencias
            Expanded(
              child: BlocBuilder<AgenciasCubit, AgenciasState>(
                builder: (context, state) {
                  if (state is AgenciasLoading) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(mainBlue),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Buscando agencias...',
                            style: TextStyle(
                              color: mainBlue,
                              fontSize: isMobile ? 14 : 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is AgenciasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 64, color: mainRed),
                          const SizedBox(height: 16),
                          Text(
                            'Error al cargar agencias',
                            style: TextStyle(
                              color: mainRed,
                              fontSize: isMobile ? 16 : 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.message,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: isMobile ? 14 : 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              context.read<AgenciasCubit>().getAgencias();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: mainBlue,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Reintentar'),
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
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _searchTerm.isEmpty
                                ? 'No hay agencias disponibles'
                                : 'No se encontraron agencias',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: isMobile ? 16 : 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _searchTerm.isEmpty
                                ? 'Intenta cargar de nuevo'
                                : 'Intenta con otro término de búsqueda',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: isMobile ? 14 : 16,
                            ),
                          ),
                          if (_searchTerm.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _clearSearch,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: mainBlue,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Limpiar búsqueda'),
                            ),
                          ],
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: padding,
                    itemCount: _filteredAgencias.length,
                    itemBuilder: (context, index) {
                      final agencia = _filteredAgencias[index];
                      return _buildAgenciaCard(agencia, isMobile, mainBlue);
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

  Widget _buildAgenciaCard(dynamic agencia, bool isMobile, Color mainBlue) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        onTap: () => _selectAgencia(agencia),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Código de la agencia
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: mainBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      agencia['codigo'] ?? 'N/A',
                      style: TextStyle(
                        color: mainBlue,
                        fontSize: isMobile ? 12 : 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Nombre de la agencia
                  Expanded(
                    child: Text(
                      agencia['nombre'] ?? 'Sin nombre',
                      style: TextStyle(
                        fontSize: isMobile ? 16 : 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  // Botón de mapa
                  IconButton(
                    onPressed: () => _showAgenciaOnMap(agencia),
                    icon: Icon(
                      Icons.map,
                      color: mainBlue,
                      size: isMobile ? 20 : 24,
                    ),
                    tooltip: 'Ver en mapa',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Dirección
              if (agencia['direccion'] != null &&
                  agencia['direccion'] != '') ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: isMobile ? 16 : 18,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        agencia['direccion'].toString(),
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 16,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
              ],
              // Teléfono
              if (agencia['telefono'] != null && agencia['telefono'] != '') ...[
                Row(
                  children: [
                    Icon(
                      Icons.phone,
                      size: isMobile ? 16 : 18,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      agencia['telefono'].toString(),
                      style: TextStyle(
                        fontSize: isMobile ? 14 : 16,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              // Botón de selección
              Container(
                width: double.infinity,
                height: 1,
                color: Colors.grey[200],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Toca para seleccionar',
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 14,
                      color: mainBlue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: isMobile ? 14 : 16,
                    color: mainBlue,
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
