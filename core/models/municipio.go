package models

import "time"

type Municipio struct {
	ID        uint      `gorm:"primaryKey;autoIncrement" json:"id"`
	Nombre    string    `gorm:"type:varchar(100);not null" json:"Nombre"`
	EstadoID  uint      `gorm:"not null" json:"estado_id"`
	FechaCreacion time.Time `gorm:"autoCreateTime" json:"fecha_creacion"`
	FechaActualizacion time.Time `gorm:"autoUpdateTime" json:"fecha_actualizacion"`
} 