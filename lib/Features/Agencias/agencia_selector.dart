import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/agencias/agencias_cubit.dart';
import '../../core/utils/responsive_utils.dart';
import 'agencias_page.dart';
import 'agencia_map_view.dart';

class AgenciaSelector extends StatefulWidget {
  final dynamic selectedAgencia;
  final Function(dynamic) onAgenciaSelected;
  final String? label;
  final String? hint;
  final bool required;
  const AgenciaSelector({
    Key? key,
    this.selectedAgencia,
    required this.onAgenciaSelected,
    this.label,
    this.hint,
    this.required = false,
  }) : super(key: key);

  @override
  State<AgenciaSelector> createState() => _AgenciaSelectorState();
}

class _AgenciaSelectorState extends State<AgenciaSelector> {
  @override
  Widget build(BuildContext context) {
    final Color mainBlue = const Color(0xFF413D60);
    final Color mainRed = Colors.red;
    final isMobile = ResponsiveUtils.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: TextStyle(
              fontSize: isMobile ? 14 : 16,
              fontWeight: FontWeight.w600,
              color: mainBlue,
            ),
          ),
          const SizedBox(height: 8),
        ],
        InkWell(
          onTap: () => _openAgenciaSelector(),
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: isMobile ? 12 : 16,
              horizontal: 16,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: mainBlue, width: 1.5),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.store,
                  color:
                      widget.selectedAgencia != null
                          ? mainBlue
                          : Colors.grey[600],
                  size: isMobile ? 20 : 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child:
                      widget.selectedAgencia != null
                          ? Row(
                            children: [
                              // Mostrar código de agencia si existe
                              if (widget.selectedAgencia['codigo'] != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: mainBlue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    widget.selectedAgencia['codigo'].toString(),
                                    style: TextStyle(
                                      fontSize: isMobile ? 10 : 12,
                                      fontWeight: FontWeight.bold,
                                      color: mainBlue,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: Text(
                                  widget.selectedAgencia['nombre'] ??
                                      'Agencia seleccionada',
                                  style: TextStyle(
                                    fontSize: isMobile ? 14 : 16,
                                    fontWeight: FontWeight.w600,
                                    color: mainBlue,
                                  ),
                                ),
                              ),
                            ],
                          )
                          : Text(
                            widget.hint ??
                                'Seleccionar agencia${widget.required ? '*' : ''}',
                            style: TextStyle(
                              fontSize: isMobile ? 14 : 16,
                              color: Colors.grey[600],
                            ),
                          ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios,
                  size: isMobile ? 16 : 18,
                  color: mainBlue,
                ),
              ],
            ),
          ),
        ),
        if (widget.selectedAgencia != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainBlue.withOpacity(0.1),
                    foregroundColor: mainBlue,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(vertical: isMobile ? 8 : 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  onPressed: () => _openMapView(),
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
              const SizedBox(width: 8),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: mainRed.withAlpha(25),
                  foregroundColor: mainRed,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(
                    vertical: isMobile ? 8 : 10,
                    horizontal: isMobile ? 12 : 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () => _clearSelection(),
                icon: Icon(Icons.clear, size: isMobile ? 16 : 18),
                label: Text(
                  'Limpiar',
                  style: TextStyle(
                    fontSize: isMobile ? 12 : 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _openAgenciaSelector() async {
    // Asegurar que las agencias estén cargadas
    if (!mounted) return;
    context.read<AgenciasCubit>().getAgencias();

    final result = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const AgenciasPage()));

    if (result != null && mounted) {
      widget.onAgenciaSelected(result);
    }
  }

  void _openMapView() {
    if (widget.selectedAgencia != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => AgenciaMapView(agencia: widget.selectedAgencia),
        ),
      );
    }
  }

  void _clearSelection() {
    widget.onAgenciaSelected(null);
  }
}
