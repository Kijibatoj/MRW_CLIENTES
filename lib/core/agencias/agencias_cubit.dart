import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
part 'agencias_state.dart';

class AgenciasCubit extends Cubit<AgenciasState> {
  AgenciasCubit() : super(AgenciasInitial());

  List<dynamic> _allAgencias = [];
  String? _selectedEstado;

  Future<void> getAgencias([String? estadoFilter]) async {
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

          List<dynamic> agencias = [];

          // Validar que la respuesta tenga datos válidos
          if (responseData is List && responseData.isNotEmpty) {
            agencias = responseData;
          } else if (responseData is Map && responseData.containsKey('data')) {
            agencias = responseData['data'];
          } else {
            agencias = [responseData];
          }

          // Guardar todas las agencias para filtrado posterior
          _allAgencias = agencias;
          _selectedEstado = estadoFilter;

          // Aplicar filtro por estado si se especifica
          final filteredAgencias = _applyEstadoFilter(agencias, estadoFilter);

          emit(AgenciasSuccess(filteredAgencias));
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

  void filterByEstado(String? estado) {
    _selectedEstado = estado;
    final filteredAgencias = _applyEstadoFilter(_allAgencias, estado);
    emit(AgenciasSuccess(filteredAgencias));
  }

  List<dynamic> _applyEstadoFilter(List<dynamic> agencias, String? estado) {
    if (estado == null || estado.isEmpty) {
      return agencias;
    }

    return agencias.where((agencia) {
      final agenciaEstado = (agencia['estado'] ?? '').toString().toLowerCase();
      return agenciaEstado == estado.toLowerCase();
    }).toList();
  }

  List<String> getUniqueEstados() {
    if (_allAgencias.isEmpty) return [];

    final Set<String> estados = {};
    for (final agencia in _allAgencias) {
      final estado = (agencia['estado'] ?? '').toString().trim();
      if (estado.isNotEmpty) {
        estados.add(estado);
      }
    }

    final List<String> sortedEstados = estados.toList();
    sortedEstados.sort();
    return sortedEstados;
  }

  String? get selectedEstado => _selectedEstado;
  List<dynamic> get allAgencias => _allAgencias;
}
