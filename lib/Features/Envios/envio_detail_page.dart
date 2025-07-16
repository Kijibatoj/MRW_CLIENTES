import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/envio_externo.dart';
import '../../core/utils/responsive_utils.dart';
import '../../core/utils/alert_service.dart';

class EnvioDetailPage extends StatefulWidget {
  final EnvioExterno envio;

  const EnvioDetailPage({Key? key, required this.envio}) : super(key: key);

  @override
  State<EnvioDetailPage> createState() => _EnvioDetailPageState();
}

class _EnvioDetailPageState extends State<EnvioDetailPage> {
  final Color mainBlue = const Color(0xFF413D60);
  final Color mainRed = Colors.red;

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    AlertService.showSuccess(
      context,
      message: '$label copiado al portapapeles',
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

  List<Map<String, dynamic>> _getTrackingSteps() {
    final steps = [
      {
        'title': 'Procesando',
        'subtitle': 'Envío registrado en el sistema',
        'icon': Icons.receipt_long,
        'isCompleted': true,
      },
      {
        'title': 'Entrada Plataforma',
        'subtitle': 'Envío recibido en centro de distribución',
        'icon': Icons.warehouse,
        'isCompleted': _isStatusCompleted('entrada plataforma'),
      },
      {
        'title': 'Salida Plataforma',
        'subtitle': 'Envío en camino al destino',
        'icon': Icons.local_shipping,
        'isCompleted': _isStatusCompleted('salida plataforma'),
      },
      {
        'title': 'Entregado',
        'subtitle': 'Envío entregado al destinatario',
        'icon': Icons.check_circle,
        'isCompleted': _isStatusCompleted('entregado'),
      },
    ];

    return steps;
  }

  bool _isStatusCompleted(String targetStatus) {
    final currentStatus =
        widget.envio.envioEstatus?.estatus.toLowerCase() ?? '';

    const statusOrder = [
      'procesando',
      'entrada plataforma',
      'salida plataforma',
      'entregado',
    ];

    final currentIndex = statusOrder.indexOf(currentStatus);
    final targetIndex = statusOrder.indexOf(targetStatus);

    return currentIndex >= targetIndex;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);
    final padding = ResponsiveUtils.getResponsivePadding(context);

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
              Icons.info_outline,
              color: Colors.white,
              size: isMobile ? 20 : 24,
            ),
            const SizedBox(width: 8),
            Text(
              'Detalle del Envío',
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
            icon: const Icon(Icons.share, color: Colors.white, size: 22),
            tooltip: 'Compartir',
            onPressed: () {
              _copyToClipboard(widget.envio.nroEnvio, 'Número de envío');
            },
          ),
        ],
      ),
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con número de envío y estado
            _buildHeaderCard(isMobile, spacing),

            SizedBox(height: spacing),

            // Seguimiento del envío
            _buildTrackingCard(isMobile, spacing),

            SizedBox(height: spacing),

            // Información del envío
            _buildEnvioInfoCard(isMobile, spacing),

            SizedBox(height: spacing),

            // Información del destinatario
            _buildDestinatarioCard(isMobile, spacing),

            SizedBox(height: spacing),

            // Información del remitente
            _buildRemitenteCard(isMobile, spacing),

            SizedBox(height: spacing * 2),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(bool isMobile, double spacing) {
    final statusColor = _getStatusColor(widget.envio.envioEstatus?.estatus);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [mainBlue, mainBlue.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Número de Envío',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: isMobile ? 12 : 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap:
                            () => _copyToClipboard(
                              widget.envio.nroEnvio,
                              'Número de envío',
                            ),
                        child: Row(
                          children: [
                            Text(
                              widget.envio.nroEnvio,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isMobile ? 18 : 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.copy,
                              color: Colors.white.withOpacity(0.7),
                              size: 16,
                            ),
                          ],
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
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.5)),
                  ),
                  child: Text(
                    widget.envio.envioEstatus?.estatus ?? 'Sin estado',
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              'ID: ${widget.envio.envioId}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: isMobile ? 12 : 14,
              ),
            ),

            if (widget.envio.fechaEntrega != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.event_available,
                    color: Colors.white.withOpacity(0.8),
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Entregado: ${_formatDate(widget.envio.fechaEntrega!)}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: isMobile ? 12 : 14,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingCard(bool isMobile, double spacing) {
    final trackingSteps = _getTrackingSteps();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timeline, color: mainBlue, size: isMobile ? 20 : 24),
                const SizedBox(width: 8),
                Text(
                  'Seguimiento del Envío',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: mainBlue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Timeline de seguimiento
            for (int i = 0; i < trackingSteps.length; i++) ...[
              _buildTrackingStep(
                trackingSteps[i],
                i,
                trackingSteps.length,
                isMobile,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingStep(
    Map<String, dynamic> step,
    int index,
    int totalSteps,
    bool isMobile,
  ) {
    final isCompleted = step['isCompleted'] as bool;
    final isLast = index == totalSteps - 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline indicator
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isCompleted ? Colors.green : Colors.grey[300],
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted ? Colors.green : Colors.grey[400]!,
                  width: 2,
                ),
              ),
              child: Icon(
                step['icon'] as IconData,
                color: isCompleted ? Colors.white : Colors.grey[600],
                size: 16,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isCompleted ? Colors.green : Colors.grey[300],
              ),
          ],
        ),

        const SizedBox(width: 12),

        // Step content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step['title'] as String,
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    fontWeight: FontWeight.w600,
                    color: isCompleted ? Colors.green : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  step['subtitle'] as String,
                  style: TextStyle(
                    fontSize: isMobile ? 12 : 14,
                    color: Colors.grey[600],
                  ),
                ),
                if (!isLast) const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEnvioInfoCard(bool isMobile, double spacing) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: mainBlue,
                  size: isMobile ? 20 : 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Información del Envío',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: mainBlue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _buildInfoRow(
              'Fecha de Envío',
              _formatDate(widget.envio.fecha),
              Icons.calendar_today,
              isMobile,
            ),

            if (widget.envio.descripcion != null &&
                widget.envio.descripcion!.isNotEmpty)
              _buildInfoRow(
                'Descripción',
                widget.envio.descripcion!,
                Icons.description,
                isMobile,
              ),

            if (widget.envio.agenciaRecepId != null)
              _buildInfoRow(
                'Agencia de Recepción',
                'Agencia #${widget.envio.agenciaRecepId}',
                Icons.store,
                isMobile,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDestinatarioCard(bool isMobile, double spacing) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  color: mainBlue,
                  size: isMobile ? 20 : 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Destinatario',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: mainBlue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            if (widget.envio.nombreRecep != null)
              _buildInfoRow(
                'Nombre',
                widget.envio.nombreRecep!,
                Icons.person,
                isMobile,
              ),

            if (widget.envio.dniRecep != null)
              _buildInfoRow(
                'Documento',
                '${widget.envio.tipoDniRecep ?? 'V'}-${widget.envio.dniRecep}',
                Icons.badge,
                isMobile,
              ),

            if (widget.envio.tlfRecep != null)
              _buildInfoRow(
                'Teléfono',
                widget.envio.tlfRecep!,
                Icons.phone,
                isMobile,
                copyable: true,
              ),

            if (widget.envio.emailRecep != null)
              _buildInfoRow(
                'Email',
                widget.envio.emailRecep!,
                Icons.email,
                isMobile,
                copyable: true,
              ),

            if (widget.envio.direccion != null)
              _buildInfoRow(
                'Dirección',
                widget.envio.direccion!,
                Icons.location_on,
                isMobile,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRemitenteCard(bool isMobile, double spacing) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.send_outlined,
                  color: mainBlue,
                  size: isMobile ? 20 : 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Remitente',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: mainBlue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            if (widget.envio.nombreEmisor != null)
              _buildInfoRow(
                'Nombre',
                widget.envio.nombreEmisor!,
                Icons.person,
                isMobile,
              ),

            if (widget.envio.dniEmisor != null)
              _buildInfoRow(
                'Documento',
                '${widget.envio.tipoDniEmisor ?? 'V'}-${widget.envio.dniEmisor}',
                Icons.badge,
                isMobile,
              ),

            if (widget.envio.tlfEmisor != null)
              _buildInfoRow(
                'Teléfono',
                widget.envio.tlfEmisor!,
                Icons.phone,
                isMobile,
                copyable: true,
              ),

            if (widget.envio.emailEmisor != null)
              _buildInfoRow(
                'Email',
                widget.envio.emailEmisor!,
                Icons.email,
                isMobile,
                copyable: true,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value,
    IconData icon,
    bool isMobile, {
    bool copyable = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isMobile ? 12 : 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: copyable ? () => _copyToClipboard(value, label) : null,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          value,
                          style: TextStyle(
                            fontSize: isMobile ? 14 : 16,
                            color: copyable ? mainBlue : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (copyable)
                        Icon(
                          Icons.copy,
                          size: 16,
                          color: mainBlue.withOpacity(0.7),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }
}
