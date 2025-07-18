package services

import (
	"fmt"
	"net/smtp"
	"crypto/rand"
	"math/big"
)

type EmailService struct {
	SMTPHost     string
	SMTPPort     string
	SMTPUser     string
	SMTPPassword string
}

func NewEmailService() *EmailService {
	return &EmailService{
		SMTPHost:     "smtp.gmail.com",
		SMTPPort:     "587",
		SMTPUser:     "a.teran@menssajero.com",
		SMTPPassword: "gijd yokb godb tihp",
	}
}

// GenerateOTP genera un código OTP de 6 dígitos
func (es *EmailService) GenerateOTP() string {
	otp := ""
	for i := 0; i < 6; i++ {
		num, _ := rand.Int(rand.Reader, big.NewInt(10))
		otp += fmt.Sprintf("%d", num)
	}
	return otp
}

// SendOTP envía un código OTP al correo especificado
func (es *EmailService) SendOTP(to, otp string) error {
	auth := smtp.PlainAuth("", es.SMTPUser, es.SMTPPassword, es.SMTPHost)
	
	subject := "Código de Verificación - MRW Clientes"
	body := fmt.Sprintf(`
<!DOCTYPE html>
<html>
<head>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; padding: 20px; background-color: #f4f4f4; }
        .container { max-width: 600px; margin: 0 auto; background-color: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .header { text-align: center; margin-bottom: 30px; }
        .logo { color: #413D60; font-size: 24px; font-weight: bold; }
        .otp-code { font-size: 36px; font-weight: bold; color: #413D60; text-align: center; padding: 20px; background-color: #f8f9fa; border-radius: 8px; margin: 20px 0; letter-spacing: 8px; }
        .message { color: #333; line-height: 1.6; text-align: center; }
        .warning { color: #e74c3c; font-size: 14px; margin-top: 20px; }
        .footer { text-align: center; margin-top: 30px; color: #666; font-size: 12px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="logo">MRW CLIENTES</div>
        </div>
        <div class="message">
            <h2>Verificación de Correo Electrónico</h2>
            <p>Hola,</p>
            <p>Para completar tu registro en MRW Clientes, por favor ingresa el siguiente código de verificación:</p>
        </div>
        <div class="otp-code">%s</div>
        <div class="message">
            <p>Este código es válido por 15 minutos.</p>
            <p class="warning">⚠️ No compartas este código con nadie. Nuestro equipo nunca te solicitará este código por teléfono o email.</p>
        </div>
        <div class="footer">
            <p>Si no solicitaste este código, puedes ignorar este mensaje.</p>
            <p>© 2024 MRW Clientes. Todos los derechos reservados.</p>
        </div>
    </div>
</body>
</html>
`, otp)

	msg := []byte(fmt.Sprintf("To: %s\r\nSubject: %s\r\nContent-Type: text/html; charset=UTF-8\r\n\r\n%s", to, subject, body))
	
	err := smtp.SendMail(es.SMTPHost+":"+es.SMTPPort, auth, es.SMTPUser, []string{to}, msg)
	if err != nil {
		return fmt.Errorf("error enviando email: %v", err)
	}
	
	return nil
}

// SendWelcomeEmail envía un email de bienvenida después de la verificación
func (es *EmailService) SendWelcomeEmail(to, name string) error {
	auth := smtp.PlainAuth("", es.SMTPUser, es.SMTPPassword, es.SMTPHost)
	
	subject := "¡Bienvenido a MRW Clientes!"
	body := fmt.Sprintf(`
<!DOCTYPE html>
<html>
<head>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; padding: 20px; background-color: #f4f4f4; }
        .container { max-width: 600px; margin: 0 auto; background-color: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .header { text-align: center; margin-bottom: 30px; }
        .logo { color: #413D60; font-size: 24px; font-weight: bold; }
        .message { color: #333; line-height: 1.6; }
        .welcome-title { color: #413D60; font-size: 28px; text-align: center; margin-bottom: 20px; }
        .features { background-color: #f8f9fa; padding: 20px; border-radius: 8px; margin: 20px 0; }
        .feature-item { margin-bottom: 10px; }
        .footer { text-align: center; margin-top: 30px; color: #666; font-size: 12px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="logo">MRW CLIENTES</div>
        </div>
        <div class="welcome-title">¡Bienvenido, %s!</div>
        <div class="message">
            <p>¡Felicitaciones! Tu cuenta ha sido verificada exitosamente y ya puedes disfrutar de todos los servicios de MRW Clientes.</p>
            
            <div class="features">
                <h3>¿Qué puedes hacer ahora?</h3>
                <div class="feature-item">📦 Crear y gestionar tus envíos</div>
                <div class="feature-item">📍 Seleccionar agencias para entregas</div>
                <div class="feature-item">🔍 Rastrear tus paquetes en tiempo real</div>
                <div class="feature-item">📱 Acceder desde cualquier dispositivo</div>
            </div>
            
            <p>Estamos aquí para ayudarte en cada paso del camino. Si tienes alguna pregunta, no dudes en contactarnos.</p>
        </div>
        <div class="footer">
            <p>Gracias por elegir MRW Clientes</p>
            <p>© 2024 MRW Clientes. Todos los derechos reservados.</p>
        </div>
    </div>
</body>
</html>
`, name)

	msg := []byte(fmt.Sprintf("To: %s\r\nSubject: %s\r\nContent-Type: text/html; charset=UTF-8\r\n\r\n%s", to, subject, body))
	
	err := smtp.SendMail(es.SMTPHost+":"+es.SMTPPort, auth, es.SMTPUser, []string{to}, msg)
	if err != nil {
		return fmt.Errorf("error enviando email de bienvenida: %v", err)
	}
	
	return nil
}

// SendPasswordResetEmail envía un email con el código de recuperación de contraseña
func (es *EmailService) SendPasswordResetEmail(to, token string) error {
	auth := smtp.PlainAuth("", es.SMTPUser, es.SMTPPassword, es.SMTPHost)
	
	subject := "Recuperación de Contraseña - MRW Clientes"
	body := fmt.Sprintf(`
<!DOCTYPE html>
<html>
<head>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; padding: 20px; background-color: #f4f4f4; }
        .container { max-width: 600px; margin: 0 auto; background-color: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .header { text-align: center; margin-bottom: 30px; }
        .logo { color: #413D60; font-size: 24px; font-weight: bold; }
        .reset-code { font-size: 32px; font-weight: bold; color: #413D60; text-align: center; padding: 20px; background-color: #f8f9fa; border-radius: 8px; margin: 20px 0; letter-spacing: 4px; font-family: monospace; }
        .message { color: #333; line-height: 1.6; text-align: center; }
        .warning { color: #e74c3c; font-size: 14px; margin-top: 20px; }
        .footer { text-align: center; margin-top: 30px; color: #666; font-size: 12px; }
        .button { display: inline-block; background-color: #413D60; color: white; padding: 12px 24px; text-decoration: none; border-radius: 6px; margin: 20px 0; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="logo">MRW CLIENTES</div>
        </div>
        <div class="message">
            <h2>Recuperación de Contraseña</h2>
            <p>Hola,</p>
            <p>Has solicitado restablecer tu contraseña en MRW Clientes. Para continuar, utiliza el siguiente código de recuperación:</p>
        </div>
        <div class="reset-code">%s</div>
        <div class="message">
            <p>Este código es válido por 15 minutos.</p>
            <p class="warning">⚠️ No compartas este código con nadie. Nuestro equipo nunca te solicitará este código por teléfono o email.</p>
            <p>Si no solicitaste este cambio de contraseña, puedes ignorar este mensaje y tu contraseña permanecerá sin cambios.</p>
        </div>
        <div class="footer">
            <p>© 2024 MRW Clientes. Todos los derechos reservados.</p>
        </div>
    </div>
</body>
</html>
`, token)

	msg := []byte(fmt.Sprintf("To: %s\r\nSubject: %s\r\nContent-Type: text/html; charset=UTF-8\r\n\r\n%s", to, subject, body))
	
	err := smtp.SendMail(es.SMTPHost+":"+es.SMTPPort, auth, es.SMTPUser, []string{to}, msg)
	if err != nil {
		return fmt.Errorf("error enviando email de recuperación: %v", err)
	}
	
	return nil
}

// SendEmailChangeCode envía un código de verificación para cambio de correo
func (es *EmailService) SendEmailChangeCode(to, code string) error {
	auth := smtp.PlainAuth("", es.SMTPUser, es.SMTPPassword, es.SMTPHost)
	
	subject := "Código de Verificación - Cambio de Correo MRW"
	body := fmt.Sprintf(`
<!DOCTYPE html>
<html>
<head>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; padding: 20px; background-color: #f4f4f4; }
        .container { max-width: 600px; margin: 0 auto; background-color: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .header { text-align: center; margin-bottom: 30px; }
        .logo { color: #413D60; font-size: 24px; font-weight: bold; }
        .title { color: #413D60; font-size: 20px; font-weight: bold; margin-bottom: 20px; }
        .change-code { font-size: 32px; font-weight: bold; color: #413D60; text-align: center; padding: 20px; background-color: #f8f9fa; border-radius: 8px; margin: 20px 0; letter-spacing: 6px; }
        .message { color: #333; line-height: 1.6; }
        .warning { background-color: #fff3cd; color: #856404; padding: 15px; border-radius: 5px; margin: 20px 0; }
        .footer { text-align: center; margin-top: 30px; color: #666; font-size: 14px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="logo">MRW CLIENTES</div>
        </div>
        <div class="title">Verificación de Cambio de Correo</div>
        <div class="message">
            <p>Has solicitado cambiar tu dirección de correo electrónico.</p>
            <p>Usa el siguiente código para confirmar el cambio:</p>
        </div>
        <div class="change-code">%s</div>
        <div class="message">
            <p>Este código es válido por 15 minutos.</p>
            <p class="warning">⚠️ No compartas este código con nadie. Si no solicitaste este cambio, puedes ignorar este mensaje.</p>
            <p>Una vez confirmado, tu correo electrónico será actualizado y deberás usar el nuevo correo para iniciar sesión.</p>
        </div>
        <div class="footer">
            <p>© 2024 MRW Clientes. Todos los derechos reservados.</p>
        </div>
    </div>
</body>
</html>
`, code)

	msg := []byte(fmt.Sprintf("To: %s\r\nSubject: %s\r\nContent-Type: text/html; charset=UTF-8\r\n\r\n%s", to, subject, body))
	
	err := smtp.SendMail(es.SMTPHost+":"+es.SMTPPort, auth, es.SMTPUser, []string{to}, msg)
	if err != nil {
		return fmt.Errorf("error enviando código de cambio de correo: %v", err)
	}
	
	return nil
} 