package main

import (
	"fmt"
	"log"
	"os"

	"github.com/joho/godotenv"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"

	"mrwclientes_core/models"
)

func main() {
	// Cargar .env file
	if err := godotenv.Load(); err != nil {
		log.Fatal("Error loading .env file")
	}

	dsn := fmt.Sprintf(
		"host=%s user=%s password=%s dbname=%s port=%s sslmode=disable",
		os.Getenv("DB_HOST"),
		os.Getenv("DB_USER"),
		os.Getenv("DB_PASSWORD"),
		os.Getenv("DB_NAME"),
		os.Getenv("DB_PORT"),
	)

	// Configurar GORM con logging detallado
	db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{
		Logger: logger.Default.LogMode(logger.Info), // Esto mostrará todas las queries SQL
	})
	if err != nil {
		log.Fatal("Failed to connect to database:", err)
	}

	fmt.Println("🔍 DEBUGGING MIGRACIONES:")
	fmt.Println("===============================")

	// Lista de modelos a migrar
	models_list := []interface{}{
		&models.Usuario{},
		&models.Envio{},
		&models.Estado{},
		&models.Agencia{},
		&models.EnviosStatus{},
		&models.Municipio{},
		&models.Parroquia{},
	}

	// 1. Verificar tablas existentes ANTES de migrar
	fmt.Println("\n1️⃣ TABLAS EXISTENTES EN LA BD:")
	checkExistingTables(db)

	// 2. Ejecutar migración con debugging
	fmt.Println("\n2️⃣ EJECUTANDO MIGRACIONES:")
	for _, model := range models_list {
		fmt.Printf("Migrando modelo: %T\n", model)
		if err := db.AutoMigrate(model); err != nil {
			log.Printf("❌ Error migrando %T: %v", model, err)
		} else {
			fmt.Printf("✅ Migración exitosa para %T\n", model)
		}
	}

	// 3. Verificar tablas DESPUÉS de migrar
	fmt.Println("\n3️⃣ TABLAS DESPUÉS DE LA MIGRACIÓN:")
	checkExistingTables(db)

	// 4. Verificar estructura de tabla específica (Envios)
	fmt.Println("\n4️⃣ ESTRUCTURA DE LA TABLA ENVIOS:")
	checkTableStructure(db, "envios")

	// 5. Verificar datos geográficos
	fmt.Println("\n5️⃣ VERIFICANDO DATOS GEOGRÁFICOS:")
	checkGeographicData(db)

	fmt.Println("\n✅ DEBUG COMPLETADO!")
}

func checkExistingTables(db *gorm.DB) {
	var tables []string
	
	// Query para PostgreSQL
	rows, err := db.Raw(`
		SELECT table_name 
		FROM information_schema.tables 
		WHERE table_schema = 'public'
		ORDER BY table_name
	`).Rows()
	
	if err != nil {
		log.Printf("Error obteniendo tablas: %v", err)
		return
	}
	defer rows.Close()

	for rows.Next() {
		var tableName string
		rows.Scan(&tableName)
		tables = append(tables, tableName)
	}

	fmt.Printf("Tablas encontradas (%d):\n", len(tables))
	for _, table := range tables {
		fmt.Printf("- %s\n", table)
	}
}

func checkTableStructure(db *gorm.DB, tableName string) {
	rows, err := db.Raw(`
		SELECT column_name, data_type, is_nullable, column_default
		FROM information_schema.columns 
		WHERE table_name = ? AND table_schema = 'public'
		ORDER BY ordinal_position
	`, tableName).Rows()
	
	if err != nil {
		log.Printf("Error obteniendo estructura de %s: %v", tableName, err)
		return
	}
	defer rows.Close()

	fmt.Printf("Estructura de la tabla '%s':\n", tableName)
	for rows.Next() {
		var columnName, dataType, isNullable, columnDefault string
		rows.Scan(&columnName, &dataType, &isNullable, &columnDefault)
		fmt.Printf("  - %s | %s | Nullable: %s | Default: %s\n", 
			columnName, dataType, isNullable, columnDefault)
	}
}

func checkGeographicData(db *gorm.DB) {
	// Verificar Estados
	var estadosCount int64
	db.Model(&models.Estado{}).Count(&estadosCount)
	fmt.Printf("Estados en BD: %d\n", estadosCount)

	// Verificar Municipios
	var municipiosCount int64
	db.Model(&models.Municipio{}).Count(&municipiosCount)
	fmt.Printf("Municipios en BD: %d\n", municipiosCount)

	// Verificar Parroquias
	var parroquiasCount int64
	db.Model(&models.Parroquia{}).Count(&parroquiasCount)
	fmt.Printf("Parroquias en BD: %d\n", parroquiasCount)

	// Mostrar algunos ejemplos
	if estadosCount > 0 {
		var estados []models.Estado
		db.Limit(3).Find(&estados)
		fmt.Println("Ejemplos de Estados:")
		for _, estado := range estados {
			fmt.Printf("  - ID: %d, Nombre: %s\n", estado.ID, estado.Nombre)
		}
	}
} 