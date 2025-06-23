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
		Logger: logger.Default.LogMode(logger.Info),
	})
	if err != nil {
		log.Fatal("Failed to connect to database:", err)
	}

	fmt.Println("🚀 Iniciando migraciones...")
	
	// Lista de modelos con nombres descriptivos
	modelsToMigrate := []struct {
		Model interface{}
		Name  string
	}{
		{&models.Usuario{}, "Usuario"},
		{&models.Estado{}, "Estado"},
		{&models.Municipio{}, "Municipio"},
		{&models.Parroquia{}, "Parroquia"},
		{&models.Agencia{}, "Agencia"},
		{&models.EnviosStatus{}, "EnviosStatus"},
		{&models.Envio{}, "Envio"},
	}

	// Migrar cada modelo individualmente con logging
	for _, modelInfo := range modelsToMigrate {
		fmt.Printf("📦 Migrando modelo: %s\n", modelInfo.Name)
		if err := db.AutoMigrate(modelInfo.Model); err != nil {
			log.Printf("❌ Error migrando %s: %v", modelInfo.Name, err)
			log.Fatal("Migration failed for:", modelInfo.Name)
		} else {
			fmt.Printf("✅ Migración exitosa: %s\n", modelInfo.Name)
		}
	}

	fmt.Println("🎉 ¡Todas las migraciones completadas exitosamente!")
} 