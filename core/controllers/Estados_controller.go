package controllers

import (
	"net/http"
	"strconv"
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

// Consultar todos los municipios (con filtro opcional por estado)
func (ec *EstadosController) ListarMunicipios(c *gin.Context) {
	var municipios []models.Municipio
	query := ec.DB
	
	// Si se proporciona estado_id como parámetro, filtrar por estado
	if estadoID := c.Query("estado_id"); estadoID != "" {
		if id, err := strconv.ParseUint(estadoID, 10, 32); err == nil {
			query = query.Where("estado_id = ?", uint(id))
		}
	}
	
	// Si se proporciona estado_nombre como parámetro, buscar por nombre del estado
	if estadoNombre := c.Query("estado_nombre"); estadoNombre != "" {
		var estado models.Estado
		if err := ec.DB.Where("nombre = ?", estadoNombre).First(&estado).Error; err == nil {
			query = query.Where("estado_id = ?", estado.ID)
		}
	}
	
	if err := query.Find(&municipios).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudieron obtener los municipios"})
		return
	}
	c.JSON(http.StatusOK, municipios)
}

// Consultar todas las parroquias (con filtro opcional por municipio)
func (ec *EstadosController) ListarParroquias(c *gin.Context) {
	var parroquias []models.Parroquia
	query := ec.DB
	
	// Si se proporciona municipio_id como parámetro, filtrar por municipio
	if municipioID := c.Query("municipio_id"); municipioID != "" {
		if id, err := strconv.ParseUint(municipioID, 10, 32); err == nil {
			query = query.Where("municipio_id = ?", uint(id))
		}
	}
	
	// Si se proporciona municipio_nombre como parámetro, buscar por nombre del municipio
	if municipioNombre := c.Query("municipio_nombre"); municipioNombre != "" {
		var municipio models.Municipio
		if err := ec.DB.Where("nombre = ?", municipioNombre).First(&municipio).Error; err == nil {
			query = query.Where("municipio_id = ?", municipio.ID)
		}
	}
	
	if err := query.Find(&parroquias).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudieron obtener las parroquias"})
		return
	}
	c.JSON(http.StatusOK, parroquias)
}
