# 🔍 GUÍA DE DEBUGGING - MIGRACIONES

## 1. Ejecutar el Script de Debug

```bash
# Navegar al directorio core
cd core

# Ejecutar el script de debugging
go run debug_migrate.go
```

## 2. Comandos de Debug Manual

### Verificar conexión a la base de datos
```bash
# Probar conexión
go run -c "
package main
import (
    \"fmt\"
    \"os\"
    \"github.com/joho/godotenv\"
    \"gorm.io/driver/postgres\"
    \"gorm.io/gorm\"
)
func main() {
    godotenv.Load()
    dsn := fmt.Sprintf(\"host=%s user=%s password=%s dbname=%s port=%s sslmode=disable\",
        os.Getenv(\"DB_HOST\"), os.Getenv(\"DB_USER\"), os.Getenv(\"DB_PASSWORD\"),
        os.Getenv(\"DB_NAME\"), os.Getenv(\"DB_PORT\"))
    _, err := gorm.Open(postgres.Open(dsn), &gorm.Config{})
    if err != nil {
        fmt.Printf(\"❌ Error: %v\\n\", err)
    } else {
        fmt.Println(\"✅ Conexión exitosa\")
    }
}"
```

### Ejecutar migración original
```bash
# Ejecutar migración normal
go run migrate.go
```

### Ejecutar migración con logs detallados
```bash
# Con logs de SQL
export GORM_LOG_LEVEL=info
go run migrate.go
```

## 3. Verificar Variables de Entorno

```bash
# Verificar que el archivo .env existe
ls -la .env

# Mostrar variables (sin contraseñas)
echo "DB_HOST: $DB_HOST"
echo "DB_NAME: $DB_NAME"
echo "DB_PORT: $DB_PORT"
echo "DB_USER: $DB_USER"
```

## 4. Comandos SQL Directos

### Conectar a PostgreSQL directamente
```bash
# Conectar a la base de datos
psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME
```

### Verificar tablas existentes
```sql
-- Listar todas las tablas
\dt

-- Ver estructura de tabla específica
\d envios

-- Contar registros
SELECT COUNT(*) FROM envios;
SELECT COUNT(*) FROM estados;
SELECT COUNT(*) FROM municipios;
SELECT COUNT(*) FROM parroquias;
```

## 5. Troubleshooting Común

### Error de conexión
```bash
# Verificar que PostgreSQL esté corriendo
sudo systemctl status postgresql
# o en macOS
brew services list | grep postgresql

# Verificar puerto
netstat -an | grep :5432
```

### Error de permisos
```sql
-- Conectar como superusuario y dar permisos
GRANT ALL PRIVILEGES ON DATABASE nombre_bd TO usuario;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO usuario;
```

### Limpiar y recrear tablas (CUIDADO - ELIMINA DATOS)
```sql
-- Eliminar todas las tablas
DROP TABLE IF EXISTS envios CASCADE;
DROP TABLE IF EXISTS usuarios CASCADE;
DROP TABLE IF EXISTS estados CASCADE;
DROP TABLE IF EXISTS municipios CASCADE;
DROP TABLE IF EXISTS parroquias CASCADE;
DROP TABLE IF EXISTS agencias CASCADE;
DROP TABLE IF EXISTS envios_statuses CASCADE;
```

## 6. Scripts de Verificación Rápida

### Verificar modelos Go
```bash
# Compilar todos los modelos
go build ./models/...

# Verificar sintaxis
gofmt -l ./models/
```

### Poblar datos geográficos
```bash
# Ejecutar seeder de Venezuela
go run seed_venezuela.go
```

### ⚡ NUEVO MIGRATE UNIFICADO INTELIGENTE
```bash
# 🚀 Migrate unificado que valida y corrige automáticamente toda la estructura
go run migrate.go

# Este nuevo migrate:
# ✅ Detecta automáticamente qué columnas/tablas faltan
# ✅ Aplica fixes específicos conocidos (ciudad, destinatario_id, etc.)
# ✅ Valida relaciones y foreign keys
# ✅ Funciona con BD nuevas y existentes
# ✅ No modifica datos existentes, solo estructura
# ✅ Incluye validación final completa
```

### Verificar estructura de tabla usuarios
```sql
-- Conectar a PostgreSQL y verificar estructura
\d usuarios

-- Verificar columnas específicas
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'usuarios';
```

## 7. Logs de Debugging

### Ver logs en tiempo real
```bash
# Ejecutar con logs detallados
go run debug_migrate.go 2>&1 | tee migration_debug.log
```

### Interpretar errores comunes
- `relation "tabla" does not exist` = Tabla no creada
- `column "campo" does not exist` = Campo faltante en migración
- `duplicate key value` = Datos duplicados
- `connection refused` = PostgreSQL no está corriendo 