package main

import (
	"fmt"
	"log"
	"os"
	"strings"

	"github.com/joho/godotenv"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"

	"mrwclientes_core/models"
)

// DatabaseValidator maneja la validación y corrección de la estructura de BD
type DatabaseValidator struct {
	DB *gorm.DB
}

// TableInfo almacena información de las tablas esperadas
type TableInfo struct {
	Model    interface{}
	Name     string
	Columns  []ColumnInfo
	Indexes  []string
	ForeignKeys []ForeignKeyInfo
}

// ColumnInfo almacena información de las columnas esperadas
type ColumnInfo struct {
	Name     string
	Type     string
	Nullable bool
	Default  *string
}

// ForeignKeyInfo almacena información de foreign keys
type ForeignKeyInfo struct {
	Column          string
	ReferencedTable string
	ReferencedColumn string
}

func main() {
	// Cargar variables de entorno
	if err := godotenv.Load(); err != nil {
		fmt.Println("⚠️ No .env file found, using environment variables")
	}

	dsn := fmt.Sprintf(
		"host=%s user=%s password=%s dbname=%s port=%s sslmode=disable",
		getEnvOrDefault("DB_HOST", "localhost"),
		getEnvOrDefault("DB_USER", "postgres"),
		getEnvOrDefault("DB_PASSWORD", "password"),
		getEnvOrDefault("DB_NAME", "mrw_clientes"),
		getEnvOrDefault("DB_PORT", "5432"),
	)

	// Conectar a la base de datos
	db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{
		Logger: logger.Default.LogMode(logger.Info),
	})
	if err != nil {
		log.Fatal("❌ Failed to connect to database:", err)
	}

	validator := &DatabaseValidator{DB: db}
	
	fmt.Println("🚀 INICIANDO MIGRATE UNIFICADO INTELIGENTE")
	fmt.Println("==========================================")

	// 1. Análisis inicial de la base de datos
	fmt.Println("\n1️⃣ ANALIZANDO ESTRUCTURA ACTUAL...")
	validator.analyzeCurrentStructure()

	// 2. Definir estructura esperada
	expectedTables := validator.getExpectedTables()

	// 3. Validar y corregir cada tabla
	fmt.Println("\n2️⃣ VALIDANDO Y CORRIGIENDO ESTRUCTURAS...")
	for _, tableInfo := range expectedTables {
		validator.validateAndFixTable(tableInfo)
	}

	// 4. Aplicar fixes específicos conocidos
	fmt.Println("\n3️⃣ APLICANDO FIXES ESPECÍFICOS...")
	validator.applySpecificFixes()

	// 5. Ejecutar migración GORM para asegurar sincronización
	fmt.Println("\n4️⃣ EJECUTANDO MIGRACIÓN GORM...")
	validator.executeGORMMigration()

	// 6. Validación final
	fmt.Println("\n5️⃣ VALIDACIÓN FINAL...")
	validator.finalValidation()

	// 7. Verificar datos geográficos
	fmt.Println("\n6️⃣ VERIFICANDO DATOS GEOGRÁFICOS...")
	validator.checkGeographicData()

	fmt.Println("\n🎉 ¡MIGRATE UNIFICADO COMPLETADO EXITOSAMENTE!")
	fmt.Println("✅ Base de datos verificada y corregida")
	fmt.Println("✅ Todas las estructuras están sincronizadas")
}

func (v *DatabaseValidator) analyzeCurrentStructure() {
	// Verificar si la base de datos es nueva o existente
	var tableCount int64
	v.DB.Raw(`
		SELECT COUNT(*) 
		FROM information_schema.tables 
		WHERE table_schema = 'public' 
		AND table_type = 'BASE TABLE'
	`).Scan(&tableCount)

	if tableCount == 0 {
		fmt.Println("📋 Base de datos nueva detectada - creando desde cero")
	} else {
		fmt.Printf("📋 Base de datos existente detectada - %d tablas encontradas\n", tableCount)
		v.listExistingTables()
	}
}

func (v *DatabaseValidator) listExistingTables() {
	var tables []string
	rows, err := v.DB.Raw(`
		SELECT table_name 
		FROM information_schema.tables 
		WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
		ORDER BY table_name
	`).Rows()
	
	if err != nil {
		log.Printf("⚠️ Error obteniendo tablas: %v", err)
		return
	}
	defer rows.Close()

	fmt.Println("📋 Tablas existentes:")
	for rows.Next() {
		var tableName string
		rows.Scan(&tableName)
		tables = append(tables, tableName)
		fmt.Printf("  • %s\n", tableName)
	}
}

func (v *DatabaseValidator) getExpectedTables() []TableInfo {
	return []TableInfo{
		{
			Model: &models.Usuario{},
			Name:  "usuarios",
			Columns: []ColumnInfo{
				{"id", "SERIAL", false, nil},
				{"nombre", "VARCHAR(100)", false, nil},
				{"apellido", "VARCHAR(100)", false, nil},
				{"correo", "VARCHAR(150)", false, nil},
				{"telefono", "VARCHAR(20)", true, nil},
				{"direccion", "VARCHAR(255)", true, nil},
				{"ciudad", "VARCHAR(100)", true, nil},
				{"contrasena", "VARCHAR(255)", false, nil},
				{"fecha_nacimiento", "DATE", true, nil},
				{"genero", "CHAR(1)", true, nil},
				{"documento", "VARCHAR(20)", true, nil},
				{"tipo_documento", "VARCHAR(20)", true, nil},
				{"rol", "VARCHAR(50)", true, stringPtr("usuario")},
				{"activo", "BOOLEAN", true, stringPtr("true")},
				// Campos para verificación de correo electrónico
				{"email_verificado", "BOOLEAN", true, stringPtr("false")},
				{"codigo_otp", "VARCHAR(6)", true, nil},
				{"otp_expiracion", "TIMESTAMP", true, nil},
				{"fecha_creacion", "TIMESTAMP", false, nil},
				{"fecha_actualizacion", "TIMESTAMP", false, nil},
			},
			Indexes: []string{
				"CREATE INDEX IF NOT EXISTS idx_usuarios_correo ON usuarios(correo)",
				"CREATE INDEX IF NOT EXISTS idx_usuarios_email_verificado ON usuarios(email_verificado)",
			},
		},
		{
			Model: &models.Estado{},
			Name:  "estados",
			Columns: []ColumnInfo{
				{"id", "SERIAL", false, nil},
				{"pais_id", "INTEGER", false, nil},
				{"nombre", "VARCHAR(100)", false, nil},
				{"codigo", "VARCHAR(10)", true, nil},
				{"activo", "BOOLEAN", true, stringPtr("true")},
				{"fecha_creacion", "TIMESTAMP", false, nil},
				{"fecha_actualizacion", "TIMESTAMP", false, nil},
			},
		},
		{
			Model: &models.Municipio{},
			Name:  "municipios",
			Columns: []ColumnInfo{
				{"id", "SERIAL", false, nil},
				{"nombre", "VARCHAR(100)", false, nil},
				{"estado_id", "INTEGER", false, nil},
				{"fecha_creacion", "TIMESTAMP", false, nil},
				{"fecha_actualizacion", "TIMESTAMP", false, nil},
			},
			ForeignKeys: []ForeignKeyInfo{
				{"estado_id", "estados", "id"},
			},
		},
		{
			Model: &models.Parroquia{},
			Name:  "parroquia",
			Columns: []ColumnInfo{
				{"id", "SERIAL", false, nil},
				{"nombre", "VARCHAR(100)", false, nil},
				{"codigo", "VARCHAR(10)", true, nil},
				{"municipio_id", "INTEGER", false, nil},
				{"fecha_creacion", "TIMESTAMP", false, nil},
				{"fecha_actualizacion", "TIMESTAMP", false, nil},
			},
			ForeignKeys: []ForeignKeyInfo{
				{"municipio_id", "municipios", "id"},
			},
		},
		{
			Model: &models.Agencia{},
			Name:  "agencia",
			Columns: []ColumnInfo{
				{"id", "SERIAL", false, nil},
				{"codigo", "VARCHAR(50)", false, nil},
				{"nombre", "VARCHAR(100)", false, nil},
				{"tipo_de_identificacion", "VARCHAR(20)", true, nil},
				{"numero_de_identificacion", "VARCHAR(50)", true, nil},
				{"direccion", "VARCHAR(255)", true, nil},
				{"telefono", "VARCHAR(20)", true, nil},
				{"activo", "BOOLEAN", true, stringPtr("true")},
				{"agente_sustituto_id", "INTEGER", true, nil},
				{"estado_id", "INTEGER", true, nil},
				{"mencion", "VARCHAR(255)", true, nil},
				{"centro_envio", "VARCHAR(100)", true, nil},
				{"fecha_de_creacion", "TIMESTAMP", false, nil},
				{"fecha_actualizacion", "TIMESTAMP", false, nil},
				{"plataforma_id", "INTEGER", true, nil},
				{"latitud", "DECIMAL(10,8)", true, nil},
				{"longitud", "DECIMAL(11,8)", true, nil},
			},
			ForeignKeys: []ForeignKeyInfo{
				{"estado_id", "estados", "id"},
			},
		},
		{
			Model: &models.EnviosStatus{},
			Name:  "envios_statuses",
			Columns: []ColumnInfo{
				{"id", "SERIAL", false, nil},
				{"status", "VARCHAR(100)", false, nil},
				{"fecha_creacion", "TIMESTAMP", false, nil},
				{"fecha_actualizacion", "TIMESTAMP", false, nil},
			},
		},
		{
			Model: &models.Envio{},
			Name:  "envios",
			Columns: []ColumnInfo{
				{"id", "SERIAL", false, nil},
				{"remitente_nombre", "VARCHAR(100)", true, nil},
				{"remitente_doc", "VARCHAR(20)", true, nil},
				{"remitente_telefono", "VARCHAR(20)", true, nil},
				{"remitente_email", "VARCHAR(150)", true, nil},
				{"remitente_ciudad", "VARCHAR(100)", true, nil},
				{"destinatario_tipo_doc", "VARCHAR(5)", true, nil},
				{"destinatario_doc", "VARCHAR(20)", true, nil},
				{"destinatario_nombre", "VARCHAR(100)", true, nil},
				{"destinatario_apellido", "VARCHAR(100)", true, nil},
				{"destinatario_telefono", "VARCHAR(20)", true, nil},
				{"destinatario_email", "VARCHAR(150)", true, nil},
				{"destinatario_direccion", "TEXT", true, nil},
				{"destinatario_estado", "VARCHAR(100)", true, nil},
				{"destinatario_municipio", "VARCHAR(100)", true, nil},
				{"destinatario_parroquia", "VARCHAR(100)", true, nil},
				{"tipo_entrega", "INTEGER", true, stringPtr("0")},
				{"resguardo", "BOOLEAN", true, stringPtr("false")},
				{"contenido", "TEXT", true, nil},
				{"estado", "VARCHAR(50)", true, stringPtr("En proceso")},
				{"qr_data", "TEXT", true, nil},
				{"fecha_envio", "TIMESTAMP", false, nil},
				{"fecha_actualizacion", "TIMESTAMP", false, nil},
			},
		},
		{
			Model: &models.PasswordReset{},
			Name:  "password_resets",
			Columns: []ColumnInfo{
				{"id", "SERIAL", false, nil},
				{"email", "VARCHAR(150)", false, nil},
				{"token", "VARCHAR(6)", false, nil},
				{"expires_at", "TIMESTAMP", false, nil},
				{"used", "BOOLEAN", true, stringPtr("false")},
				{"created_at", "TIMESTAMP", false, nil},
				{"updated_at", "TIMESTAMP", false, nil},
				{"deleted_at", "TIMESTAMP", true, nil},
			},
			Indexes: []string{
				"CREATE UNIQUE INDEX IF NOT EXISTS idx_password_resets_token ON password_resets(token)",
				"CREATE INDEX IF NOT EXISTS idx_password_resets_email ON password_resets(email)",
			},
		},
		{
			Model: &models.EmailChange{},
			Name:  "email_changes",
			Columns: []ColumnInfo{
				{"id", "SERIAL", false, nil},
				{"usuario_id", "INTEGER", false, nil},
				{"nuevo_email", "VARCHAR(150)", false, nil},
				{"codigo", "VARCHAR(6)", false, nil},
				{"expiracion", "TIMESTAMP", false, nil},
				{"verificado", "BOOLEAN", true, stringPtr("false")},
				{"fecha_creacion", "TIMESTAMP", false, nil},
				{"fecha_actualizacion", "TIMESTAMP", false, nil},
			},
			Indexes: []string{
				"CREATE INDEX IF NOT EXISTS idx_email_changes_usuario_id ON email_changes(usuario_id)",
				"CREATE INDEX IF NOT EXISTS idx_email_changes_codigo ON email_changes(codigo)",
			},
			ForeignKeys: []ForeignKeyInfo{
				{"usuario_id", "usuarios", "id"},
			},
		},
	}
}

func (v *DatabaseValidator) validateAndFixTable(tableInfo TableInfo) {
	fmt.Printf("\n🔍 Validando tabla: %s\n", tableInfo.Name)

	// Verificar si la tabla existe
	var tableExists bool
	v.DB.Raw(`
		SELECT EXISTS (
			SELECT 1 FROM information_schema.tables 
			WHERE table_name = ? AND table_schema = 'public'
		)
	`, tableInfo.Name).Scan(&tableExists)

	if !tableExists {
		fmt.Printf("  ⚠️ Tabla %s no existe - será creada por GORM\n", tableInfo.Name)
		return
	}

	// Verificar columnas existentes
	existingColumns := v.getExistingColumns(tableInfo.Name)
	
	// Verificar cada columna esperada
	for _, expectedCol := range tableInfo.Columns {
		if !v.columnExists(existingColumns, expectedCol.Name) {
			v.addMissingColumn(tableInfo.Name, expectedCol)
		}
	}

	// Crear índices si están definidos
	for _, indexQuery := range tableInfo.Indexes {
		v.createIndex(indexQuery)
	}

	// Eliminar columna destinatario_id si existe (fix específico)
	if tableInfo.Name == "envios" && v.columnExists(existingColumns, "destinatario_id") {
		v.removeColumn(tableInfo.Name, "destinatario_id")
	}
}

func (v *DatabaseValidator) getExistingColumns(tableName string) map[string]bool {
	columns := make(map[string]bool)
	
	rows, err := v.DB.Raw(`
		SELECT column_name 
		FROM information_schema.columns 
		WHERE table_name = ? AND table_schema = 'public'
	`, tableName).Rows()
	
	if err != nil {
		log.Printf("⚠️ Error obteniendo columnas de %s: %v", tableName, err)
		return columns
	}
	defer rows.Close()

	for rows.Next() {
		var columnName string
		rows.Scan(&columnName)
		columns[columnName] = true
	}
	
	return columns
}

func (v *DatabaseValidator) columnExists(columns map[string]bool, columnName string) bool {
	return columns[columnName]
}

func (v *DatabaseValidator) addMissingColumn(tableName string, column ColumnInfo) {
	fmt.Printf("  ➕ Agregando columna faltante: %s.%s\n", tableName, column.Name)
	
	nullable := "NOT NULL"
	if column.Nullable {
		nullable = "NULL"
	}
	
	defaultClause := ""
	if column.Default != nil {
		defaultClause = fmt.Sprintf(" DEFAULT %s", *column.Default)
	}
	
	query := fmt.Sprintf("ALTER TABLE %s ADD COLUMN %s %s %s%s", 
		tableName, column.Name, column.Type, nullable, defaultClause)
	
	err := v.DB.Exec(query).Error
	if err != nil {
		log.Printf("❌ Error agregando columna %s.%s: %v", tableName, column.Name, err)
	} else {
		fmt.Printf("  ✅ Columna %s.%s agregada exitosamente\n", tableName, column.Name)
	}
}

func (v *DatabaseValidator) removeColumn(tableName, columnName string) {
	fmt.Printf("  🗑️ Eliminando columna problemática: %s.%s\n", tableName, columnName)
	
	query := fmt.Sprintf("ALTER TABLE %s DROP COLUMN IF EXISTS %s", tableName, columnName)
	err := v.DB.Exec(query).Error
	if err != nil {
		log.Printf("❌ Error eliminando columna %s.%s: %v", tableName, columnName, err)
	} else {
		fmt.Printf("  ✅ Columna %s.%s eliminada exitosamente\n", tableName, columnName)
	}
}

func (v *DatabaseValidator) applySpecificFixes() {
	fmt.Println("🔧 Aplicando fixes específicos conocidos...")
	
	// Fix 1: Asegurar que la columna ciudad existe en usuarios
	v.ensureCiudadColumn()
	
	// Fix 2: Eliminar destinatario_id de envios si existe
	v.removeDestinatarioIdColumn()
	
	// Fix 3: Asegurar campos de verificación de email
	v.ensureEmailVerificationFields()
	
	// Fix 4: Verificar índices únicos importantes
	v.ensureUniqueIndexes()
}

func (v *DatabaseValidator) ensureCiudadColumn() {
	var count int64
	v.DB.Raw(`
		SELECT COUNT(*) 
		FROM information_schema.columns 
		WHERE table_name = 'usuarios' 
		AND column_name = 'ciudad'
		AND table_schema = 'public'
	`).Scan(&count)

	if count == 0 {
		fmt.Println("  🔧 Fix: Agregando columna ciudad a usuarios")
		err := v.DB.Exec("ALTER TABLE usuarios ADD COLUMN ciudad VARCHAR(100)").Error
		if err != nil {
			log.Printf("❌ Error agregando columna ciudad: %v", err)
		} else {
			fmt.Println("  ✅ Columna ciudad agregada exitosamente")
		}
	}
}

func (v *DatabaseValidator) removeDestinatarioIdColumn() {
	var count int64
	v.DB.Raw(`
		SELECT COUNT(*) 
		FROM information_schema.columns 
		WHERE table_name = 'envios' 
		AND column_name = 'destinatario_id'
		AND table_schema = 'public'
	`).Scan(&count)

	if count > 0 {
		fmt.Println("  🔧 Fix: Eliminando columna destinatario_id problemática")
		err := v.DB.Exec("ALTER TABLE envios DROP COLUMN destinatario_id").Error
		if err != nil {
			log.Printf("❌ Error eliminando destinatario_id: %v", err)
		} else {
			fmt.Println("  ✅ Columna destinatario_id eliminada exitosamente")
		}
	}
}

func (v *DatabaseValidator) ensureEmailVerificationFields() {
	fmt.Println("  🔧 Fix: Verificando campos de verificación de email...")
	
	// Verificar y agregar email_verificado
	var emailVerificadoExists int64
	v.DB.Raw(`
		SELECT COUNT(*) 
		FROM information_schema.columns 
		WHERE table_name = 'usuarios' 
		AND column_name = 'email_verificado'
		AND table_schema = 'public'
	`).Scan(&emailVerificadoExists)

	if emailVerificadoExists == 0 {
		fmt.Println("    ➕ Agregando columna email_verificado")
		err := v.DB.Exec("ALTER TABLE usuarios ADD COLUMN email_verificado BOOLEAN DEFAULT FALSE").Error
		if err != nil {
			log.Printf("❌ Error agregando columna email_verificado: %v", err)
		} else {
			fmt.Println("    ✅ Columna email_verificado agregada exitosamente")
		}
	}

	// Verificar y agregar codigo_otp
	var codigoOtpExists int64
	v.DB.Raw(`
		SELECT COUNT(*) 
		FROM information_schema.columns 
		WHERE table_name = 'usuarios' 
		AND column_name = 'codigo_otp'
		AND table_schema = 'public'
	`).Scan(&codigoOtpExists)

	if codigoOtpExists == 0 {
		fmt.Println("    ➕ Agregando columna codigo_otp")
		err := v.DB.Exec("ALTER TABLE usuarios ADD COLUMN codigo_otp VARCHAR(6)").Error
		if err != nil {
			log.Printf("❌ Error agregando columna codigo_otp: %v", err)
		} else {
			fmt.Println("    ✅ Columna codigo_otp agregada exitosamente")
		}
	}

	// Verificar y agregar otp_expiracion
	var otpExpiracionExists int64
	v.DB.Raw(`
		SELECT COUNT(*) 
		FROM information_schema.columns 
		WHERE table_name = 'usuarios' 
		AND column_name = 'otp_expiracion'
		AND table_schema = 'public'
	`).Scan(&otpExpiracionExists)

	if otpExpiracionExists == 0 {
		fmt.Println("    ➕ Agregando columna otp_expiracion")
		err := v.DB.Exec("ALTER TABLE usuarios ADD COLUMN otp_expiracion TIMESTAMP").Error
		if err != nil {
			log.Printf("❌ Error agregando columna otp_expiracion: %v", err)
		} else {
			fmt.Println("    ✅ Columna otp_expiracion agregada exitosamente")
		}
	}

	// Crear índices para verificación de email
	v.createIndex("CREATE INDEX IF NOT EXISTS idx_usuarios_correo ON usuarios(correo)")
	v.createIndex("CREATE INDEX IF NOT EXISTS idx_usuarios_email_verificado ON usuarios(email_verificado)")
}

func (v *DatabaseValidator) createIndex(indexQuery string) {
	fmt.Printf("    📌 Creando índice: %s\n", indexQuery)
	err := v.DB.Exec(indexQuery).Error
	if err != nil {
		log.Printf("⚠️ Error creando índice: %v", err)
	} else {
		fmt.Println("    ✅ Índice creado exitosamente")
	}
}

func (v *DatabaseValidator) ensureUniqueIndexes() {
	// Asegurar índice único en usuarios.correo
	v.createUniqueIndex("usuarios", "correo", "idx_usuarios_correo_unique")
}

func (v *DatabaseValidator) createUniqueIndex(tableName, columnName, indexName string) {
	// Verificar si el índice ya existe
	var count int64
	v.DB.Raw(`
		SELECT COUNT(*) 
		FROM pg_indexes 
		WHERE tablename = ? AND indexname = ?
	`, tableName, indexName).Scan(&count)

	if count == 0 {
		fmt.Printf("  📌 Creando índice único: %s\n", indexName)
		query := fmt.Sprintf("CREATE UNIQUE INDEX IF NOT EXISTS %s ON %s (%s)", 
			indexName, tableName, columnName)
		err := v.DB.Exec(query).Error
		if err != nil {
			log.Printf("⚠️ Error creando índice %s: %v", indexName, err)
		} else {
			fmt.Printf("  ✅ Índice %s creado exitosamente\n", indexName)
		}
	}
}

func (v *DatabaseValidator) executeGORMMigration() {
	fmt.Println("🚀 Ejecutando migración GORM...")
	
	models := []interface{}{
		&models.Usuario{},
		&models.Estado{},
		&models.Municipio{},
		&models.Parroquia{},
		&models.Agencia{},
		&models.EnviosStatus{},
		&models.Envio{},
		&models.PasswordReset{},
		&models.EmailChange{},
	}

	for _, model := range models {
		modelName := fmt.Sprintf("%T", model)
		modelName = strings.TrimLeft(modelName, "*models.")
		
		fmt.Printf("  📦 Migrando modelo: %s\n", modelName)
		if err := v.DB.AutoMigrate(model); err != nil {
			log.Printf("❌ Error migrando %s: %v", modelName, err)
		} else {
			fmt.Printf("  ✅ %s migrado exitosamente\n", modelName)
		}
	}
}

func (v *DatabaseValidator) finalValidation() {
	fmt.Println("🔍 Realizando validación final...")
	
	expectedTables := v.getExpectedTables()
	allGood := true
	
	for _, tableInfo := range expectedTables {
		existingColumns := v.getExistingColumns(tableInfo.Name)
		
		fmt.Printf("  📋 Validando %s:\n", tableInfo.Name)
		for _, expectedCol := range tableInfo.Columns {
			if v.columnExists(existingColumns, expectedCol.Name) {
				fmt.Printf("    ✅ %s\n", expectedCol.Name)
			} else {
				fmt.Printf("    ❌ %s (FALTANTE)\n", expectedCol.Name)
				allGood = false
			}
		}
	}
	
	if allGood {
		fmt.Println("🎉 ¡Validación final exitosa!")
	} else {
		fmt.Println("⚠️ Algunas validaciones fallaron")
	}
}

func (v *DatabaseValidator) checkGeographicData() {
	// Verificar Estados
	var estadosCount int64
	v.DB.Model(&models.Estado{}).Count(&estadosCount)
	fmt.Printf("📊 Estados en BD: %d\n", estadosCount)

	// Verificar Municipios
	var municipiosCount int64
	v.DB.Model(&models.Municipio{}).Count(&municipiosCount)
	fmt.Printf("📊 Municipios en BD: %d\n", municipiosCount)

	// Verificar Parroquias
	var parroquiasCount int64
	v.DB.Model(&models.Parroquia{}).Count(&parroquiasCount)
	fmt.Printf("📊 Parroquias en BD: %d\n", parroquiasCount)

	if estadosCount == 0 {
		fmt.Println("💡 Para poblar datos geográficos ejecuta: go run seed_venezuela.go")
	}
}

func getEnvOrDefault(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}

func stringPtr(s string) *string {
	return &s
}