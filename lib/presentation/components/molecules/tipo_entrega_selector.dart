import 'package:flutter/material.dart';

/// Un widget molécula que muestra las opciones de tipo de entrega
/// (Agencia, Domicilio) usando RadioListTile.
class TipoEntregaSelector extends StatelessWidget {
  /// El valor actualmente seleccionado (ej: 0 para Agencia, 1 para Domicilio).
  final int groupValue;

  /// La función callback que se ejecuta cuando el usuario selecciona una nueva opción.
  final ValueChanged<int?> onChanged;

  const TipoEntregaSelector({
    super.key,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Usamos un Card para mantener el mismo estilo visual que tenía antes.
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tipo de entrega',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            // El LayoutBuilder mantiene la lógica responsiva.
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 500) {
                  // Vista para móviles (apilado)
                  return Column(children: _buildRadioTiles());
                } else {
                  // Vista para pantallas más grandes (en fila)
                  return Row(
                    children: [
                      Flexible(child: _buildRadioTiles()[0]),
                      Flexible(child: _buildRadioTiles()[1]),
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

  // Pequeña función auxiliar para no repetir el código de los RadioListTile
  List<Widget> _buildRadioTiles() {
    return [
      RadioListTile<int>(
        value: 0,
        groupValue: groupValue,
        onChanged: onChanged,
        title: const Text('Entrega en Agencia'),
        activeColor: const Color(0xFF413D60),
      ),
      RadioListTile<int>(
        value: 1,
        groupValue: groupValue,
        onChanged: onChanged,
        title: const Text('Entrega en Domicilio'),
        activeColor: const Color(0xFF413D60),
      ),
    ];
  }
}
