package handler

import (
	"net/http"
	"service-kendaraan/internal/repository"
	"github.com/gin-gonic/gin"
)

type AdminHandler struct {
	userRepo repository.UserRepository
}

func NewAdminHandler(ur repository.UserRepository) *AdminHandler {
	return &AdminHandler{ur}
}

func (h *AdminHandler) GetUsers(c *gin.Context) {
	users, err := h.userRepo.FindAll()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusOK, users)
}

func (h *AdminHandler) GetDashboard(c *gin.Context) {
	// Simple summary for dashboard
	c.JSON(http.StatusOK, gin.H{
		"message": "Dashboard Admin - Statistik Bengkel",
		"stats": gin.H{
			"total_pelanggan": 100, // Dummy
			"total_servis":    50,  // Dummy
			"revenue":         15000000, // Dummy
		},
	})
}
