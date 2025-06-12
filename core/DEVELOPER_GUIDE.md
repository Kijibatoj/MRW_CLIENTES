# MRW Clientes Core - Guía de Desarrollador

## Prerrequisitos

1. Instala Go (versión 1.21 o superior)
2. Instala MySQL
3. Instala Git

## Configuración del Proyecto

1. Clona el repositorio
2. Instala las dependencias:
```bash
go mod download
```

3. Crea un archivo `.env` en el directorio raíz con el siguiente contenido:
```
DB_HOST=localhost
DB_PORT=3306
DB_USER=tu_usuario
DB_PASSWORD=tu_contraseña
DB_NAME=mrwclientes_db
JWT_SECRET=tu_clave_secreta
SERVER_PORT=8080
```

4. Crea la base de datos:
```sql
CREATE DATABASE mrwclientes_db;
```

5. Ejecuta las migraciones para crear las tablas con la estructura correcta:
```bash
go run migrate.go
```

6. Inicia la aplicación:
```bash
go run main.go
```

## Comandos Útiles para Desarrollo y Debug

- **Ejecutar migraciones:**
  ```bash
  go run migrate.go
  ```
- **Iniciar el servidor en modo debug (con logs detallados):**
  ```bash
  go run main.go
  ```
- **Debuggear con Delve:**
  ```bash
  dlv debug main.go
  ```
  Luego, sigue las instrucciones de Delve para poner breakpoints y examinar el estado del programa.

## Crear Nuevos Controladores

1. Crea un archivo en el directorio `controllers` (por ejemplo, `usuario_controller.go`)
2. Usa este template:

```go
package controllers

import (
    "github.com/gin-gonic/gin"
    "gorm.io/gorm"
)

type TuControlador struct {
    DB *gorm.DB
}

func NuevoTuControlador(db *gorm.DB) *TuControlador {
    return &TuControlador{DB: db}
}

// Agrega tus métodos handler aquí
func (tc *TuControlador) TuHandler(c *gin.Context) {
    // Tu código aquí
}
```

3. Registra las rutas en `main.go`:

```go
tuControlador := controllers.NuevoTuControlador(db)
tuRutas := r.Group("/api/tu-recurso")
{
    tuRutas.GET("/", tuControlador.TuHandler)
}
```

## Crear Nuevos Modelos

1. Crea un archivo en el directorio `models` (por ejemplo, `tu_modelo.go`)
2. Usa este template:

```go
package models

type TuModelo struct {
    ID uint `gorm:"primaryKey;autoIncrement"`
    Campo1 string `json:"campo1"`
    Campo2 int    `json:"campo2"`
}
```

## Pruebas de la API

Utiliza herramientas como Postman o curl para probar los endpoints:

1. Registrar un nuevo usuario:
```bash
curl -X POST http://localhost:8080/api/auth/registrar \
  -H "Content-Type: application/json" \
  -d '{"correo":"usuario@ejemplo.com","contrasena":"clave123","nombre":"Juan"}'
```

2. Iniciar sesión:
```bash
curl -X POST http://localhost:8080/api/auth/iniciar-sesion \
  -H "Content-Type: application/json" \
  -d '{"correo":"usuario@ejemplo.com","contrasena":"clave123"}'
```

3. Acceder a rutas protegidas:
```bash
curl -X GET http://localhost:8080/api/ruta-protegida \
  -H "Authorization: Bearer tu_jwt_token"
```

## Despliegue

### Desarrollo Local
1. Ejecuta `go run main.go`
2. Accede a la API en `http://localhost:8080`

### Despliegue en Producción
1. Compila la aplicación:
```bash
go build -o mrwclientes_core
```
2. Configura las variables de entorno en tu servidor
3. Ejecuta el binario:
```bash
./mrwclientes_core
```

### Usando Docker
1. Construye la imagen Docker:
```bash
docker build -t mrwclientes_core .
```
2. Ejecuta el contenedor:
```bash
docker run -p 8080:8080 --env-file .env mrwclientes_core
```

## Integración con Flutter Web

1. Crea un nuevo proyecto Flutter:
```bash
flutter create mrwclientes_web
cd mrwclientes_web
```
2. Agrega las siguientes dependencias a `pubspec.yaml`:
```yaml
dependencies:
  http: ^1.1.0
  provider: ^6.0.5
  shared_preferences: ^2.2.0
```
3. Crea el servicio API:
```dart
class ApiService {
  final String baseUrl = 'http://localhost:8080/api';
  
  Future<Map<String, dynamic>> iniciarSesion(String correo, String contrasena) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/iniciar-sesion'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'correo': correo,
        'contrasena': contrasena,
      }),
    );
    
    return jsonDecode(response.body);
  }
}
```
4. Ejecuta la app web de Flutter:
```bash
flutter run -d chrome
```

## Buenas Prácticas de Seguridad

1. Usa siempre HTTPS en producción
2. Mantén tu JWT_SECRET seguro y complejo
3. Implementa rate limiting para los endpoints
4. Usa consultas preparadas para la base de datos
5. Valida todos los datos de entrada
6. Maneja los errores correctamente
7. Usa variables de entorno para datos sensibles

## Problemas Comunes y Soluciones

1. Problemas de conexión a la base de datos:
   - Verifica que el servicio MySQL esté corriendo
   - Revisa las credenciales en el archivo .env
   - Asegúrate de que la base de datos exista

2. Problemas de autenticación JWT:
   - Verifica que JWT_SECRET esté configurado
   - Revisa la expiración del token
   - Asegúrate del formato correcto en el header Authorization

3. Problemas de CORS:
   - Revisa los orígenes permitidos en el middleware CORS
   - Verifica los headers de la petición
   - Asegura el manejo correcto de preflight 