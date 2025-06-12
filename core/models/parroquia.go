package models

import "time"

type Parroquia struct {
	ID        uint      `gorm:"primaryKey;autoIncrement"`
	Nombre    string    `gorm:"type:varchar(100);not null"`
	Codigo    string    `gorm:"type:varchar(10);not null"`
	MunicipioID uint    `gorm:"not null"`
	FechaCreacion time.Time `gorm:"autoCreateTime"`
	FechaActualizacion time.Time `gorm:"autoUpdateTime"`
} 