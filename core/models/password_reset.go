package models

import (
	"time"
	"gorm.io/gorm"
)

type PasswordReset struct {
	gorm.Model
	Email     string    `gorm:"not null" json:"email"`
	Token     string    `gorm:"type:varchar(6);uniqueIndex;not null" json:"token"`
	ExpiresAt time.Time `gorm:"not null" json:"expires_at"`
	Used      bool      `gorm:"default:false" json:"used"`
} 