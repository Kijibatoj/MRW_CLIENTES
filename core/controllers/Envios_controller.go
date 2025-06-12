package controllers

import (
	"net/http"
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
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}
	if err := ec.DB.Create(&envio).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudo crear el envío"})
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
