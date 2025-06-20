package models

import "time"

type Parroquia struct {
	ID        uint      `gorm:"primaryKey;autoIncrement" json:"id"`
	Nombre    string    `gorm:"type:varchar(100);not null" json:"Nombre"`
	Codigo    string    `gorm:"type:varchar(10);not null" json:"codigo"`
	MunicipioID uint    `gorm:"not null" json:"municipio_id"`
	FechaCreacion time.Time `gorm:"autoCreateTime" json:"fecha_creacion"`
	FechaActualizacion time.Time `gorm:"autoUpdateTime" json:"fecha_actualizacion"`
} 