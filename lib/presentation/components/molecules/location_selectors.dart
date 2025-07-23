import 'package:flutter/material.dart';

/// Un widget molécula que muestra los selectores de Estado y Municipio.
class LocationSelectors extends StatelessWidget {
  /// El mapa del estado seleccionado, para mostrar su nombre.
  final Map<String, dynamic>? selectedEstado;

  /// El mapa del municipio seleccionado, para mostrar su nombre.
  final Map<String, dynamic>? selectedMunicipio;

  /// La función que se llamará cuando se toque el selector de estado.
  final VoidCallback onTapEstado;

  /// La función que se llamará cuando se toque el selector de municipio.
  final VoidCallback onTapMunicipio;

  const LocationSelectors({
    super.key,
    required this.selectedEstado,
    required this.selectedMunicipio,
    required this.onTapEstado,
    required this.onTapMunicipio,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Selector de Estado
        _buildSelector(
          context: context,
          label: selectedEstado?['nombre'] ?? 'Seleccionar Estado*',
          onTap: onTapEstado,
          isSelected: selectedEstado != null,
        ),
        const SizedBox(height: 15),

        // Selector de Municipio (solo aparece si se ha seleccionado un estado)
        if (selectedEstado != null)
          _buildSelector(
            context: context,
            label: selectedMunicipio?['nombre'] ?? 'Seleccionar Municipio*',
            onTap: onTapMunicipio,
            isSelected: selectedMunicipio != null,
          ),
      ],
    );
  }

  // Función auxiliar para no repetir el código de cada botón selector
  Widget _buildSelector({
    required BuildContext context,
    required String label,
    required VoidCallback onTap,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF413D60)),
          borderRadius: BorderRadius.circular(8.0), // Borde más redondeado
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF413D60) : Colors.grey[700],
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
    );
  }
}
