package controllers

import (
	"net/http"
	"encoding/json"
	"fmt"
	"github.com/gin-gonic/gin"
	"mrwclientes_core/models"
	"gorm.io/gorm"
	"mrwclientes_core/middleware"
)

type EnviosController struct {
	DB *gorm.DB
}

func NewEnviosController(db *gorm.DB) *EnviosController {
	return &EnviosController{DB: db}
}

// Crear un nuevo envío
func (ec *EnviosController) CrearEnvio(c *gin.Context) {
	var envio models.Envio
	if err := c.ShouldBindJSON(&envio); err != nil {
		fmt.Printf("Error binding JSON: %v\n", err)
		c.JSON(http.StatusBadRequest, gin.H{
			"error": "Error en la estructura de datos",
			"details": err.Error(),
		})
		return
	}
	
	// Log para debug
	fmt.Printf("Datos recibidos: %+v\n", envio)
	
	// Establecer el estado inicial
	if envio.Estado == "" {
		envio.Estado = "En proceso"
	}
	
	// Asegurar que el ID esté en 0 para que GORM lo ignore en la inserción
	envio.ID = 0
	
	// Crear el envío primero para obtener el ID
	if err := ec.DB.Create(&envio).Error; err != nil {
		fmt.Printf("Error creating envio: %v\n", err)
		c.JSON(http.StatusInternalServerError, gin.H{
			"error": "No se pudo crear el envío",
			"details": err.Error(),
		})
		return
	}
	
	// Generar QR con datos del envío
	qrData := map[string]interface{}{
		"id": envio.ID,
		"codigo_guia": fmt.Sprintf("MRW%06d", envio.ID),
		"remitente_nombre": envio.RemitenteNombre,
		"remitente_doc": envio.RemitenteDoc,
		"destinatario_nombre": envio.DestinatarioNombre,
		"destinatario_doc": fmt.Sprintf("%s-%s", envio.DestinatarioTipoDoc, envio.DestinatarioDoc),
		"destinatario_direccion": envio.DestinatarioDireccion,
		"destinatario_estado": envio.DestinatarioEstado,
		"destinatario_municipio": envio.DestinatarioMunicipio,
		"destinatario_parroquia": envio.DestinatarioParroquia,
		"contenido": envio.Contenido,
		"estado": envio.Estado,
		"fecha_envio": envio.FechaEnvio,
		"tipo_entrega": envio.TipoEntrega,
		"resguardo": envio.Resguardo,
	}
	
	qrJSON, err := json.Marshal(qrData)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error generando QR"})
		return
	}
	
	// Actualizar el envío con el QR
	envio.QRData = string(qrJSON)
	if err := ec.DB.Save(&envio).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error actualizando QR"})
		return
	}
	
	c.JSON(http.StatusCreated, envio)
}

// Consultar todos los envíos
func (ec *EnviosController) ListarEnvios(c *gin.Context) {
	var envios []models.Envio
	if err := ec.DB.Find(&envios).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudieron obtener los envíos"})
		return
	}
	c.JSON(http.StatusOK, envios)
}

// Consultar envíos precargados (donde el usuario actual es el remitente)
func (ec *EnviosController) ListarEnviosPrecargados(c *gin.Context) {
	// Obtener el email del usuario actual del contexto
	email, exists := c.Get("email")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Usuario no autenticado"})
		return
	}

	userEmail, ok := email.(string)
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error obteniendo información del usuario"})
		return
	}

	var envios []models.Envio
	if err := ec.DB.Where("remitente_email = ?", userEmail).Find(&envios).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudieron obtener los envíos precargados"})
		return
	}
	c.JSON(http.StatusOK, envios)
}

// Consultar envíos realizados (donde el usuario actual es el destinatario)
func (ec *EnviosController) ListarEnviosRealizados(c *gin.Context) {
	// Obtener el email del usuario actual del contexto
	email, exists := c.Get("email")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Usuario no autenticado"})
		return
	}

	userEmail, ok := email.(string)
	if !ok {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error obteniendo información del usuario"})
		return
	}

	var envios []models.Envio
	if err := ec.DB.Where("destinatario_email = ?", userEmail).Find(&envios).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudieron obtener los envíos realizados"})
		return
	}
	c.JSON(http.StatusOK, envios)
}

// Consultar un envío por ID
func (ec *EnviosController) ObtenerEnvio(c *gin.Context) {
	id := c.Param("id")
	var envio models.Envio
	if err := ec.DB.First(&envio, id).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Envío no encontrado"})
		return
	}
	c.JSON(http.StatusOK, envio)
}

// Consultar todos los estatus de envíos
func (ec *EnviosController) ListarEnviosEstatuses(c *gin.Context) {
	var estatuses []models.EnviosStatus
	if err := ec.DB.Find(&estatuses).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudieron obtener los estatus"})
		return
	}
	c.JSON(http.StatusOK, estatuses)
}

// Exportar el AuthMiddleware para uso externo
var AuthMiddleware = middleware.AuthMiddleware
