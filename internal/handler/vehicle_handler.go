package handler

import (
	"net/http"
	"service-kendaraan/internal/service"
	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type VehicleHandler struct {
	service service.VehicleService
}

func NewVehicleHandler(s service.VehicleService) *VehicleHandler {
	return &VehicleHandler{s}
}

type VehicleRequest struct {
	Brand       string `json:"brand" binding:"required"`
	Type        string `json:"type" binding:"required"`
	Year        int    `json:"year" binding:"required"`
	PlateNumber string `json:"plate_number" binding:"required"`
	LastKM      int    `json:"last_km" binding:"required"`
}

func (h *VehicleHandler) AddVehicle(c *gin.Context) {
	var req VehicleRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	userID := c.MustGet("userID").(uuid.UUID)

	err := h.service.AddVehicle(userID, req.Brand, req.Type, req.Year, req.PlateNumber, req.LastKM)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, gin.H{"message": "vehicle added successfully"})
}

func (h *VehicleHandler) GetVehicles(c *gin.Context) {
	userID := c.MustGet("userID").(uuid.UUID)

	vehicles, err := h.service.GetVehicles(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, vehicles)
}

func (h *VehicleHandler) UpdateVehicle(c *gin.Context) {
	idStr := c.Param("id")
	id, err := uuid.Parse(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid vehicle ID"})
		return
	}

	var req VehicleRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	userID := c.MustGet("userID").(uuid.UUID)

	err = h.service.UpdateVehicle(id, userID, req.Brand, req.Type, req.Year, req.PlateNumber, req.LastKM)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "vehicle updated successfully"})
}

func (h *VehicleHandler) DeleteVehicle(c *gin.Context) {
	idStr := c.Param("id")
	id, err := uuid.Parse(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid vehicle ID"})
		return
	}

	userID := c.MustGet("userID").(uuid.UUID)

	err = h.service.DeleteVehicle(id, userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "vehicle deleted successfully"})
}
