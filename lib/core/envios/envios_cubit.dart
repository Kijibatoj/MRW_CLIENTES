import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/auth_utils.dart';
part 'envios_state.dart';

class EnviosCubit extends Cubit<EnviosState> {
  EnviosCubit() : super(EnviosInitial());

  Future<void> consultarEnvios() async {
    emit(EnviosLoading());

    try {
      // Obtener la cédula del usuario autenticado
      final documento = await AuthUtils.getUserDocumento();

      if (documento == null || documento.isEmpty) {
        emit(EnviosError('No se encontró información del usuario'));
        return;
      }

      const apiUrl =
          'https://testphoenixos.mrwve.com/api/consulta-envio-externo/v1';

      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      final body = jsonEncode({'cedula': documento});

      print('Request URL: $apiUrl');
      print('Request Headers: $headers');
      print('Request Body: $body');

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: body,
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final responseData = jsonDecode(response.body);

          if (responseData == null) {
            emit(EnviosError('No se encontraron envíos'));
            return;
          }

          List<dynamic> envios = [];

          // Validar que la respuesta tenga envíos
          if (responseData is Map && responseData.containsKey('envios')) {
            envios = responseData['envios'] as List<dynamic>;
          } else if (responseData is List) {
            envios = responseData;
          }

          if (envios.isEmpty) {
            emit(EnviosEmpty('No tienes envíos registrados'));
            return;
          }

          emit(EnviosSuccess(envios));
        } catch (e) {
          print('Error parsing response: $e');
          emit(EnviosError('Error al procesar los datos de envíos'));
        }
      } else if (response.statusCode == 404) {
        emit(EnviosEmpty('No se encontraron envíos para esta cédula'));
      } else if (response.statusCode == 401) {
        emit(EnviosError('Error de autenticación'));
      } else {
        emit(EnviosError('Error al consultar envíos: ${response.statusCode}'));
      }
    } catch (e) {
      print('Error making request: $e');
      emit(EnviosError('Error de conexión: ${e.toString()}'));
    }
  }
}
