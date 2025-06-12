package main

import (
	"encoding/json"
	"fmt"
	"io/ioutil"
	"log"
	"os"
	"strings"

	"gorm.io/driver/postgres"
	"github.com/joho/godotenv"
	"gorm.io/gorm"

	"mrwclientes_core/models"
)

type MunicipioJSON struct {
	Nombre     string   `json:"municipio"`
	Parroquias []string `json:"parroquias"`
}

type EstadoJSON struct {
	Nombre     string          `json:"estado"`
	Codigo     string          `json:"iso_31662"`
	IDEstado   int             `json:"id_estado"`
	Municipios []MunicipioJSON `json:"municipios"`
}

func safeTruncate(db *gorm.DB, table string) {
	// Intenta truncar la tabla, ignora el error si no existe
	res := db.Exec(fmt.Sprintf("TRUNCATE %s RESTART IDENTITY CASCADE", table))
	if resErr := res.Error; resErr != nil {
		if strings.Contains(resErr.Error(), "no existe la relación") {
			log.Printf("Tabla %s no existe, se omite el truncate", table)
		} else {
			log.Printf("Error truncando %s: %v", table, resErr)
		}
	}
}

func main() {
	// Cargar variables de entorno
	if err := godotenv.Load(); err != nil {
		log.Fatal("Error loading .env file")
	}

	dsn := os.Getenv("DB_DSN")
	if dsn == "" {
		dsn = fmt.Sprintf(
			"host=%s user=%s password=%s dbname=%s port=%s sslmode=disable",
			os.Getenv("DB_HOST"),
			os.Getenv("DB_USER"),
			os.Getenv("DB_PASSWORD"),
			os.Getenv("DB_NAME"),
			os.Getenv("DB_PORT"),
		)
	}
	db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatalf("Error conectando a la base de datos: %v", err)
	}

	// AutoMigrate para asegurar que las tablas existen y están correctas
	if err := db.AutoMigrate(
		&models.Estado{},
		&models.Municipio{},
		&models.Parroquia{},
	); err != nil {
		log.Fatalf("Error en AutoMigrate: %v", err)
	}

	// Leer el archivo JSON
	jsonPath := "data/venezuela.json"
	data, err := ioutil.ReadFile(jsonPath)
	if err != nil {
		log.Fatalf("No se pudo leer el archivo JSON: %v", err)
	}

	var estados []EstadoJSON
	if err := json.Unmarshal(data, &estados); err != nil {
		log.Fatalf("Error parseando el JSON: %v", err)
	}

	// Limpiar tablas (usar nombres singulares por convención GORM, pero tolerante a errores)
	safeTruncate(db, "parroquia")
	safeTruncate(db, "municipio")
	safeTruncate(db, "estado")

	// Insertar datos
	for _, estado := range estados {
		estadoModel := models.Estado{
			Nombre: estado.Nombre,
			Codigo: estado.Codigo, // iso_31662 como Codigo
			PaisID: 1,
			Activo: true,
		}
		if err := db.Create(&estadoModel).Error; err != nil {
			log.Fatalf("Error insertando estado %s: %v", estado.Nombre, err)
		}
		for _, municipio := range estado.Municipios {
			municipioModel := models.Municipio{
				Nombre: municipio.Nombre,
				EstadoID: estadoModel.ID,
			}
			if err := db.Create(&municipioModel).Error; err != nil {
				log.Fatalf("Error insertando municipio %s: %v", municipio.Nombre, err)
			}
			for _, parroquia := range municipio.Parroquias {
				parroquiaModel := models.Parroquia{
					Nombre: parroquia,
					Codigo: "",
					MunicipioID: municipioModel.ID,
				}
				if err := db.Create(&parroquiaModel).Error; err != nil {
					log.Fatalf("Error insertando parroquia %s: %v", parroquia, err)
				}
			}
		}
	}

	fmt.Println("Seed completado exitosamente.")
} 