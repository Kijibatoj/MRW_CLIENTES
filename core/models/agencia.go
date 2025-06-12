package models

import "time"

type Agencia struct {
	ID                    uint      `gorm:"primaryKey;autoIncrement"`
	Codigo                string    `gorm:"type:varchar(20);unique;not null"`
	Nombre                string    `gorm:"type:varchar(100);not null"`
	TipoDeIdentificacion  string    `gorm:"type:varchar(10)"`
	NumeroDeIdentificacion string   `gorm:"type:varchar(20)"`
	Direccion             string    `gorm:"type:varchar(255)"`
	Telefono              string    `gorm:"type:varchar(20)"`
	Activo                bool      `gorm:"default:true"`
	AgenteSustitutoID     *uint     `gorm:"default:null"`
	EstadoID              uint      `gorm:"not null"`
	Mencion               string    `gorm:"type:varchar(100)"`
	CentroEnvio           string    `gorm:"type:varchar(100)"`
	FechaDeCreacion       time.Time `gorm:"autoCreateTime"`
	FechaActualizacion    time.Time `gorm:"autoUpdateTime"`
	PlataformaID          *uint     `gorm:"default:null"`
	Latitud               float64
	Longitud              float64
} 