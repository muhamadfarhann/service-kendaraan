package handler

import (
	"net/http"
	"time"
	"service-kendaraan/internal/service"
	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type BookingHandler struct {
	service service.BookingService
}

func NewBookingHandler(s service.BookingService) *BookingHandler {
	return &BookingHandler{s}
}

type BookingRequest struct {
	VehicleID   string `json:"vehicle_id" binding:"required"`
	ServiceDate string `json:"service_date" binding:"required"` // ISO8601
	ServiceType string `json:"service_type" binding:"required"`
	Location    string `json:"location" binding:"required"`
}

func (h *BookingHandler) CreateBooking(c *gin.Context) {
	var req BookingRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	vehicleID, err := uuid.Parse(req.VehicleID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid vehicle ID"})
		return
	}

	serviceDate, err := time.Parse(time.RFC3339, req.ServiceDate)
	if err != nil {
		// Try parsing without fractional seconds if RFC3339 fails
		serviceDate, err = time.Parse("2006-01-02T15:04:05Z07:00", req.ServiceDate)
		if err != nil {
			// Try parsing with fractional seconds manually
			serviceDate, err = time.Parse("2006-01-02T15:04:05.999Z07:00", req.ServiceDate)
			if err != nil {
				c.JSON(http.StatusBadRequest, gin.H{"error": "invalid date format, use ISO8601 (e.g. 2023-10-27T10:00:00Z)"})
				return
			}
		}
	}

	userID := c.MustGet("userID").(uuid.UUID)

	err = h.service.CreateBooking(userID, vehicleID, serviceDate, req.ServiceType, req.Location)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, gin.H{"message": "booking created successfully"})
}

func (h *BookingHandler) GetUserBookings(c *gin.Context) {
	userID := c.MustGet("userID").(uuid.UUID)

	bookings, err := h.service.GetUserBookings(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, bookings)
}

func (h *BookingHandler) GetBookingDetail(c *gin.Context) {
	idStr := c.Param("id")
	id, err := uuid.Parse(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid booking ID"})
		return
	}

	booking, err := h.service.GetBookingDetail(id)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, booking)
}
