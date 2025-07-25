import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AuthUtils {
  // Claves para SharedPreferences
  static const String _keyToken = 'token';
  static const String _keyUserData = 'user_data';
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyDocumento = 'documento';
  static const String _keyTelefono = 'telefono';
  static const String _keyCiudad = 'ciudad';
  static const String _keyOnboardingSeen = 'onboarding_seen';

  /// Guarda toda la información de sesión del usuario
  static Future<void> saveUserSession({
    required String token,
    required Map<String, dynamic> userData,
  }) async {
    print('🔍 AuthUtils.saveUserSession: Iniciando guardado de sesión...');
    print('🔍 AuthUtils.saveUserSession: Token: ${token.substring(0, 20)}...');
    print('🔍 AuthUtils.saveUserSession: UserData: $userData');

    final prefs = await SharedPreferences.getInstance();

    // Guardar token
    await prefs.setString(_keyToken, token);

    // Guardar datos completos del usuario
    await prefs.setString(_keyUserData, json.encode(userData));

    // Guardar datos específicos para acceso rápido
    final nombre = userData['nombre'] ?? '';
    final correo = userData['correo'] ?? '';
    final documento = userData['documento'] ?? '';
    final telefono = userData['telefono'] ?? '';
    final ciudad = userData['ciudad'] ?? '';

    await prefs.setString(_keyUserName, nombre);
    await prefs.setString(_keyUserEmail, correo);
    await prefs.setString(_keyDocumento, documento);
    await prefs.setString(_keyTelefono, telefono);
    await prefs.setString(_keyCiudad, ciudad);

    // Marcar onboarding como visto cuando se guarda una sesión exitosa
    await prefs.setBool(_keyOnboardingSeen, true);

    print('🔍 AuthUtils.saveUserSession: Guardado completado');
    print('🔍 AuthUtils.saveUserSession: - Nombre: $nombre');
    print('🔍 AuthUtils.saveUserSession: - Email: $correo');
    print('🔍 AuthUtils.saveUserSession: - Documento: $documento');
    print(
      '🔍 AuthUtils.saveUserSession: - Onboarding marcado como visto: true',
    );
  }

  /// Obtiene el token de autenticación
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  /// Obtiene los datos completos del usuario
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataString = prefs.getString(_keyUserData);

    if (userDataString != null) {
      try {
        return json.decode(userDataString) as Map<String, dynamic>;
      } catch (e) {
        print('Error parsing user data: $e');
        return null;
      }
    }
    return null;
  }

  /// Obtiene el nombre del usuario
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();

    // Intentar obtener el nombre directamente
    String? userName = prefs.getString(_keyUserName);
    print('🔍 AuthUtils.getUserName: Nombre directo - resultado: $userName');

    // Si no está disponible, intentar obtenerlo de los datos completos del usuario
    if (userName == null || userName.isEmpty) {
      final userData = await getUserData();
      if (userData != null) {
        userName = userData['nombre'] as String?;
        print(
          '🔍 AuthUtils.getUserName: Nombre desde userData - resultado: $userName',
        );

        // Guardar el nombre para próximas consultas
        if (userName != null && userName.isNotEmpty) {
          await prefs.setString(_keyUserName, userName);
        }
      }
    }

    return userName;
  }

  /// Obtiene el email del usuario
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();

    // Intentar obtener el email directamente
    String? userEmail = prefs.getString(_keyUserEmail);
    print('🔍 AuthUtils.getUserEmail: Email directo - resultado: $userEmail');

    // Si no está disponible, intentar obtenerlo de los datos completos del usuario
    if (userEmail == null || userEmail.isEmpty) {
      final userData = await getUserData();
      if (userData != null) {
        userEmail = userData['correo'] as String?;
        print(
          '🔍 AuthUtils.getUserEmail: Email desde userData - resultado: $userEmail',
        );

        // Guardar el email para próximas consultas
        if (userEmail != null && userEmail.isNotEmpty) {
          await prefs.setString(_keyUserEmail, userEmail);
        }
      }
    }

    return userEmail;
  }

  /// Guarda el email del usuario
  static Future<void> saveUserEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserEmail, email);

    // También actualizar en los datos completos del usuario si existen
    final userData = await getUserData();
    if (userData != null) {
      userData['correo'] = email;
      await prefs.setString(_keyUserData, json.encode(userData));
    }
  }

  /// Obtiene el documento del usuario
  static Future<String?> getUserDocumento() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDocumento);
  }

  /// Obtiene el teléfono del usuario
  static Future<String?> getUserTelefono() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyTelefono);
  }

  /// Obtiene la ciudad del usuario
  static Future<String?> getUserCiudad() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCiudad);
  }

  /// Verifica si el usuario está autenticado
  static Future<bool> isUserAuthenticated() async {
    final token = await getToken();
    final userData = await getUserData();
    final isAuth = token != null && userData != null;
    print(
      '🔍 AuthUtils.isUserAuthenticated: token: ${token != null}, userData: ${userData != null}, resultado: $isAuth',
    );
    return isAuth;
  }

  /// Obtiene información completa del usuario para mostrar en la UI
  static Future<Map<String, String?>> getUserDisplayInfo() async {
    return {
      'nombre': await getUserName(),
      'email': await getUserEmail(),
      'documento': await getUserDocumento(),
      'telefono': await getUserTelefono(),
      'ciudad': await getUserCiudad(),
    };
  }

  /// Borra todos los datos de autenticación y sesión
  static Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();

    // Limpiar todos los datos de sesión
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUserData);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyDocumento);
    await prefs.remove(_keyTelefono);
    await prefs.remove(_keyCiudad);

    // Marcar onboarding como visto para que no se muestre de nuevo
    await prefs.setBool(_keyOnboardingSeen, true);
  }

  /// Verifica si el onboarding ya fue visto
  static Future<bool> isOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboardingSeen) ?? false;
  }

  /// Marca el onboarding como visto
  static Future<void> markOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingSeen, true);
  }

  /// Método de debugging para verificar todos los datos guardados
  static Future<void> debugAllStoredData() async {
    final prefs = await SharedPreferences.getInstance();

    print('🔍 AuthUtils.debugAllStoredData: === DATOS GUARDADOS ===');
    print(
      '🔍 Token: ${prefs.getString(_keyToken)?.substring(0, 20) ?? 'NULL'}...',
    );
    print('🔍 UserData: ${prefs.getString(_keyUserData)}');
    print('🔍 UserName: ${prefs.getString(_keyUserName)}');
    print('🔍 UserEmail: ${prefs.getString(_keyUserEmail)}');
    print('🔍 Documento: ${prefs.getString(_keyDocumento)}');
    print('🔍 Telefono: ${prefs.getString(_keyTelefono)}');
    print('🔍 Ciudad: ${prefs.getString(_keyCiudad)}');
    print('🔍 OnboardingSeen: ${prefs.getBool(_keyOnboardingSeen)}');
    print('🔍 AuthUtils.debugAllStoredData: === FIN DATOS ===');
  }

  /// NUEVOS MÉTODOS PARA MEJOR DETECCIÓN DE ESTADO DE USUARIO

  /// Determina si el usuario es completamente nuevo (nunca ha usado la app)
  static Future<bool> isCompletelyNewUser() async {
    final prefs = await SharedPreferences.getInstance();

    // Verificar si tiene algún dato básico guardado
    final hasEmail =
        prefs.getString(_keyUserEmail) != null &&
        prefs.getString(_keyUserEmail)!.isNotEmpty;
    final hasUserData = prefs.getString(_keyUserData) != null;
    final hasToken = prefs.getString(_keyToken) != null;
    final hasName =
        prefs.getString(_keyUserName) != null &&
        prefs.getString(_keyUserName)!.isNotEmpty;

    final isNew = !hasEmail && !hasUserData && !hasToken && !hasName;

    print(
      '🔍 AuthUtils.isCompletelyNewUser: Email=$hasEmail, UserData=$hasUserData, Token=$hasToken, Name=$hasName → Result=$isNew',
    );
    return isNew;
  }

  /// Determina si el usuario tiene registro parcial (empezó registro pero no completó)
  static Future<bool> hasPartialRegistration() async {
    final prefs = await SharedPreferences.getInstance();

    // Tiene algunos datos pero no está completamente autenticado
    final hasEmail =
        prefs.getString(_keyUserEmail) != null &&
        prefs.getString(_keyUserEmail)!.isNotEmpty;
    final hasName =
        prefs.getString(_keyUserName) != null &&
        prefs.getString(_keyUserName)!.isNotEmpty;
    final hasToken = prefs.getString(_keyToken) != null;

    final isPartial = (hasEmail || hasName) && !hasToken;

    print(
      '🔍 AuthUtils.hasPartialRegistration: Email=$hasEmail, Name=$hasName, Token=$hasToken → Result=$isPartial',
    );
    return isPartial;
  }

  /// Verifica si el usuario necesita validar su cédula
  static Future<bool> needsCedulaValidation() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Buscar imágenes de cédula guardadas
      final keys =
          prefs
              .getKeys()
              .where((key) => key.startsWith('cedula_image_'))
              .toList();
      final hasCedulaImages = keys.isNotEmpty;

      // Si no tiene imágenes de cédula, necesita validación
      if (!hasCedulaImages) {
        print(
          '🔍 AuthUtils.needsCedulaValidation: No tiene imágenes de cédula → true',
        );
        return true;
      }

      // Verificar si las imágenes son recientes (últimas 30 días)
      final now = DateTime.now();
      bool hasRecentImages = false;

      for (final key in keys) {
        try {
          final timestamp = key.replaceFirst('cedula_image_', '');
          final imageDate = DateTime.parse(timestamp);
          final daysDifference = now.difference(imageDate).inDays;

          if (daysDifference <= 30) {
            hasRecentImages = true;
            break;
          }
        } catch (e) {
          // Si hay error parseando fecha, considerar como imagen antigua
          continue;
        }
      }

      final needsValidation = !hasRecentImages;
      print(
        '🔍 AuthUtils.needsCedulaValidation: Tiene imágenes recientes=$hasRecentImages → Result=$needsValidation',
      );
      return needsValidation;
    } catch (e) {
      print(
        '🔍 AuthUtils.needsCedulaValidation: Error=$e → true (por seguridad)',
      );
      return true;
    }
  }

  /// Obtiene el estado general del usuario para decisiones de routing
  static Future<UserFlowState> getUserFlowState() async {
    final isCompletelyNew = await isCompletelyNewUser();
    final hasPartial = await hasPartialRegistration();
    final isAuthenticated = await isUserAuthenticated();
    final needsCedula = await needsCedulaValidation();

    if (isCompletelyNew) {
      return UserFlowState.completelyNew;
    } else if (hasPartial) {
      return UserFlowState.partialRegistration;
    } else if (isAuthenticated && !needsCedula) {
      return UserFlowState.fullyRegistered;
    } else if (isAuthenticated && needsCedula) {
      return UserFlowState.needsCedulaValidation;
    } else {
      return UserFlowState.existingNeedLogin;
    }
  }

  /// Ruta recomendada basada en el estado del usuario
  static Future<String> getRecommendedRoute() async {
    final state = await getUserFlowState();

    switch (state) {
      case UserFlowState.completelyNew:
        return '/register';
      case UserFlowState.partialRegistration:
        return '/register';
      case UserFlowState.needsCedulaValidation:
        return '/id-instructions';
      case UserFlowState.fullyRegistered:
        return '/home';
      case UserFlowState.existingNeedLogin:
        return '/login';
    }
  }

  /// Mensaje explicativo para el usuario según su estado
  static Future<String> getUserStateMessage() async {
    final state = await getUserFlowState();

    switch (state) {
      case UserFlowState.completelyNew:
        return 'Bienvenido a MRW. Completa tu registro para comenzar.';
      case UserFlowState.partialRegistration:
        return 'Completa tu registro para acceder a todas las funciones.';
      case UserFlowState.needsCedulaValidation:
        return 'Valida tu cédula para completar tu verificación de identidad.';
      case UserFlowState.fullyRegistered:
        return 'Bienvenido de vuelta. Todo está listo.';
      case UserFlowState.existingNeedLogin:
        return 'Inicia sesión para acceder a tu cuenta.';
    }
  }
}

/// Estados posibles del flujo de usuario
enum UserFlowState {
  completelyNew, // Usuario completamente nuevo
  partialRegistration, // Registro parcial, necesita completar
  needsCedulaValidation, // Necesita validar cédula
  fullyRegistered, // Completamente registrado y autenticado
  existingNeedLogin, // Usuario existente que necesita hacer login
}
