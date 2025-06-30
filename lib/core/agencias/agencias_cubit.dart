import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
part 'agencias_state.dart';

class AgenciasCubit extends Cubit<AgenciasState> {
  AgenciasCubit() : super(AgenciasInitial());

  Future<void> getAgencias() async {
    emit(AgenciasLoading());
    try {
      const apiUrl = 'https://phoenixos.mrwve.com/api/consultar-agencias/v1';

      final headers = {
        'Authorization': '1b3885de2471d63bbbbb481cf35fe1d87d35ccc8',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      print('Request URL: $apiUrl');
      print('Request Headers: $headers');

      final response = await http.get(Uri.parse(apiUrl), headers: headers);

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final responseData = jsonDecode(response.body);

          if (responseData == null) {
            emit(AgenciasError('No se encontraron agencias'));
            return;
          }

          // Validar que la respuesta tenga datos válidos
          if (responseData is List && responseData.isNotEmpty) {
            emit(AgenciasSuccess(responseData));
          } else if (responseData is Map && responseData.containsKey('data')) {
            emit(AgenciasSuccess(responseData['data']));
          } else {
            emit(AgenciasSuccess(responseData));
          }
        } catch (e) {
          print('Error parsing response: $e');
          emit(AgenciasError('Error al procesar los datos de agencias'));
        }
      } else if (response.statusCode == 401) {
        emit(AgenciasError('Error de autenticación'));
      } else if (response.statusCode == 404) {
        emit(AgenciasError('Servicio no encontrado'));
      } else {
        emit(
          AgenciasError('Error al consultar agencias: ${response.statusCode}'),
        );
      }
    } catch (e) {
      print('Error making request: $e');
      emit(AgenciasError('Error de conexión: ${e.toString()}'));
    }
  }
}
