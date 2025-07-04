import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RoutingService {
  // APIs de routing como backup
  static const String _openRouteServiceKey =
      '5b3ce3597851110001cf6248e000d6aff88040449c9ee7d84888e1b1';
  static const String _graphHopperKey = 'fa6c0b2a-0c36-4a0f-a88c-8ed58fbb1c33';

  static bool _debugMode = false;

  static void _log(String message) {
    if (_debugMode) {
      print('[RoutingService] $message');
    }
  }

  /// Obtiene una ruta real entre dos puntos usando carreteras
  static Future<List<LatLng>?> getRoute(LatLng start, LatLng end) async {
    _log(
      'Iniciando obtención de ruta: ${start.latitude},${start.longitude} -> ${end.latitude},${end.longitude}',
    );

    // Intentar con OpenRouteService primero
    List<LatLng>? route = await _getRouteFromOpenRouteService(start, end);
    if (route != null) {
      _log(
        'Ruta obtenida exitosamente con OpenRouteService: ${route.length} puntos',
      );
      return route;
    }

    // Si falla, intentar con GraphHopper
    route = await _getRouteFromGraphHopper(start, end);
    if (route != null) {
      _log(
        'Ruta obtenida exitosamente con GraphHopper: ${route.length} puntos',
      );
      return route;
    }

    // Si ambos fallan, intentar con OSRM (gratuito, sin API key)
    route = await _getRouteFromOSRM(start, end);
    if (route != null) {
      _log('Ruta obtenida exitosamente con OSRM: ${route.length} puntos');
      return route;
    }

    _log('No se pudo obtener ruta de ningún proveedor');
    return null;
  }

  /// Obtiene información de ruta (distancia y tiempo)
  static Future<Map<String, dynamic>?> getRouteInfo(
    LatLng start,
    LatLng end,
  ) async {
    _log('Obteniendo información de ruta');

    // Intentar con OpenRouteService primero
    Map<String, dynamic>? info = await _getRouteInfoFromOpenRouteService(
      start,
      end,
    );
    if (info != null) {
      _log('Info de ruta obtenida con OpenRouteService');
      return info;
    }

    // Si falla, intentar con GraphHopper
    info = await _getRouteInfoFromGraphHopper(start, end);
    if (info != null) {
      _log('Info de ruta obtenida con GraphHopper');
      return info;
    }

    // Si falla, intentar con OSRM
    info = await _getRouteInfoFromOSRM(start, end);
    if (info != null) {
      _log('Info de ruta obtenida con OSRM');
      return info;
    }

    _log('No se pudo obtener información de ruta de ningún proveedor');
    return null;
  }

  // OpenRouteService implementation
  static Future<List<LatLng>?> _getRouteFromOpenRouteService(
    LatLng start,
    LatLng end,
  ) async {
    try {
      final url = Uri.parse(
        'https://api.openrouteservice.org/v2/directions/driving-car',
      );

      final body = jsonEncode({
        'coordinates': [
          [start.longitude, start.latitude],
          [end.longitude, end.latitude],
        ],
        'format': 'geojson',
        'radiuses': [1000, 1000],
        'instructions': false,
      });

      _log('Enviando request a OpenRouteService: $url');

      final response = await http
          .post(
            url,
            headers: {
              'Accept':
                  'application/json, application/geo+json, application/gpx+xml, img/png; charset=utf-8',
              'Authorization': _openRouteServiceKey,
              'Content-Type': 'application/json',
            },
            body: body,
          )
          .timeout(Duration(seconds: 10));

      _log('OpenRouteService response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['features'] != null && data['features'].isNotEmpty) {
          final coordinates =
              data['features'][0]['geometry']['coordinates'] as List;

          return coordinates.map<LatLng>((coord) {
            return LatLng(coord[1].toDouble(), coord[0].toDouble());
          }).toList();
        }
      } else {
        _log(
          'OpenRouteService error: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      _log('OpenRouteService exception: $e');
    }

    return null;
  }

  static Future<Map<String, dynamic>?> _getRouteInfoFromOpenRouteService(
    LatLng start,
    LatLng end,
  ) async {
    try {
      final url = Uri.parse(
        'https://api.openrouteservice.org/v2/directions/driving-car',
      );

      final body = jsonEncode({
        'coordinates': [
          [start.longitude, start.latitude],
          [end.longitude, end.latitude],
        ],
        'format': 'json',
        'instructions': false,
      });

      final response = await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': _openRouteServiceKey,
              'Content-Type': 'application/json',
            },
            body: body,
          )
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final summary = route['summary'];

          return {
            'distance': summary['distance'].toDouble(),
            'duration': summary['duration'].toDouble(),
          };
        }
      }
    } catch (e) {
      _log('OpenRouteService info exception: $e');
    }

    return null;
  }

  // GraphHopper implementation
  static Future<List<LatLng>?> _getRouteFromGraphHopper(
    LatLng start,
    LatLng end,
  ) async {
    try {
      final url = Uri.parse(
        'https://graphhopper.com/api/1/route'
        '?point=${start.latitude},${start.longitude}'
        '&point=${end.latitude},${end.longitude}'
        '&vehicle=car'
        '&key=$_graphHopperKey',
      );

      _log('Enviando request a GraphHopper: $url');

      final response = await http.get(url).timeout(Duration(seconds: 10));
      _log('GraphHopper response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['paths'] != null && data['paths'].isNotEmpty) {
          final path = data['paths'][0];
          final points = path['points'];

          // Decodificar polyline de GraphHopper
          return _decodePolyline(points);
        }
      } else {
        _log('GraphHopper error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      _log('GraphHopper exception: $e');
    }

    return null;
  }

  static Future<Map<String, dynamic>?> _getRouteInfoFromGraphHopper(
    LatLng start,
    LatLng end,
  ) async {
    try {
      final url = Uri.parse(
        'https://graphhopper.com/api/1/route'
        '?point=${start.latitude},${start.longitude}'
        '&point=${end.latitude},${end.longitude}'
        '&vehicle=car'
        '&key=$_graphHopperKey',
      );

      final response = await http.get(url).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['paths'] != null && data['paths'].isNotEmpty) {
          final path = data['paths'][0];

          return {
            'distance': path['distance'].toDouble(),
            'duration':
                (path['time'] / 1000).toDouble(), // GraphHopper devuelve en ms
          };
        }
      }
    } catch (e) {
      _log('GraphHopper info exception: $e');
    }

    return null;
  }

  // OSRM implementation (gratuito, sin API key)
  static Future<List<LatLng>?> _getRouteFromOSRM(
    LatLng start,
    LatLng end,
  ) async {
    try {
      final url = Uri.parse(
        'http://router.project-osrm.org/route/v1/driving/'
        '${start.longitude},${start.latitude};${end.longitude},${end.latitude}'
        '?overview=full&geometries=geojson',
      );

      _log('Enviando request a OSRM: $url');

      final response = await http.get(url).timeout(Duration(seconds: 10));
      _log('OSRM response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final coordinates = route['geometry']['coordinates'] as List;

          return coordinates.map<LatLng>((coord) {
            return LatLng(coord[1].toDouble(), coord[0].toDouble());
          }).toList();
        }
      } else {
        _log('OSRM error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      _log('OSRM exception: $e');
    }

    return null;
  }

  static Future<Map<String, dynamic>?> _getRouteInfoFromOSRM(
    LatLng start,
    LatLng end,
  ) async {
    try {
      final url = Uri.parse(
        'http://router.project-osrm.org/route/v1/driving/'
        '${start.longitude},${start.latitude};${end.longitude},${end.latitude}'
        '?overview=false',
      );

      final response = await http.get(url).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];

          return {
            'distance': route['distance'].toDouble(),
            'duration': route['duration'].toDouble(),
          };
        }
      }
    } catch (e) {
      _log('OSRM info exception: $e');
    }

    return null;
  }

  // Decodificador de polyline para GraphHopper
  static List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return points;
  }

  /// Formatea la distancia para mostrar
  static String formatDistance(double distanceInMeters) {
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.round()}m';
    } else {
      return '${(distanceInMeters / 1000).toStringAsFixed(1)}km';
    }
  }

  /// Formatea el tiempo para mostrar
  static String formatDuration(double durationInSeconds) {
    final duration = Duration(seconds: durationInSeconds.round());

    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}min';
    } else {
      return '${duration.inMinutes}min';
    }
  }

  /// Habilita o deshabilita el modo debug
  static void setDebugMode(bool enabled) {
    _debugMode = enabled;
  }
}
