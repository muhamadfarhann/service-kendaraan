package handler

import (
	"net/http"
	"service-kendaraan/internal/domain"
	"service-kendaraan/internal/service"

	"github.com/gin-gonic/gin"
)

type AuthHandler struct {
	service service.AuthService
}

func NewAuthHandler(s service.AuthService) *AuthHandler {
	return &AuthHandler{s}
}

type RegisterRequest struct {
	Name     string      `json:"name" binding:"required"`
	Phone    string      `json:"phone" binding:"required"`
	Password string      `json:"password" binding:"required"`
	Role     domain.Role `json:"role" binding:"required"`
}

func (h *AuthHandler) Register(c *gin.Context) {
	var req RegisterRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	err := h.service.Register(req.Name, req.Phone, req.Password, req.Role)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, gin.H{"message": "user registered successfully"})
}

// OAuth2TokenRequest mengikuti standar OAuth2 Password Grant
type OAuth2TokenRequest struct {
	GrantType string `form:"grant_type" json:"grant_type" binding:"required"`
	Username  string `form:"username" json:"username" binding:"required"` // Kita gunakan sebagai Phone
	Password  string `form:"password" json:"password" binding:"required"`
}

func (h *AuthHandler) Token(c *gin.Context) {
	var req OAuth2TokenRequest
	// OAuth2 biasanya menggunakan form-urlencoded, tapi kita dukung JSON juga
	if err := c.ShouldBind(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid_request", "error_description": err.Error()})
		return
	}

	if req.GrantType != "password" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "unsupported_grant_type"})
		return
	}

	tokenResponse, err := h.service.Login(req.Username, req.Password)
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "invalid_grant", "error_description": err.Error()})
		return
	}

	c.JSON(http.StatusOK, tokenResponse)
}
