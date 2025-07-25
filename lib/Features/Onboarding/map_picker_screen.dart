import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

class MapPickerScreen extends StatefulWidget {
  final LatLng initialPosition;
  const MapPickerScreen({Key? key, required this.initialPosition})
    : super(key: key);

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  late LatLng _pickedLocation;
  late final MapController _mapController;
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchSuggestions = [];
  bool _isSearching = false;
  Timer? _searchTimer;
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _pickedLocation = widget.initialPosition;
    _mapController = MapController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchTimer?.cancel();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _searchLocation(String query) async {
    if (query.trim().length < 3) {
      setState(() {
        _searchSuggestions = [];
        _showSuggestions = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      // Usar Nominatim para geocoding (Venezuela enfocado)
      final encodedQuery = Uri.encodeComponent(query);
      final url =
          'https://nominatim.openstreetmap.org/search?'
          'q=$encodedQuery'
          '&format=json'
          '&addressdetails=1'
          '&limit=8'
          '&countrycodes=ve'
          '&viewbox=-73.3,-0.7,-59.8,12.2'
          '&bounded=1'
          '&accept-language=es';

      final response = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': 'MRW-App/1.0 (Flutter)'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> results = json.decode(response.body);

        setState(() {
          _searchSuggestions =
              results
                  .map(
                    (result) => {
                      'display_name': result['display_name'] as String,
                      'lat': double.parse(result['lat']),
                      'lon': double.parse(result['lon']),
                      'type': result['type'] ?? 'place',
                      'importance': result['importance'] ?? 0.0,
                    },
                  )
                  .toList();
          _showSuggestions = _searchSuggestions.isNotEmpty;
          _isSearching = false;
        });
      } else {
        setState(() {
          _searchSuggestions = [];
          _showSuggestions = false;
          _isSearching = false;
        });
      }
    } catch (e) {
      print('Error searching location: $e');
      setState(() {
        _searchSuggestions = [];
        _showSuggestions = false;
        _isSearching = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 500), () {
      _searchLocation(value);
    });
  }

  void _selectSuggestion(Map<String, dynamic> suggestion) {
    final newLocation = LatLng(suggestion['lat'], suggestion['lon']);

    setState(() {
      _pickedLocation = newLocation;
      _searchController.text = suggestion['display_name'];
      _showSuggestions = false;
      _searchFocusNode.unfocus();
    });

    // Animar el mapa a la nueva ubicación
    _mapController.move(newLocation, 16.0);
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchSuggestions = [];
      _showSuggestions = false;
    });
  }

  void _getCurrentLocation() async {
    try {
      // Esta función podría implementarse usando Geolocator si se necesita
      // Por ahora, enfocamos en Venezuela central
      final venezuelaCenter = LatLng(10.4806, -66.9036);
      setState(() {
        _pickedLocation = venezuelaCenter;
      });
      _mapController.move(venezuelaCenter, 10.0);
    } catch (e) {
      print('Error getting current location: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF413D60),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Volver',
        ),
        title: Row(
          children: [
            const Icon(Icons.location_on, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            const Text(
              'Selecciona tu ubicación',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.white, size: 20),
            onPressed: _getCurrentLocation,
            tooltip: 'Mi ubicación',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Mapa
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _pickedLocation,
              initialZoom: 16,
              onPositionChanged: (pos, _) {
                setState(() {
                  _pickedLocation = pos.center;
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.example.mrw_app_clientes',
              ),
            ],
          ),

          // Pin central
          Align(
            alignment: Alignment.center,
            child: Icon(Icons.location_pin, size: 48, color: Colors.red),
          ),

          // Barra de búsqueda
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: _onSearchChanged,
                    onTap: () {
                      if (_searchSuggestions.isNotEmpty) {
                        setState(() {
                          _showSuggestions = true;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Buscar ubicación en Venezuela...',
                      prefixIcon:
                          _isSearching
                              ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFF413D60),
                                    ),
                                  ),
                                ),
                              )
                              : const Icon(
                                Icons.search,
                                color: Color(0xFF413D60),
                              ),
                      suffixIcon:
                          _searchController.text.isNotEmpty
                              ? IconButton(
                                icon: const Icon(
                                  Icons.clear,
                                  color: Colors.grey,
                                ),
                                onPressed: _clearSearch,
                              )
                              : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),

                // Lista de sugerencias
                if (_showSuggestions && _searchSuggestions.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    constraints: const BoxConstraints(maxHeight: 300),
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: _searchSuggestions.length,
                      itemBuilder: (context, index) {
                        final suggestion = _searchSuggestions[index];
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            _getIconForType(suggestion['type']),
                            color: const Color(0xFF413D60),
                            size: 20,
                          ),
                          title: Text(
                            suggestion['display_name'],
                            style: const TextStyle(fontSize: 14),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => _selectSuggestion(suggestion),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // Botón de selección
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF413D60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: () {
                Navigator.of(context).pop(_pickedLocation);
              },
              child: const Text(
                'Seleccionar ubicación',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'city':
      case 'town':
      case 'village':
        return Icons.location_city;
      case 'road':
      case 'street':
      case 'highway':
        return Icons.route;
      case 'building':
      case 'house':
        return Icons.business;
      case 'amenity':
        return Icons.place;
      default:
        return Icons.location_on;
    }
  }
}
