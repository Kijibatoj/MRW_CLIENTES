import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit() : super(RegisterInitial());

  Future<void> registerUser(Map<String, dynamic> data) async {
    emit(RegisterLoading());
    final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
    print('API_BASE_URL: ' + apiUrl);
    final url = Uri.parse('$apiUrl/api/auth/registrar');
    print(url);
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);

        // Guardar token y datos del usuario si vienen en la respuesta
        if (responseData['token'] != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', responseData['token']);

          if (responseData['usuario'] != null) {
            await prefs.setString(
              'user_data',
              json.encode(responseData['usuario']),
            );

            // Guardar datos específicos para el formulario de envíos
            final userData = responseData['usuario'];
            await prefs.setString('user_name', userData['nombre'] ?? '');
            await prefs.setString('documento', userData['documento'] ?? '');
            await prefs.setString('telefono', userData['telefono'] ?? '');
            await prefs.setString('user_email', userData['correo'] ?? '');
            await prefs.setString('ciudad', userData['ciudad'] ?? '');
          }
        }

        emit(RegisterSuccess(responseData));
      } else {
        print(
          'Error en registro: \\nStatus: \\${response.statusCode}\\nBody: \\${response.body}',
        );
        emit(RegisterError('Error: ${response.body}'));
      }
    } catch (e) {
      print('Excepción en registro: $e');
      emit(RegisterError(e.toString()));
    }
  }
}
