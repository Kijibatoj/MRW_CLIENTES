package models

import "time"

type Usuario struct {
	ID           uint      `gorm:"primaryKey;autoIncrement"`
	Nombre       string    `gorm:"type:varchar(100);not null"`
	Apellido     string    `gorm:"type:varchar(100);not null"`
	Correo       string    `gorm:"type:varchar(150);unique;not null"`
	Telefono     string    `gorm:"type:varchar(20)"`
	Direccion    string    `gorm:"type:varchar(255)"`
	Contrasena   string    `gorm:"type:varchar(255);not null"`
	FechaNacimiento string `gorm:"type:date"`
	Genero       string    `gorm:"type:char(1)"`
	Documento    string    `gorm:"type:varchar(20)"`
	TipoDocumento string   `gorm:"type:varchar(20)"`
	Rol          string    `gorm:"type:varchar(50);default:'usuario'"`
	Activo       bool      `gorm:"default:true"`
	FechaCreacion time.Time `gorm:"autoCreateTime"`
	FechaActualizacion time.Time `gorm:"autoUpdateTime"`
} 