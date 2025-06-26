import 'package:shared_preferences/shared_preferences.dart';

class AuthUtils {
  /// Borra los datos de autenticación y marca que el onboarding ya fue visto.
  static Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.setBool(
      'onboarding_seen',
      true,
    ); // Marca el onboarding como visto
    // Aquí puedes limpiar otros datos de sesión si es necesario
  }

  /// Verifica si el onboarding ya fue visto
  static Future<bool> isOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_seen') ?? false;
  }
}
