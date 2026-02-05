package handler

import (
	"net/http"
	"service-kendaraan/internal/domain"
	"service-kendaraan/internal/service"
	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type MekanikHandler struct {
	bookingService       service.BookingService
	serviceRecordService service.ServiceRecordService
}

func NewMekanikHandler(bs service.BookingService, srs service.ServiceRecordService) *MekanikHandler {
	return &MekanikHandler{bs, srs}
}

func (h *MekanikHandler) GetBookings(c *gin.Context) {
	bookings, err := h.bookingService.GetAllBookings()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusOK, bookings)
}

type UpdateStatusRequest struct {
	Status domain.ServiceStatus `json:"status" binding:"required"`
}

func (h *MekanikHandler) UpdateStatus(c *gin.Context) {
	idStr := c.Param("id")
	id, err := uuid.Parse(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid booking ID"})
		return
	}

	var req UpdateStatusRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	err = h.bookingService.UpdateBookingStatus(id, req.Status)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "status updated successfully"})
}

type CreateServiceRecordRequest struct {
	BookingID uuid.UUID            `json:"booking_id" binding:"required"`
	TotalCost float64              `json:"total_cost"`
	Notes     string               `json:"notes"`
	Items     []domain.ServiceItem `json:"items"`
}

func (h *MekanikHandler) CreateServiceRecord(c *gin.Context) {
	var req CreateServiceRecordRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	mekanikID := c.MustGet("userID").(uuid.UUID)

	record := &domain.ServiceRecord{
		BookingID: req.BookingID,
		MekanikID: mekanikID,
		TotalCost: req.TotalCost,
		Notes:     req.Notes,
		Items:     req.Items,
	}

	err := h.serviceRecordService.CreateServiceRecord(record)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	// Update booking status to Selesai automatically if record is created
	h.bookingService.UpdateBookingStatus(req.BookingID, domain.StatusSelesai)

	c.JSON(http.StatusCreated, record)
}
