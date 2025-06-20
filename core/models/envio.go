package models

import "time"

type Envio struct {
	ID                        uint32    `gorm:"primaryKey;autoIncrement;not null" json:"id"`
	// Datos del remitente
	RemitenteNombre          string    `gorm:"type:varchar(100)" json:"remitente_nombre"`
	RemitenteDoc             string    `gorm:"type:varchar(20)" json:"remitente_doc"`
	RemitenteTelefono        string    `gorm:"type:varchar(20)" json:"remitente_telefono"`
	RemitenteEmail           string    `gorm:"type:varchar(150)" json:"remitente_email"`
	RemitenteCiudad          string    `gorm:"type:varchar(100)" json:"remitente_ciudad"`
	
	// Datos del destinatario
	DestinatarioTipoDoc      string    `gorm:"type:varchar(5)" json:"destinatario_tipo_doc"`
	DestinatarioDoc          string    `gorm:"type:varchar(20)" json:"destinatario_doc"`
	DestinatarioNombre       string    `gorm:"type:varchar(100)" json:"destinatario_nombre"`
	DestinatarioApellido     string    `gorm:"type:varchar(100)" json:"destinatario_apellido"`
	DestinatarioTelefono     string    `gorm:"type:varchar(20)" json:"destinatario_telefono"`
	DestinatarioEmail        string    `gorm:"type:varchar(150)" json:"destinatario_email"`
	DestinatarioDireccion    string    `gorm:"type:varchar(255)" json:"destinatario_direccion"`
	DestinatarioEstado       string    `gorm:"type:varchar(100)" json:"destinatario_estado"`
	DestinatarioMunicipio    string    `gorm:"type:varchar(100)" json:"destinatario_municipio"`
	DestinatarioParroquia    string    `gorm:"type:varchar(100)" json:"destinatario_parroquia"`
	
	// Datos del envío
	TipoEntrega              int       `gorm:"default:0" json:"tipo_entrega"`
	Resguardo                bool      `gorm:"default:false" json:"resguardo"`
	Contenido                string    `gorm:"type:varchar(255)" json:"contenido"`
	Estado                   string    `gorm:"type:varchar(50);default:'En proceso'" json:"estado"`
	QRData                   string    `gorm:"type:text" json:"QRData"`
	FechaEnvio               time.Time `gorm:"autoCreateTime" json:"fecha_envio"`
	FechaActualizacion       time.Time `gorm:"autoUpdateTime" json:"fecha_actualizacion"`
} 