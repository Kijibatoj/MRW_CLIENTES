import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/auth_utils.dart';
part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  Future<void> loginUser(Map<String, dynamic> data) async {
    emit(LoginLoading());
    try {
      // Validar formato de correo
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(data['correo'] ?? '')) {
        emit(LoginError('Formato de correo electrónico inválido'));
        return;
      }

      // Validar longitud de contraseña
      if ((data['contrasena'] ?? '').length < 6) {
        emit(LoginError('La contraseña debe tener al menos 6 caracteres'));
        return;
      }

      final apiUrl = dotenv.env['API_BASE_URL'] ?? '';
      final url = Uri.parse('$apiUrl/api/auth/iniciar-sesion');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'correo': data['correo'],
          'contrasena': data['contrasena'],
        }),
      );

      Map<String, dynamic> responseData;
      try {
        responseData = jsonDecode(response.body);
      } catch (e) {
        emit(LoginError('Error al procesar la respuesta del servidor'));
        return;
      }

      switch (response.statusCode) {
        case 200:
          if (responseData['token'] == null ||
              responseData['usuario'] == null) {
            emit(LoginError('Respuesta del servidor inválida'));
            return;
          }

          // Usar el nuevo sistema de AuthUtils para guardar la sesión
          await AuthUtils.saveUserSession(
            token: responseData['token'],
            userData: responseData['usuario'],
          );

          emit(LoginSuccess(responseData));
          break;

        case 401:
          emit(LoginError(responseData['error'] ?? 'Credenciales inválidas'));
          break;

        case 404:
          emit(LoginError(responseData['error'] ?? 'Usuario no encontrado'));
          break;

        default:
          emit(
            LoginError(responseData['error'] ?? 'Error en el inicio de sesión'),
          );
          break;
      }
    } catch (e) {
      emit(LoginError('Error de conexión: ${e.toString()}'));
    }
  }
}
