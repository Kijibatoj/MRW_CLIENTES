package controllers

import (
	"crypto/rand"
	"fmt"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
	"golang.org/x/crypto/bcrypt"
	"gorm.io/gorm"

	"mrwclientes_core/models"
	"mrwclientes_core/services"
)

type PasswordResetController struct {
	db           *gorm.DB
	emailService *services.EmailService
}

func NewPasswordResetController(db *gorm.DB) *PasswordResetController {
	return &PasswordResetController{
		db:           db,
		emailService: services.NewEmailService(),
	}
}

// RequestPasswordReset solicita el envío de un código de recuperación
func (prc *PasswordResetController) RequestPasswordReset(c *gin.Context) {
	var request struct {
		Email string `json:"email" binding:"required,email"`
	}

	if err := c.ShouldBindJSON(&request); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Datos inválidos",
			"message": err.Error(),
		})
		return
	}

	// Verificar si el usuario existe
	var user models.Usuario
	if err := prc.db.Where("correo = ?", request.Email).First(&user).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			c.JSON(http.StatusNotFound, gin.H{
				"error":   "Usuario no encontrado",
				"message": "No existe una cuenta con este correo electrónico",
			})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Error interno del servidor",
			"message": "Error al verificar el usuario",
		})
		return
	}

	// Generar token único
	token, err := prc.generateToken()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Error interno del servidor",
			"message": "Error al generar el token de recuperación",
		})
		return
	}

	// Crear registro de recuperación de contraseña
	passwordReset := models.PasswordReset{
		Email:     request.Email,
		Token:     token,
		ExpiresAt: time.Now().Add(15 * time.Minute), // Token válido por 15 minutos
		Used:      false,
	}

	// Eliminar tokens anteriores no utilizados para este email
	prc.db.Where("email = ? AND used = ?", request.Email, false).Delete(&models.PasswordReset{})

	// Guardar nuevo token
	if err := prc.db.Create(&passwordReset).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Error interno del servidor",
			"message": "Error al guardar el token de recuperación",
		})
		return
	}

	// Enviar email con el código
	if err := prc.emailService.SendPasswordResetEmail(request.Email, token); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Error al enviar email",
			"message": "No se pudo enviar el código de recuperación",
		})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Código de recuperación enviado exitosamente",
		"email":   request.Email,
	})
}

// VerifyResetCode verifica el código de recuperación
func (prc *PasswordResetController) VerifyResetCode(c *gin.Context) {
	var request struct {
		Email string `json:"email" binding:"required,email"`
		Token string `json:"token" binding:"required"`
	}

	if err := c.ShouldBindJSON(&request); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Datos inválidos",
			"message": err.Error(),
		})
		return
	}

	// Buscar el token
	var passwordReset models.PasswordReset
	if err := prc.db.Where("email = ? AND token = ? AND used = ?", request.Email, request.Token, false).First(&passwordReset).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			c.JSON(http.StatusBadRequest, gin.H{
				"error":   "Código inválido",
				"message": "El código de recuperación no es válido o ya fue utilizado",
			})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Error interno del servidor",
			"message": "Error al verificar el código",
		})
		return
	}

	// Verificar si el token ha expirado
	if time.Now().After(passwordReset.ExpiresAt) {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Código expirado",
			"message": "El código de recuperación ha expirado",
		})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Código verificado exitosamente",
		"valid":   true,
	})
}

// ResetPassword cambia la contraseña usando el código verificado
func (prc *PasswordResetController) ResetPassword(c *gin.Context) {
	var request struct {
		Email       string `json:"email" binding:"required,email"`
		Token       string `json:"token" binding:"required"`
		NewPassword string `json:"new_password" binding:"required,min=6"`
	}

	if err := c.ShouldBindJSON(&request); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Datos inválidos",
			"message": err.Error(),
		})
		return
	}

	// Buscar el token
	var passwordReset models.PasswordReset
	if err := prc.db.Where("email = ? AND token = ? AND used = ?", request.Email, request.Token, false).First(&passwordReset).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			c.JSON(http.StatusBadRequest, gin.H{
				"error":   "Código inválido",
				"message": "El código de recuperación no es válido o ya fue utilizado",
			})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Error interno del servidor",
			"message": "Error al verificar el código",
		})
		return
	}

	// Verificar si el token ha expirado
	if time.Now().After(passwordReset.ExpiresAt) {
		c.JSON(http.StatusBadRequest, gin.H{
			"error":   "Código expirado",
			"message": "El código de recuperación ha expirado",
		})
		return
	}

	// Buscar el usuario
	var user models.Usuario
	if err := prc.db.Where("correo = ?", request.Email).First(&user).Error; err != nil {
		c.JSON(http.StatusNotFound, gin.H{
			"error":   "Usuario no encontrado",
			"message": "No existe una cuenta con este correo electrónico",
		})
		return
	}

	// Encriptar nueva contraseña
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(request.NewPassword), bcrypt.DefaultCost)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Error interno del servidor",
			"message": "Error al encriptar la contraseña",
		})
		return
	}

	// Actualizar contraseña del usuario
	if err := prc.db.Model(&user).Update("contrasena", string(hashedPassword)).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{
			"error":   "Error interno del servidor",
			"message": "Error al actualizar la contraseña",
		})
		return
	}

	// Marcar token como usado
	if err := prc.db.Model(&passwordReset).Update("used", true).Error; err != nil {
		// Log el error pero no fallar la operación
		fmt.Printf("Error al marcar token como usado: %v\n", err)
	}

	c.JSON(http.StatusOK, gin.H{
		"message": "Contraseña actualizada exitosamente",
	})
}

// generateToken genera un código único de 6 dígitos
func (prc *PasswordResetController) generateToken() (string, error) {
	bytes := make([]byte, 4)
	if _, err := rand.Read(bytes); err != nil {
		return "", err
	}
	
	// Convertir a número y obtener 6 dígitos
	num := 0
	for i := 0; i < 4; i++ {
		num = num*256 + int(bytes[i])
	}
	
	// Asegurar que sea de 6 dígitos (entre 100000 y 999999)
	code := (num % 900000) + 100000
	
	return fmt.Sprintf("%06d", code), nil
} 