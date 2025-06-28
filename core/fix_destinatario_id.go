package main

import (
	"fmt"
	"log"
	"os"

	"github.com/joho/godotenv"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"
)

func main() {
	// Cargar .env file si existe
	if err := godotenv.Load(); err != nil {
		fmt.Println("No .env file found, using environment variables")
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
		log.Fatal("Failed to connect to database:", err)
	}

	fmt.Println("🔧 Corrigiendo problema con columna destinatario_id...")

	// 1. Verificar si existe la columna destinatario_id
	var columnExists bool
	err = db.Raw(`
		SELECT EXISTS (
			SELECT 1 
			FROM information_schema.columns 
			WHERE table_name = 'envios' 
			AND column_name = 'destinatario_id'
			AND table_schema = 'public'
		)
	`).Scan(&columnExists).Error

	if err != nil {
		log.Fatal("Error checking column existence:", err)
	}

	if columnExists {
		fmt.Println("✅ Columna destinatario_id encontrada. Eliminándola...")
		
		// 2. Eliminar la columna destinatario_id
		err = db.Exec("ALTER TABLE envios DROP COLUMN IF EXISTS destinatario_id").Error
		if err != nil {
			log.Fatal("Error dropping destinatario_id column:", err)
		}
		
		fmt.Println("✅ Columna destinatario_id eliminada exitosamente!")
	} else {
		fmt.Println("ℹ️  La columna destinatario_id no existe en la tabla envios")
	}

	// 3. Verificar la estructura actual de la tabla
	fmt.Println("\n📋 Estructura actual de la tabla envios:")
	rows, err := db.Raw(`
		SELECT column_name, data_type, is_nullable, column_default
		FROM information_schema.columns 
		WHERE table_name = 'envios' AND table_schema = 'public'
		ORDER BY ordinal_position
	`).Rows()
	
	if err != nil {
		log.Printf("Error obteniendo estructura de envios: %v", err)
	} else {
		defer rows.Close()
		for rows.Next() {
			var columnName, dataType, isNullable, columnDefault string
			rows.Scan(&columnName, &dataType, &isNullable, &columnDefault)
			fmt.Printf("  - %s | %s | Nullable: %s | Default: %s\n", 
				columnName, dataType, isNullable, columnDefault)
		}
	}

	// 4. Probar inserción de un envío de prueba
	fmt.Println("\n🧪 Probando inserción de envío...")
	
	testData := map[string]interface{}{
		"remitente_nombre":       "Test Remitente",
		"remitente_doc":          "12345678",
		"remitente_telefono":     "04241234567",
		"remitente_email":        "test@example.com",
		"remitente_ciudad":       "Caracas",
		"destinatario_tipo_doc":  "V",
		"destinatario_doc":       "87654321",
		"destinatario_nombre":    "Test Destinatario",
		"destinatario_apellido":  "Apellido",
		"destinatario_telefono":  "04247654321",
		"destinatario_email":     "dest@example.com",
		"destinatario_direccion": "Dirección de prueba",
		"destinatario_estado":    "Miranda",
		"destinatario_municipio": "Chacao",
		"destinatario_parroquia": "Chacao",
		"tipo_entrega":           0,
		"resguardo":              false,
		"contenido":              "Prueba de contenido",
		"estado":                 "En proceso",
	}
	
	err = db.Table("envios").Create(testData).Error
	if err != nil {
		fmt.Printf("❌ Error en inserción de prueba: %v\n", err)
		fmt.Println("Esto indica que aún hay problemas con la estructura de la tabla.")
	} else {
		fmt.Println("✅ Inserción de prueba exitosa!")
		// Eliminar el registro de prueba
		db.Exec("DELETE FROM envios WHERE remitente_nombre = 'Test Remitente'")
		fmt.Println("🗑️  Registro de prueba eliminado")
	}

	fmt.Println("\n🎉 ¡Corrección completada!")
}

func getEnvOrDefault(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
} 