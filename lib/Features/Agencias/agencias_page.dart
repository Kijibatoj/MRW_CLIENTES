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
  final TextEditingController _codigoController = TextEditingController();
  String? _selectedEstado;
  List<dynamic> _filteredAgencias = [];
  List<String> _availableEstados = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAgencias();
  }

  @override
  void dispose() {
    _codigoController.dispose();
    super.dispose();
  }

  void _loadAgencias() {
    context.read<AgenciasCubit>().getAgencias();
  }

  void _onEstadoChanged(String? estado) {
    setState(() {
      _selectedEstado = estado;
    });
    context.read<AgenciasCubit>().filterByEstado(estado);
  }

  void _onCodigoSearch() {
    final codigo = _codigoController.text.trim();
    if (codigo.isEmpty) {
      _loadAgencias();
      return;
    }

    // Validación básica del código (solo alfanumérico)
    if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(codigo)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Código debe contener solo letras y números'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<AgenciasCubit>().getAgenciaByCodigo(codigo);
  }

  void _clearFilters() {
    _codigoController.clear();
    setState(() {
      _selectedEstado = null;
    });
    _loadAgencias();
  }

  void _selectAgencia(dynamic agencia) {
    Navigator.of(context).pop(agencia);
  }

  void _showAgenciaOnMap(dynamic agencia) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => AgenciaMapView(agencia: agencia)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color mainBlue = const Color(0xFF413D60);
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final isMobile = ResponsiveUtils.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: mainBlue,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Buscar Agencias',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadAgencias,
          ),
        ],
      ),
      body: BlocListener<AgenciasCubit, AgenciasState>(
        listener: (context, state) {
          setState(() {
            _isLoading = state is AgenciasLoading;
          });

          if (state is AgenciasSuccess) {
            setState(() {
              _filteredAgencias =
                  state.agencias is List ? state.agencias : [state.agencias];

              // Actualizar estados disponibles
              final agenciasCubit = context.read<AgenciasCubit>();
              _availableEstados = agenciasCubit.getUniqueEstados();
            });
          } else if (state is AgenciasError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Column(
          children: [
            // Panel de filtros
            Container(
              padding: padding,
              color: Colors.grey[50],
              child: Column(
                children: [
                  // Búsqueda por código
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _codigoController,
                          decoration: InputDecoration(
                            labelText: 'Código de agencia',
                            hintText: 'Ej: MRW001',
                            prefixIcon: const Icon(Icons.qr_code),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          textCapitalization: TextCapitalization.characters,
                          onSubmitted: (_) => _onCodigoSearch(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _onCodigoSearch,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF413D60),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child:
                            _isLoading
                                ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : const Icon(Icons.search),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Filtro por estado
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedEstado,
                          decoration: InputDecoration(
                            labelText: 'Filtrar por estado',
                            prefixIcon: const Icon(Icons.location_on),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('Todos los estados'),
                            ),
                            ..._availableEstados.map(
                              (estado) => DropdownMenuItem(
                                value: estado,
                                child: Text(estado),
                              ),
                            ),
                          ],
                          onChanged: _isLoading ? null : _onEstadoChanged,
                        ),
                      ),
                      if (_selectedEstado != null ||
                          _codigoController.text.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _clearFilters,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Icon(Icons.clear),
                        ),
                      ],
                    ],
                  ),
                  // Información de resultados
                  if (_filteredAgencias.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: mainBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info, size: 16, color: mainBlue),
                          const SizedBox(width: 8),
                          Text(
                            '${_filteredAgencias.length} agencia(s) encontrada(s)',
                            style: TextStyle(
                              color: mainBlue,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          if (_selectedEstado != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: mainBlue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _selectedEstado!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
            // Lista de resultados
            Expanded(
              child:
                  _isLoading
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                mainBlue,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text('Buscando agencias...'),
                          ],
                        ),
                      )
                      : _filteredAgencias.isEmpty
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No se encontraron agencias',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Intenta cambiar los filtros o buscar por código',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                      : ListView.builder(
                        padding: padding,
                        itemCount: _filteredAgencias.length,
                        itemBuilder: (context, index) {
                          final agencia = _filteredAgencias[index];
                          return _buildAgenciaCard(agencia, isMobile, mainBlue);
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
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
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
                  // Código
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
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      agencia['nombre'] ?? 'Sin nombre',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showAgenciaOnMap(agencia),
                    icon: Icon(Icons.map, color: mainBlue),
                    tooltip: 'Ver en mapa',
                  ),
                ],
              ),
              if (agencia['direccion'] != null &&
                  agencia['direccion'] != '') ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        agencia['direccion'].toString(),
                        style: TextStyle(color: Colors.grey[700], fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ],
              if (agencia['telefono'] != null && agencia['telefono'] != '') ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      agencia['telefono'].toString(),
                      style: TextStyle(color: Colors.grey[700], fontSize: 14),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
