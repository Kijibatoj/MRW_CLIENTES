package models

import "time"

type Estado struct {
	ID        uint      `gorm:"primaryKey;autoIncrement"`
	PaisID    uint      `gorm:"not null"`
	Nombre    string    `gorm:"type:varchar(100);not null"`
	Codigo    string    `gorm:"type:varchar(10);not null"`
	Activo    bool      `gorm:"default:true"`
	FechaCreacion time.Time `gorm:"autoCreateTime"`
	FechaActualizacion time.Time `gorm:"autoUpdateTime"`
} 