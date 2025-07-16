import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/utils/routing_service.dart';
import '../../core/utils/alert_service.dart';

class AgenciaMapView extends StatefulWidget {
  final dynamic agencia;

  const AgenciaMapView({Key? key, required this.agencia}) : super(key: key);

  @override
  State<AgenciaMapView> createState() => _AgenciaMapViewState();
}

class _AgenciaMapViewState extends State<AgenciaMapView> {
  late MapController _mapController;
  LatLng? _agenciaLocation;
  LatLng? _currentLocation;
  List<LatLng>? _routePoints;
  bool _loadingLocation = false;
  bool _loadingRoute = false;
  String? _distanceText;
  String? _durationText;
  final Distance _distance = Distance();

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _parseAgenciaLocation();
    _getCurrentLocation();
    RoutingService.setDebugMode(false);
  }

  void _parseAgenciaLocation() {
    try {
      double? lat, lng;

      if (widget.agencia['latitud'] != null &&
          widget.agencia['longitud'] != null) {
        lat = double.tryParse(widget.agencia['latitud'].toString());
        lng = double.tryParse(widget.agencia['longitud'].toString());
      } else if (widget.agencia['lat'] != null &&
          widget.agencia['lng'] != null) {
        lat = double.tryParse(widget.agencia['lat'].toString());
        lng = double.tryParse(widget.agencia['lng'].toString());
      } else if (widget.agencia['latitude'] != null &&
          widget.agencia['longitude'] != null) {
        lat = double.tryParse(widget.agencia['latitude'].toString());
        lng = double.tryParse(widget.agencia['longitude'].toString());
      }

      if (lat != null && lng != null && lat != 0 && lng != 0) {
        _agenciaLocation = LatLng(lat, lng);
      } else {
        _agenciaLocation = LatLng(10.4806, -66.9036);
      }
    } catch (e) {
      _agenciaLocation = LatLng(10.4806, -66.9036);
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _loadingLocation = true;
    });

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _loadingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _loadingLocation = false;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _loadingLocation = false;
      });

      if (_agenciaLocation != null && _currentLocation != null) {
        await _getRealRoute();
        _fitBothLocations();
      }
    } catch (e) {
      setState(() {
        _loadingLocation = false;
      });
    }
  }

  Future<void> _getRealRoute() async {
    if (_currentLocation == null || _agenciaLocation == null) return;

    setState(() {
      _loadingRoute = true;
      _routePoints = null;
    });

    try {
      final routePoints = await RoutingService.getRoute(
        _currentLocation!,
        _agenciaLocation!,
      );

      final routeInfo = await RoutingService.getRouteInfo(
        _currentLocation!,
        _agenciaLocation!,
      );

      setState(() {
        _routePoints = routePoints;
        _loadingRoute = false;

        if (routeInfo != null) {
          _distanceText = RoutingService.formatDistance(routeInfo['distance']);
          _durationText = RoutingService.formatDuration(routeInfo['duration']);
        } else {
          _calculateDirectDistance();
        }
      });

      if (routePoints == null && mounted) {
        AlertService.showWarning(
          context,
          message:
              'No se pudo obtener ruta por carreteras. Mostrando línea directa.',
          title: 'Ruta Aproximada',
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      setState(() {
        _loadingRoute = false;
      });
      _calculateDirectDistance();

      if (mounted) {
        AlertService.showError(
          context,
          message: 'Error al obtener ruta: $e',
          title: 'Error de Navegación',
          duration: const Duration(seconds: 4),
        );
      }
    }
  }

  void _calculateDirectDistance() {
    if (_currentLocation != null && _agenciaLocation != null) {
      final distanceInMeters = _distance.as(
        LengthUnit.Meter,
        _currentLocation!,
        _agenciaLocation!,
      );

      setState(() {
        _distanceText = RoutingService.formatDistance(distanceInMeters);
        _durationText = null;
      });
    }
  }

  void _fitBothLocations() {
    if (_currentLocation != null && _agenciaLocation != null) {
      List<LatLng> allPoints = [_currentLocation!, _agenciaLocation!];

      if (_routePoints != null && _routePoints!.isNotEmpty) {
        allPoints.addAll(_routePoints!);
      }

      final bounds = LatLngBounds.fromPoints(allPoints);

      final expandedBounds = LatLngBounds(
        LatLng(bounds.south - 0.005, bounds.west - 0.005),
        LatLng(bounds.north + 0.005, bounds.east + 0.005),
      );

      _mapController.fitCamera(CameraFit.bounds(bounds: expandedBounds));
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color mainBlue = const Color(0xFF413D60);
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600 && screenWidth < 1024;
    final isDesktop = screenWidth >= 1024;

    final double horizontalPadding = isDesktop ? 32 : (isTablet ? 24 : 16);
    final double titleSize = isDesktop ? 24 : (isTablet ? 20 : 18);
    final double cardPadding = isDesktop ? 24 : (isTablet ? 20 : 16);

    return Scaffold(
      backgroundColor: Colors.grey[100],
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
            const Icon(Icons.map, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            Text(
              'Ubicación de Agencia',
              style: TextStyle(
                color: Colors.white,
                fontSize: titleSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          if (_loadingLocation || _loadingRoute)
            Container(
              margin: EdgeInsets.only(right: horizontalPadding),
              width: 20,
              height: 20,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
        ],
      ),
      body:
          isDesktop
              ? _buildDesktopLayout(context, mainBlue, cardPadding)
              : _buildMobileLayout(context, mainBlue, cardPadding),
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    Color mainBlue,
    double cardPadding,
  ) {
    return Row(
      children: [
        Container(
          width: 400,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(25),
                blurRadius: 8,
                offset: const Offset(2, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildAgencyInfo(mainBlue, cardPadding, true),
              const Divider(height: 1),
              Expanded(child: _buildActionButtons(mainBlue, cardPadding, true)),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
            child: _buildMap(),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    Color mainBlue,
    double cardPadding,
  ) {
    return Column(
      children: [
        _buildAgencyInfo(mainBlue, cardPadding, false),
        Expanded(child: _buildMap()),
        _buildActionButtons(mainBlue, cardPadding, false),
      ],
    );
  }

  Widget _buildAgencyInfo(Color mainBlue, double cardPadding, bool isDesktop) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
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
                  size: isDesktop ? 24 : 20,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  widget.agencia['nombre'] ?? 'Agencia sin nombre',
                  style: TextStyle(
                    fontSize: isDesktop ? 18 : 16,
                    fontWeight: FontWeight.bold,
                    color: mainBlue,
                  ),
                ),
              ),
            ],
          ),
          if (widget.agencia['direccion'] != null) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.location_on,
                  size: isDesktop ? 18 : 16,
                  color: mainBlue.withOpacity(0.7),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    widget.agencia['direccion'].toString(),
                    style: TextStyle(
                      fontSize: isDesktop ? 15 : 14,
                      color: Colors.grey[700],
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (_distanceText != null || _durationText != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: mainBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: mainBlue.withAlpha(51)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.route,
                        color: mainBlue,
                        size: isDesktop ? 20 : 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Información de Ruta',
                        style: TextStyle(
                          fontSize: isDesktop ? 16 : 14,
                          fontWeight: FontWeight.bold,
                          color: mainBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_distanceText != null)
                    Row(
                      children: [
                        Icon(
                          Icons.straighten,
                          size: isDesktop ? 16 : 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Distancia: $_distanceText',
                          style: TextStyle(
                            fontSize: isDesktop ? 14 : 13,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  if (_durationText != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: isDesktop ? 16 : 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Tiempo estimado: $_durationText',
                          style: TextStyle(
                            fontSize: isDesktop ? 14 : 13,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_loadingRoute) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(mainBlue),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Calculando ruta por carreteras...',
                          style: TextStyle(
                            fontSize: isDesktop ? 13 : 12,
                            color: mainBlue,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (!_loadingRoute &&
                      (_routePoints != null || _distanceText != null)) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          _routePoints != null ? Icons.route : Icons.straighten,
                          size: isDesktop ? 14 : 12,
                          color:
                              _routePoints != null
                                  ? Colors.green
                                  : Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _routePoints != null
                                ? 'Ruta por carreteras (${_routePoints!.length} puntos)'
                                : 'Distancia directa (sin carreteras)',
                            style: TextStyle(
                              fontSize: isDesktop ? 12 : 11,
                              color:
                                  _routePoints != null
                                      ? Colors.green
                                      : Colors.orange,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMap() {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child:
          _agenciaLocation == null
              ? _buildNoLocationWidget()
              : FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _agenciaLocation!,
                  initialZoom: 15.0,
                  minZoom: 5.0,
                  maxZoom: 18.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
                    subdomains: const ['a', 'b', 'c', 'd'],
                    userAgentPackageName: 'com.example.mrw_app_clientes',
                    maxZoom: 18,
                  ),
                  if (_routePoints != null && _routePoints!.isNotEmpty)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: _routePoints!,
                          color: const Color(0xFF4285F4),
                          strokeWidth: 4.0,
                        ),
                      ],
                    ),
                  if (_routePoints == null &&
                      _currentLocation != null &&
                      _agenciaLocation != null)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: [_currentLocation!, _agenciaLocation!],
                          color: Colors.red,
                          strokeWidth: 3.0,
                          pattern: StrokePattern.dashed(segments: [8, 4]),
                        ),
                      ],
                    ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _agenciaLocation!,
                        width: 60,
                        height: 60,
                        alignment: Alignment.center,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(76),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.store,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                      if (_currentLocation != null)
                        Marker(
                          point: _currentLocation!,
                          width: 50,
                          height: 50,
                          alignment: Alignment.center,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(76),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.my_location,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
    );
  }

  Widget _buildNoLocationWidget() {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_off,
            size: isDesktop ? 80 : 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Ubicación no disponible',
            style: TextStyle(
              fontSize: isDesktop ? 18 : 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF413D60),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No se encontraron coordenadas para esta agencia',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isDesktop ? 15 : 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    Color mainBlue,
    double cardPadding,
    bool isDesktop,
  ) {
    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: isDesktop ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (isDesktop) ...[
            _buildButton(
              'Centrar Agencia',
              Icons.center_focus_strong,
              mainBlue,
              () {
                if (_agenciaLocation != null) {
                  _mapController.move(_agenciaLocation!, 16.0);
                }
              },
              isDesktop,
            ),
            const SizedBox(height: 12),
            _buildButton(
              _loadingLocation ? 'Ubicando...' : 'Mi Ubicación',
              _loadingLocation ? null : Icons.my_location,
              Colors.blue,
              _loadingLocation ? null : _getCurrentLocation,
              isDesktop,
              isLoading: _loadingLocation,
            ),
            if (_currentLocation != null && _agenciaLocation != null) ...[
              const SizedBox(height: 12),
              _buildButton(
                'Ver Ruta Completa',
                Icons.zoom_out_map,
                Colors.green,
                _fitBothLocations,
                isDesktop,
              ),
              const SizedBox(height: 8),
              _buildButton(
                'Recalcular Ruta',
                Icons.refresh,
                Colors.blue,
                _loadingRoute ? null : _getRealRoute,
                isDesktop,
                isLoading: _loadingRoute,
              ),
            ],
            const SizedBox(height: 16),
            _buildButton(
              'Seleccionar esta agencia',
              Icons.check,
              null,
              () => Navigator.of(context).pop(widget.agencia),
              isDesktop,
              isOutlined: true,
              outlineColor: mainBlue,
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: _buildButton(
                    'Centrar Agencia',
                    Icons.center_focus_strong,
                    mainBlue,
                    () {
                      if (_agenciaLocation != null) {
                        _mapController.move(_agenciaLocation!, 16.0);
                      }
                    },
                    isDesktop,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildButton(
                    _loadingLocation ? 'Ubicando...' : 'Mi Ubicación',
                    _loadingLocation ? null : Icons.my_location,
                    Colors.blue,
                    _loadingLocation ? null : _getCurrentLocation,
                    isDesktop,
                    isLoading: _loadingLocation,
                  ),
                ),
              ],
            ),
            if (_currentLocation != null && _agenciaLocation != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildButton(
                      'Ver Ruta Completa',
                      Icons.zoom_out_map,
                      Colors.green,
                      _fitBothLocations,
                      isDesktop,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildButton(
                      'Recalcular',
                      Icons.refresh,
                      Colors.blue,
                      _loadingRoute ? null : _getRealRoute,
                      isDesktop,
                      isLoading: _loadingRoute,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            _buildButton(
              'Seleccionar esta agencia',
              Icons.check,
              null,
              () => Navigator.of(context).pop(widget.agencia),
              isDesktop,
              isOutlined: true,
              outlineColor: const Color(0xFF413D60),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildButton(
    String text,
    IconData? icon,
    Color? backgroundColor,
    VoidCallback? onPressed,
    bool isDesktop, {
    bool isLoading = false,
    bool isOutlined = false,
    Color? outlineColor,
  }) {
    final double buttonHeight = isDesktop ? 48 : 44;
    final double fontSize = isDesktop ? 16 : 14;

    if (isOutlined) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: outlineColor,
          side: BorderSide(color: outlineColor!, width: 2),
          padding: EdgeInsets.symmetric(
            horizontal: 24,
            vertical: buttonHeight / 4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: Size(double.infinity, buttonHeight),
        ),
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(
          text,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
        ),
      );
    }

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: buttonHeight / 4,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: Size(double.infinity, buttonHeight),
      ),
      onPressed: onPressed,
      icon:
          isLoading
              ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
              : Icon(icon),
      label: Text(
        text,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
      ),
    );
  }
}
