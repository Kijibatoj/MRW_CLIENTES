package models

import "time"

type Usuario struct {
	ID           uint      `gorm:"primaryKey;autoIncrement" json:"id"`
	Nombre       string    `gorm:"type:varchar(100);not null" json:"nombre"`
	Apellido     string    `gorm:"type:varchar(100);not null" json:"apellido"`
	Correo       string    `gorm:"type:varchar(150);unique;not null" json:"correo"`
	Telefono     string    `gorm:"type:varchar(20)" json:"telefono"`
	Direccion    string    `gorm:"type:varchar(255)" json:"direccion"`
	Ciudad       string    `gorm:"type:varchar(100)" json:"ciudad"`
	Contrasena   string    `gorm:"type:varchar(255);not null" json:"contrasena"`
	FechaNacimiento string `gorm:"type:date" json:"fecha_nacimiento"`
	Genero       string    `gorm:"type:char(1)" json:"genero"`
	Documento    string    `gorm:"type:varchar(20)" json:"documento"`
	TipoDocumento string   `gorm:"type:varchar(20)" json:"tipo_documento"`
	Rol          string    `gorm:"type:varchar(50);default:'usuario'" json:"rol"`
	Activo       bool      `gorm:"default:true" json:"activo"`
	// Campos para verificación de correo
	EmailVerificado bool      `gorm:"default:false" json:"email_verificado"`
	CodigoOTP      string    `gorm:"type:varchar(6)" json:"codigo_otp"`
	OTPExpiracion  *time.Time `gorm:"null" json:"otp_expiracion"`
	FechaCreacion time.Time `gorm:"autoCreateTime" json:"fecha_creacion"`
	FechaActualizacion time.Time `gorm:"autoUpdateTime" json:"fecha_actualizacion"`
} 