import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';
part 'tracking_state.dart';

class TrackingCubit extends Cubit<TrackingState> {
  TrackingCubit() : super(TrackingInitial());

  Future<void> getTrackingInfo(String trackingNumber) async {
    emit(TrackingLoading());
    try {
      final apiUrl = 'https://gestor.serviciosexpresos.com/api/tracking-status';
      final token = dotenv.env['TOKEN_TRACKING'];

      print('Token from env: $token'); // Debug token

      if (token == null) {
        emit(TrackingError('Token de tracking no encontrado'));
        return;
      }

      final headers = {
        'Authorization': 'Bearer $token', // Agregado 'Bearer ' prefix
        'Content-Type': 'application/x-www-form-urlencoded',
        'Accept': '*/*',
      };

      final body = {'nro_tracking': trackingNumber};

      print('Request URL: $apiUrl'); // Debug URL
      print('Request Headers: $headers'); // Debug headers
      print('Request Body: $body'); // Debug body

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: body,
      );

      print(
        'Response Status Code: ${response.statusCode}',
      ); // Debug status code
      print('Response Body: ${response.body}'); // Debug response

      if (response.statusCode == 200) {
        try {
          final responseData = jsonDecode(response.body);

          if (responseData == null) {
            emit(TrackingError('El código no existe'));
            return;
          }

          // Validar si el código es '03' o si no hay datos
          if (trackingNumber.trim() == '03' ||
              !responseData.containsKey('tracking') ||
              !responseData.containsKey('nro_envio')) {
            emit(TrackingError('El código no existe'));
            return;
          }

          // El tracking viene como Map/Object, no como List
          final trackingData = responseData['tracking'];
          if (trackingData == null ||
              (trackingData is Map && trackingData.isEmpty)) {
            emit(TrackingError('El código no existe'));
            return;
          }

          // Convertir el tracking de Map a List para compatibilidad con el frontend
          List<dynamic> trackingList = [];
          if (trackingData is Map) {
            // Ordenar por las claves numéricas y convertir a lista
            final sortedKeys =
                trackingData.keys
                    .map((k) => int.tryParse(k.toString()) ?? 0)
                    .toList()
                  ..sort();
            trackingList =
                sortedKeys.map((key) => trackingData[key.toString()]).toList();
          } else if (trackingData is List) {
            trackingList = trackingData;
          }

          if (trackingList.isEmpty) {
            emit(TrackingError('El código no existe'));
            return;
          }

          // Crear una copia modificada de responseData con tracking como lista
          final modifiedResponseData = Map<String, dynamic>.from(responseData);
          modifiedResponseData['tracking'] = trackingList;

          emit(TrackingSuccess(modifiedResponseData));
        } catch (e) {
          print('Error parsing response: $e'); // Debug error
          emit(TrackingError('El código no existe'));
        }
      } else if (response.statusCode == 400) {
        emit(TrackingError('El código no existe'));
      } else if (response.statusCode == 404) {
        emit(TrackingError('El código no existe'));
      } else if (response.statusCode == 401) {
        emit(TrackingError('Error de autenticación'));
      } else {
        emit(TrackingError('El código no existe'));
      }
    } catch (e) {
      emit(TrackingError('Error de conexión: ${e.toString()}'));
    }
  }
}
