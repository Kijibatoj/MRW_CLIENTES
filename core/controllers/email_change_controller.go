package controllers

import (
	"fmt"
	"net/http"
	"time"

	"math/rand"


	"github.com/gin-gonic/gin"
	"mrwclientes_core/models"
	"mrwclientes_core/services"
	"gorm.io/gorm"
)

type EmailChangeController struct {
	DB           *gorm.DB
	EmailService *services.EmailService
}

func NewEmailChangeController(db *gorm.DB) *EmailChangeController {
	return &EmailChangeController{
		DB:           db,
		EmailService: services.NewEmailService(),
	}
}

// RequestEmailChange solicita un cambio de correo electrónico
func (ecc *EmailChangeController) RequestEmailChange(c *gin.Context) {
	var request struct {
		NewEmail string `json:"new_email" binding:"required,email"`
	}

	if err := c.ShouldBindJSON(&request); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Obtener el usuario actual del contexto o token
	// Por ahora, vamos a usar el email del header Authorization si existe
	userEmail := c.GetHeader("User-Email")
	if userEmail == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Usuario no autenticado"})
		return
	}

	// Buscar usuario actual
	var usuario models.Usuario
	if err := ecc.DB.Where("correo = ?", userEmail).First(&usuario).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			c.JSON(http.StatusNotFound, gin.H{"error": "Usuario no encontrado"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error en la base de datos"})
		return
	}

	// Verificar que el nuevo email no esté en uso
	var existingUser models.Usuario
	if err := ecc.DB.Where("correo = ?", request.NewEmail).First(&existingUser).Error; err == nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "El correo electrónico ya está en uso"})
		return
	}

	// Generar código de verificación
	code := fmt.Sprintf("%06d", rand.Intn(1000000))
	expiracion := time.Now().UTC().Add(15 * time.Minute)

	// Buscar o crear registro de cambio de email
	var emailChange models.EmailChange
	if err := ecc.DB.Where("usuario_id = ?", usuario.ID).First(&emailChange).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			// Crear nuevo registro
			emailChange = models.EmailChange{
				UsuarioID:    usuario.ID,
				NuevoEmail:   request.NewEmail,
				Codigo:       code,
				Expiracion:   expiracion,
				Verificado:   false,
			}
			if err := ecc.DB.Create(&emailChange).Error; err != nil {
				c.JSON(http.StatusInternalServerError, gin.H{"error": "Error al crear solicitud de cambio"})
				return
			}
		} else {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Error en la base de datos"})
			return
		}
	} else {
		// Actualizar registro existente
		emailChange.NuevoEmail = request.NewEmail
		emailChange.Codigo = code
		emailChange.Expiracion = expiracion
		emailChange.Verificado = false
		if err := ecc.DB.Save(&emailChange).Error; err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Error al actualizar solicitud de cambio"})
			return
		}
	}

	// Enviar código al nuevo email
	if err := ecc.EmailService.SendEmailChangeCode(request.NewEmail, code); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error enviando código de verificación"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Código de verificación enviado al nuevo correo electrónico",
	})
}

// VerifyEmailChange verifica el código y cambia el correo
func (ecc *EmailChangeController) VerifyEmailChange(c *gin.Context) {
	var request struct {
		Code string `json:"code" binding:"required"`
	}

	if err := c.ShouldBindJSON(&request); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Obtener el usuario actual del contexto
	userEmail := c.GetHeader("User-Email")
	if userEmail == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Usuario no autenticado"})
		return
	}

	// Buscar usuario actual
	var usuario models.Usuario
	if err := ecc.DB.Where("correo = ?", userEmail).First(&usuario).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Usuario no encontrado"})
		return
	}

	// Buscar solicitud de cambio de email
	var emailChange models.EmailChange
	if err := ecc.DB.Where("usuario_id = ? AND codigo = ?", usuario.ID, request.Code).First(&emailChange).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			c.JSON(http.StatusBadRequest, gin.H{"error": "Código de verificación inválido"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error en la base de datos"})
		return
	}

	// Verificar si el código ha expirado
	if time.Now().UTC().After(emailChange.Expiracion) {
		c.JSON(http.StatusBadRequest, gin.H{"error": "El código de verificación ha expirado"})
		return
	}

	// Verificar que el nuevo email no esté en uso por otro usuario
	var existingUser models.Usuario
	if err := ecc.DB.Where("correo = ? AND id != ?", emailChange.NuevoEmail, usuario.ID).First(&existingUser).Error; err == nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "El correo electrónico ya está en uso"})
		return
	}

	// Actualizar el correo del usuario
	usuario.Correo = emailChange.NuevoEmail
	if err := ecc.DB.Save(&usuario).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error al actualizar el correo"})
		return
	}

	// Marcar como verificado
	emailChange.Verificado = true
	if err := ecc.DB.Save(&emailChange).Error; err != nil {
		fmt.Printf("Error updating email change record: %v\n", err)
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Correo electrónico actualizado exitosamente",
		"new_email": emailChange.NuevoEmail,
	})
}

// ResendEmailChangeCode reenvía el código de verificación
func (ecc *EmailChangeController) ResendEmailChangeCode(c *gin.Context) {
	// Obtener el usuario actual del contexto
	userEmail := c.GetHeader("User-Email")
	if userEmail == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Usuario no autenticado"})
		return
	}

	// Buscar usuario actual
	var usuario models.Usuario
	if err := ecc.DB.Where("correo = ?", userEmail).First(&usuario).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Usuario no encontrado"})
		return
	}

	// Buscar solicitud de cambio de email activa
	var emailChange models.EmailChange
	if err := ecc.DB.Where("usuario_id = ? AND verificado = ?", usuario.ID, false).First(&emailChange).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			c.JSON(http.StatusBadRequest, gin.H{"error": "No hay solicitud de cambio de email activa"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error en la base de datos"})
		return
	}

	// Generar nuevo código
	code := fmt.Sprintf("%06d", rand.Intn(1000000))
	expiracion := time.Now().UTC().Add(15 * time.Minute)

	// Actualizar código y expiración
	emailChange.Codigo = code
	emailChange.Expiracion = expiracion
	if err := ecc.DB.Save(&emailChange).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error al actualizar código"})
		return
	}

	// Reenviar código
	if err := ecc.EmailService.SendEmailChangeCode(emailChange.NuevoEmail, code); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error enviando código de verificación"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Código de verificación reenviado",
	})
} 