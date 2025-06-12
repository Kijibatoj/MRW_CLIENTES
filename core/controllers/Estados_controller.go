package controllers

import (
	"net/http"
	"github.com/gin-gonic/gin"
	"mrwclientes_core/models"
	"gorm.io/gorm"
)

type EstadosController struct {
	DB *gorm.DB
}

func NewEstadosController(db *gorm.DB) *EstadosController {
	return &EstadosController{DB: db}
}

// Consultar todos los estados
func (ec *EstadosController) ListarEstados(c *gin.Context) {
	var estados []models.Estado
	if err := ec.DB.Find(&estados).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudieron obtener los estados"})
		return
	}
	c.JSON(http.StatusOK, estados)
}

// Consultar todos los municipios
func (ec *EstadosController) ListarMunicipios(c *gin.Context) {
	var municipios []models.Municipio
	if err := ec.DB.Find(&municipios).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudieron obtener los municipios"})
		return
	}
	c.JSON(http.StatusOK, municipios)
}

// Consultar todas las parroquias
func (ec *EstadosController) ListarParroquias(c *gin.Context) {
	var parroquias []models.Parroquia
	if err := ec.DB.Find(&parroquias).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudieron obtener las parroquias"})
		return
	}
	c.JSON(http.StatusOK, parroquias)
}
