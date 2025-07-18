package controllers

import (
	"fmt"
	"net/http"
	"os"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/golang-jwt/jwt/v5"
	"golang.org/x/crypto/bcrypt"
	"mrwclientes_core/models"
	"mrwclientes_core/services"
	"gorm.io/gorm"
)

type AuthController struct {
	DB           *gorm.DB
	EmailService *services.EmailService
}

func NewAuthController(db *gorm.DB) *AuthController {
	return &AuthController{
		DB:           db,
		EmailService: services.NewEmailService(),
	}
}

func (ac *AuthController) Registrar(c *gin.Context) {
	var usuario models.Usuario
	if err := c.ShouldBindJSON(&usuario); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Verificar si el usuario ya existe
	var usuarioExistente models.Usuario
	if err := ac.DB.Where("correo = ?", usuario.Correo).First(&usuarioExistente).Error; err == nil {
		c.JSON(http.StatusConflict, gin.H{"error": "El usuario ya existe"})
		return
	}

	// Debug: Imprimir fecha recibida
	fmt.Printf("DEBUG: Fecha recibida: '%s'\n", usuario.FechaNacimiento)
	
	// Validar y limpiar fecha_nacimiento
	if usuario.FechaNacimiento == "" || usuario.FechaNacimiento == " " {
		fmt.Println("DEBUG: Fecha vacía, asignando 1900-01-01")
		usuario.FechaNacimiento = "1900-01-01" // Valor por defecto si viene vacío
	}
	
	// Validar formato de fecha si no está vacía
	if usuario.FechaNacimiento != "1900-01-01" {
		// Intentar parsear la fecha para validar formato
		if _, err := time.Parse("2006-01-02", usuario.FechaNacimiento); err != nil {
			fmt.Printf("DEBUG: Error parseando fecha '%s', usando 1900-01-01\n", usuario.FechaNacimiento)
			// Si el formato es incorrecto, usar fecha por defecto
			usuario.FechaNacimiento = "1900-01-01"
		}
	}
	
	fmt.Printf("DEBUG: Fecha final a insertar: '%s'\n", usuario.FechaNacimiento)

	// Hash de la contraseña
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(usuario.Contrasena), bcrypt.DefaultCost)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudo encriptar la contraseña"})
		return
	}
	usuario.Contrasena = string(hashedPassword)

	// Crear usuario
	if err := ac.DB.Create(&usuario).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudo crear el usuario"})
		return
	}

	// Generar y enviar código OTP automáticamente
	otp := ac.EmailService.GenerateOTP()
	expiracion := time.Now().UTC().Add(15 * time.Minute)
	
	// Actualizar usuario con el OTP
	usuario.CodigoOTP = otp
	usuario.OTPExpiracion = &expiracion
	
	if err := ac.DB.Save(&usuario).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error generando código de verificación"})
		return
	}

	// Enviar email con el código OTP
	if err := ac.EmailService.SendOTP(usuario.Correo, otp); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error enviando email de verificación"})
		return
	}

	c.JSON(http.StatusCreated, gin.H{
		"mensaje": "Usuario creado exitosamente. Se ha enviado un código de verificación a tu correo",
		"email": usuario.Correo,
		"requiere_verificacion": true,
	})
}

func (ac *AuthController) CrearUsuario(c *gin.Context) {
	var usuario models.Usuario
	if err := c.ShouldBindJSON(&usuario); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Validar y limpiar fecha_nacimiento
	if usuario.FechaNacimiento == "" || usuario.FechaNacimiento == " " {
		usuario.FechaNacimiento = "1900-01-01" // Valor por defecto si viene vacío
	}
	
	// Validar formato de fecha si no está vacía
	if usuario.FechaNacimiento != "1900-01-01" {
		// Intentar parsear la fecha para validar formato
		if _, err := time.Parse("2006-01-02", usuario.FechaNacimiento); err != nil {
			// Si el formato es incorrecto, usar fecha por defecto
			usuario.FechaNacimiento = "1900-01-01"
		}
	}

	// Verifica si el usuario ya existe
	var usuarioExistente models.Usuario
	if err := ac.DB.Where("correo = ?", usuario.Correo).First(&usuarioExistente).Error; err == nil {
		c.JSON(http.StatusConflict, gin.H{"error": "El usuario ya existe"})
		return
	}

	// Hash de la contraseña
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(usuario.Contrasena), bcrypt.DefaultCost)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudo encriptar la contraseña"})
		return
	}
	usuario.Contrasena = string(hashedPassword)

	// Crear usuario
	if err := ac.DB.Create(&usuario).Error; err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudo crear el usuario"})
		return
	}

	c.JSON(http.StatusCreated, gin.H{"mensaje": "Usuario creado exitosamente"})
}

func (ac *AuthController) IniciarSesion(c *gin.Context) {
	var datosLogin struct {
		Correo    string `json:"correo"`
		Contrasena string `json:"contrasena"`
	}

	if err := c.ShouldBindJSON(&datosLogin); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	var usuario models.Usuario
	err := ac.DB.Where("correo = ?", datosLogin.Correo).First(&usuario).Error
	if err != nil {
		if err == gorm.ErrRecordNotFound {
			c.JSON(http.StatusNotFound, gin.H{"error": "El usuario no existe"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error en la base de datos"})
		return
	}

	if err := bcrypt.CompareHashAndPassword([]byte(usuario.Contrasena), []byte(datosLogin.Contrasena)); err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Credenciales inválidas"})
		return
	}

	// Generar token JWT
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, jwt.MapClaims{
		"user_id": usuario.ID,
		"email":   usuario.Correo,
		"exp":     time.Now().Add(time.Hour * 24).Unix(),
	})

	tokenString, err := token.SignedString([]byte(os.Getenv("JWT_SECRET")))
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "No se pudo generar el token"})
		return
	}
	c.JSON(http.StatusOK, gin.H{
		"mensaje": "Inicio de sesión exitoso",
		"token": tokenString,
		"usuario": gin.H{
			"id":       usuario.ID,
			"correo":   usuario.Correo,
			"nombre":   usuario.Nombre,
			"documento": usuario.Documento,
			"telefono": usuario.Telefono,
			"ciudad":   usuario.Ciudad,
			"rol":      usuario.Rol,
		},
	})
}

// CheckEmailAvailability verifica si un correo electrónico está disponible
func (ac *AuthController) CheckEmailAvailability(c *gin.Context) {
	var request struct {
		Email string `json:"email" binding:"required,email"`
	}

	if err := c.ShouldBindJSON(&request); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Verificar si el email ya existe
	var usuario models.Usuario
	err := ac.DB.Where("correo = ?", request.Email).First(&usuario).Error
	
	if err == gorm.ErrRecordNotFound {
		// El correo no existe, está disponible
		c.JSON(http.StatusOK, gin.H{
			"exists": false,
			"message": "Email disponible",
		})
		return
	}

	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Error en la base de datos"})
		return
	}

	// El correo ya existe
	c.JSON(http.StatusOK, gin.H{
		"exists": true,
		"message": "Email ya está en uso",
	})
}