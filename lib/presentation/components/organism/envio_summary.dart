import 'package:flutter/material.dart';

/// Un widget organismo que muestra un resumen detallado de la información
/// del remitente y del destinatario para la confirmación de un envío.
class EnvioSummary extends StatelessWidget {
  // Datos del Remitente
  final String remitenteNombre;
  final String remitenteDoc;
  final String remitenteCiudad;
  final String remitenteTelefono;
  final String remitenteEmail;

  // Datos del Destinatario
  final String destinatarioNombre;
  final String destinatarioDocumento;
  final String destinatarioUbicacion;
  final String destinatarioDireccion;
  final String destinatarioTelefono;
  final String destinatarioEmail;
  final String tipoEntrega;
  final String? agenciaInfo; // Opcional, solo para entrega en agencia
  final String contenido;
  final bool resguardo;
  final String? valorDeclarado; // Opcional, solo si hay resguardo

  const EnvioSummary({
    super.key,
    required this.remitenteNombre,
    required this.remitenteDoc,
    required this.remitenteCiudad,
    required this.remitenteTelefono,
    required this.remitenteEmail,
    required this.destinatarioNombre,
    required this.destinatarioDocumento,
    required this.destinatarioUbicacion,
    required this.destinatarioDireccion,
    required this.destinatarioTelefono,
    required this.destinatarioEmail,
    required this.tipoEntrega,
    this.agenciaInfo,
    required this.contenido,
    required this.resguardo,
    this.valorDeclarado,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Remitente',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildResumenItem('Nombre:', remitenteNombre),
          _buildResumenItem('Documento:', remitenteDoc),
          _buildResumenItem('Ciudad:', remitenteCiudad),
          _buildResumenItem('Teléfono:', remitenteTelefono),
          _buildResumenItem('Email:', remitenteEmail),
          const SizedBox(height: 20),
          Divider(height: 1, color: Colors.grey[400]),
          const SizedBox(height: 20),
          const Text(
            'Destinatario',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildResumenItem('Nombre:', destinatarioNombre),
          _buildResumenItem('Documento:', destinatarioDocumento),
          if (agenciaInfo ==
              null) // No mostrar ubicación si es entrega en agencia
            _buildResumenItem('Ubicación:', destinatarioUbicacion),
          _buildResumenItem('Dirección:', destinatarioDireccion),
          _buildResumenItem('Teléfono:', destinatarioTelefono),
          _buildResumenItem('Email:', destinatarioEmail),
          _buildResumenItem('Tipo de Entrega:', tipoEntrega),
          if (agenciaInfo != null) // Mostrar info de la agencia si existe
            _buildResumenItem('Agencia Seleccionada:', agenciaInfo!),
          _buildResumenItem('Contenido:', contenido),
          if (resguardo) ...[
            _buildResumenItem('Resguardo:', 'Sí'),
            _buildResumenItem(
              'Valor Declarado:',
              valorDeclarado ?? 'No especificado',
            ),
          ],
        ],
      ),
    );
  }

  /// Función auxiliar privada para construir cada fila del resumen.
  /// Al estar dentro de la clase, se mantiene encapsulada y ordenada.
  Widget _buildResumenItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black, fontSize: 16),
          children: [
            TextSpan(
              text: '$label ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value.isNotEmpty ? value : 'No especificado'),
          ],
        ),
      ),
    );
  }
}
