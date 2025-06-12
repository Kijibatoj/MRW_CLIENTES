package models

import "time"

type EnviosStatus struct {
	ID        uint      `gorm:"primaryKey;autoIncrement"`
	Status    string    `gorm:"type:varchar(50);not null"`
	FechaCreacion time.Time `gorm:"autoCreateTime"`
	FechaActualizacion time.Time `gorm:"autoUpdateTime"`
} 