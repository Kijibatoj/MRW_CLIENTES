package models

import "time"

type Estado struct {
	ID        uint      `gorm:"primaryKey;autoIncrement" json:"id"`
	PaisID    uint      `gorm:"not null" json:"pais_id"`
	Nombre    string    `gorm:"type:varchar(100);not null" json:"Nombre"`
	Codigo    string    `gorm:"type:varchar(10);not null" json:"codigo"`
	Activo    bool      `gorm:"default:true" json:"activo"`
	FechaCreacion time.Time `gorm:"autoCreateTime" json:"fecha_creacion"`
	FechaActualizacion time.Time `gorm:"autoUpdateTime" json:"fecha_actualizacion"`
} 