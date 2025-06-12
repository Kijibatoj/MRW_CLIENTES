package models

import "time"

type Municipio struct {
	ID        uint      `gorm:"primaryKey;autoIncrement"`
	Nombre    string    `gorm:"type:varchar(100);not null"`
	EstadoID  uint      `gorm:"not null"`
	FechaCreacion time.Time `gorm:"autoCreateTime"`
	FechaActualizacion time.Time `gorm:"autoUpdateTime"`
} 