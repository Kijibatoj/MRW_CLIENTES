package models

import "time"

type Envio struct {
	ID              uint      `gorm:"primaryKey;autoIncrement"`
	DestinatarioID  uint      `gorm:"not null"`
	Status          string    `gorm:"type:varchar(50);not null"`
	CpyCode         string    `gorm:"type:varchar(50)"`
	Cedula          string    `gorm:"type:varchar(20)"`
	Nombre          string    `gorm:"type:varchar(100)"`
	Telefono        string    `gorm:"type:varchar(20)"`
	Correo          string    `gorm:"type:varchar(150)"`
	Resguardado     bool      `gorm:"default:false"`
	EstadoID        uint      `gorm:"not null"`
	AgenciaID       uint      `gorm:"not null"`
	MunicipioID     uint      `gorm:"not null"`
	Poblacion       string    `gorm:"type:varchar(100)"`
	Direccion       string    `gorm:"type:varchar(255)"`
	Contenido       string    `gorm:"type:varchar(255)"`
	FechaCreacion   time.Time `gorm:"autoCreateTime"`
	FechaActualizacion time.Time `gorm:"autoUpdateTime"`
} 