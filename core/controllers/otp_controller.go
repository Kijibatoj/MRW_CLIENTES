package controllers

import (
	"fmt"
	"net/http"
	"time"
	"strings"

	"github.com/gin-gonic/gin"
	"mrwclientes_core/models"
	"mrwclientes_core/services"
	"gorm.io/gorm"
)

type OTPController struct {
	DB           *gorm.DB
	EmailService *services.EmailService
}

func NewOTPController(db *gorm.DB) *OTPController {
	return &OTPController{
		DB:           db,
		EmailService: services.NewEmailService(),
	}
}

// SendOTP genera y envía un código OTP al usuario
func (oc *OTPController) SendOTP(c *gin.Context) {
	var request struct {
		Email string `json:"email" binding:"required"`
	}

	if err := c.ShouldBindJSON(&request); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Buscar usuario por email
	var usuario models.Usuario
	if err := oc.DB.Where("correo = ?", request.Email).First(&usuario).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			c.JSON(http.StatusNotFound, gin.H{"error": "Usuario no encontrado"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error en la base de datos"})
		return
	}

	// Verificar si el usuario ya está verificado
	if usuario.EmailVerificado {
		c.JSON(http.StatusBadRequest, gin.H{"error": "El email ya está verificado"})
		return
	}

	// Generar nuevo código OTP
	otp := oc.EmailService.GenerateOTP()
	expiracion := time.Now().UTC().Add(15 * time.Minute) // OTP válido por 15 minutos

	// Actualizar usuario con el nuevo OTP
	usuario.CodigoOTP = otp
	usuario.OTPExpiracion = &expiracion

	if err := oc.DB.Save(&usuario).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error guardando OTP"})
		return
	}

	// Enviar email con el código OTP
	if err := oc.EmailService.SendOTP(usuario.Correo, otp); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error enviando email"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"mensaje": "Código OTP enviado exitosamente",
		"email":   usuario.Correo,
	})
}

// VerifyOTP verifica el código OTP ingresado por el usuario
func (oc *OTPController) VerifyOTP(c *gin.Context) {
	var request struct {
		Email string `json:"email" binding:"required"`
		OTP   string `json:"otp" binding:"required"`
	}

	if err := c.ShouldBindJSON(&request); err != nil {
		fmt.Printf("Error binding JSON: %v\n", err)
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	fmt.Printf("Received OTP verification request - Email: %s, OTP: %s\n", request.Email, request.OTP)

	// Buscar usuario por email
	var usuario models.Usuario
	if err := oc.DB.Where("correo = ?", request.Email).First(&usuario).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			fmt.Printf("❌ Usuario no encontrado: %s\n", request.Email)
			c.JSON(http.StatusNotFound, gin.H{"error": "Usuario no encontrado"})
			return
		}
		fmt.Printf("❌ Error en BD: %v\n", err)
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error en la base de datos"})
		return
	}

	fmt.Printf("✅ Usuario encontrado: %s, ID: %d\n", usuario.Correo, usuario.ID)

	// Verificar si el usuario ya está verificado
	if usuario.EmailVerificado {
		fmt.Printf("❌ Usuario ya verificado: %s\n", request.Email)
		c.JSON(http.StatusBadRequest, gin.H{"error": "El email ya está verificado"})
		return
	}

	fmt.Printf("✅ Usuario no verificado, continuando...\n")

	// Verificar si el OTP existe
	if usuario.CodigoOTP == "" {
		fmt.Printf("❌ OTP vacío para usuario: %s\n", request.Email)
		c.JSON(http.StatusBadRequest, gin.H{"error": "No se ha generado un código OTP"})
		return
	}

	fmt.Printf("✅ OTP existe: '%s'\n", usuario.CodigoOTP)

	// Verificar si el OTP ha expirado
	if usuario.OTPExpiracion == nil {
		fmt.Printf("❌ OTPExpiracion es NULL para usuario: %s\n", request.Email)
		c.JSON(http.StatusBadRequest, gin.H{"error": "El código OTP ha expirado"})
		return
	}

	now := time.Now().UTC()
	if now.After(*usuario.OTPExpiracion) {
		fmt.Printf("❌ OTP expirado - Now: %v, Expiration: %v, Diff: %v\n", 
			now, *usuario.OTPExpiracion, now.Sub(*usuario.OTPExpiracion))
		c.JSON(http.StatusBadRequest, gin.H{"error": "El código OTP ha expirado"})
		return
	}

	fmt.Printf("✅ OTP no expirado - Now: %v, Expiration: %v, Remaining: %v\n", 
		now, *usuario.OTPExpiracion, (*usuario.OTPExpiracion).Sub(now))

	// Verificar si el OTP es correcto
	storedOTP := strings.TrimSpace(usuario.CodigoOTP)
	receivedOTP := strings.TrimSpace(request.OTP)
	
	fmt.Printf("Comparing OTP - Stored: '%s' (len=%d), Received: '%s' (len=%d)\n", 
		storedOTP, len(storedOTP), receivedOTP, len(receivedOTP))
	
	if storedOTP != receivedOTP {
		fmt.Printf("OTP mismatch! Stored: '%s', Received: '%s'\n", storedOTP, receivedOTP)
		c.JSON(http.StatusBadRequest, gin.H{"error": "Código OTP incorrecto"})
		return
	}
	
	fmt.Printf("OTP verification successful for user: %s\n", usuario.Correo)

	// Marcar email como verificado y limpiar OTP
	usuario.EmailVerificado = true
	usuario.CodigoOTP = ""
	usuario.OTPExpiracion = nil

	if err := oc.DB.Save(&usuario).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error actualizando usuario"})
		return
	}

	// Enviar email de bienvenida
	go func() {
		_ = oc.EmailService.SendWelcomeEmail(usuario.Correo, usuario.Nombre)
	}()

	c.JSON(http.StatusOK, gin.H{
		"mensaje": "Email verificado exitosamente",
		"usuario": gin.H{
			"id":     usuario.ID,
			"nombre": usuario.Nombre,
			"correo": usuario.Correo,
			"email_verificado": usuario.EmailVerificado,
		},
	})
}

// ResendOTP reenvía el código OTP si ha expirado o se necesita uno nuevo
func (oc *OTPController) ResendOTP(c *gin.Context) {
	var request struct {
		Email string `json:"email" binding:"required"`
	}

	if err := c.ShouldBindJSON(&request); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Buscar usuario por email
	var usuario models.Usuario
	if err := oc.DB.Where("correo = ?", request.Email).First(&usuario).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			c.JSON(http.StatusNotFound, gin.H{"error": "Usuario no encontrado"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error en la base de datos"})
		return
	}

	// Verificar si el usuario ya está verificado
	if usuario.EmailVerificado {
		c.JSON(http.StatusBadRequest, gin.H{"error": "El email ya está verificado"})
		return
	}

	// Verificar si el OTP anterior aún está vigente (evitar spam)
	if usuario.OTPExpiracion != nil && time.Now().UTC().Before(*usuario.OTPExpiracion) {
		minutosRestantes := int(time.Until(*usuario.OTPExpiracion).Minutes())
		c.JSON(http.StatusBadRequest, gin.H{
			"error": fmt.Sprintf("El código actual aún es válido. Espera %d minutos para solicitar uno nuevo", minutosRestantes),
		})
		return
	}

	// Generar nuevo código OTP
	otp := oc.EmailService.GenerateOTP()
	expiracion := time.Now().UTC().Add(15 * time.Minute)

	// Actualizar usuario con el nuevo OTP
	usuario.CodigoOTP = otp
	usuario.OTPExpiracion = &expiracion

	if err := oc.DB.Save(&usuario).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error guardando OTP"})
		return
	}

	// Enviar email con el código OTP
	if err := oc.EmailService.SendOTP(usuario.Correo, otp); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error enviando email"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"mensaje": "Código OTP reenviado exitosamente",
		"email":   usuario.Correo,
	})
}

// CheckUserByEmail verifica si un usuario existe y su estado de verificación
func (oc *OTPController) CheckUserByEmail(c *gin.Context) {
	email := c.Query("email")
	if email == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Email es requerido"})
		return
	}

	var usuario models.Usuario
	if err := oc.DB.Where("correo = ?", email).First(&usuario).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			c.JSON(http.StatusOK, gin.H{
				"existe": false,
				"mensaje": "Usuario no encontrado",
			})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error en la base de datos"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"existe": true,
		"email_verificado": usuario.EmailVerificado,
		"usuario": gin.H{
			"id":       usuario.ID,
			"nombre":   usuario.Nombre,
			"apellido": usuario.Apellido,
			"correo":   usuario.Correo,
			"telefono": usuario.Telefono,
			"documento": usuario.Documento,
		},
	})
} 