package models

import "time"

type EmailChange struct {
	ID           uint      `gorm:"primaryKey;autoIncrement" json:"id"`
	UsuarioID    uint      `gorm:"not null" json:"usuario_id"`
	NuevoEmail   string    `gorm:"type:varchar(150);not null" json:"nuevo_email"`
	Codigo       string    `gorm:"type:varchar(6);not null" json:"codigo"`
	Expiracion   time.Time `gorm:"not null" json:"expiracion"`
	Verificado   bool      `gorm:"default:false" json:"verificado"`
	FechaCreacion time.Time `gorm:"autoCreateTime" json:"fecha_creacion"`
	FechaActualizacion time.Time `gorm:"autoUpdateTime" json:"fecha_actualizacion"`
	
	// Relación con Usuario
	Usuario Usuario `gorm:"foreignKey:UsuarioID" json:"usuario"`
} 