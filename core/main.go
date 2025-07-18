package main

import (
	"fmt"
	"log"
	"net/http"
	"os"

	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"

	"mrwclientes_core/controllers"
)

func main() {
	// Load .env file
	if err := godotenv.Load(); err != nil {
		log.Fatal("Error loading .env file")
	}

	dsn := fmt.Sprintf(
		"host=%s user=%s password=%s dbname=%s port=%s sslmode=disable",
		os.Getenv("DB_HOST"),
		os.Getenv("DB_USER"),
		os.Getenv("DB_PASSWORD"),
		os.Getenv("DB_NAME"),
		os.Getenv("DB_PORT"),
	)
	db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatal("Failed to connect to database:", err)
	}

	// Initialize router
	r := gin.Default()

	// CORS middleware
	r.Use(func(c *gin.Context) {
		c.Writer.Header().Set("Access-Control-Allow-Origin", "*")
		c.Writer.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		c.Writer.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization")
		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(204)
			return
		}
		c.Next()
	})

	// Health check route
	r.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"status": "ok",
		})
	})

	// Auth routes
	authController := controllers.NewAuthController(db)
	r.POST("/api/auth/registrar", authController.Registrar)
	r.POST("/api/auth/iniciar-sesion", authController.IniciarSesion)
	r.POST("/api/auth/crear-usuario", authController.CrearUsuario)
	r.POST("/api/auth/check-email", authController.CheckEmailAvailability)

	// OTP routes
	otpController := controllers.NewOTPController(db)
	r.POST("/api/otp/send", otpController.SendOTP)
	r.POST("/api/otp/verify", otpController.VerifyOTP)
	r.POST("/api/otp/resend", otpController.ResendOTP)
	r.GET("/api/user/check", otpController.CheckUserByEmail)

	// Password Reset routes
	passwordResetController := controllers.NewPasswordResetController(db)
	r.POST("/api/password-reset/request", passwordResetController.RequestPasswordReset)
	r.POST("/api/password-reset/verify", passwordResetController.VerifyResetCode)
	r.POST("/api/password-reset/reset", passwordResetController.ResetPassword)

	// Email Change routes
	emailChangeController := controllers.NewEmailChangeController(db)
	r.POST("/api/email-change/request", emailChangeController.RequestEmailChange)
	r.POST("/api/email-change/verify", emailChangeController.VerifyEmailChange)
	r.POST("/api/email-change/resend", emailChangeController.ResendEmailChangeCode)

	// Envios routes
	enviosController := controllers.NewEnviosController(db)
	// Rutas públicas de envíos
	r.POST("/api/envios", enviosController.CrearEnvio)
	r.GET("/api/envios", enviosController.ListarEnvios)
	r.GET("/api/envios/:id", enviosController.ObtenerEnvio)
	r.GET("/api/envios/estatuses", enviosController.ListarEnviosEstatuses)
	r.GET("/api/envios/precargados", enviosController.ListarEnviosPrecargados)
	r.GET("/api/envios/realizados", enviosController.ListarEnviosRealizados)

	// Estados routes
	estadosController := controllers.NewEstadosController(db)
	r.GET("/api/estados", estadosController.ListarEstados)
	r.GET("/api/municipios", estadosController.ListarMunicipios)
	r.GET("/api/parroquias", estadosController.ListarParroquias)

	// Start server
	port := os.Getenv("SERVER_PORT")
	if port == "" {
		port = "8080"
	}
	r.Run(":" + port)
} 