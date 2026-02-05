package handler

import (
	"net/http"
	"service-kendaraan/internal/service"
	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type ServiceRecordHandler struct {
	service service.ServiceRecordService
}

func NewServiceRecordHandler(s service.ServiceRecordService) *ServiceRecordHandler {
	return &ServiceRecordHandler{s}
}

func (h *ServiceRecordHandler) GetServiceDetail(c *gin.Context) {
	bookingIDStr := c.Param("booking_id")
	bookingID, err := uuid.Parse(bookingIDStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid booking ID"})
		return
	}

	record, err := h.service.GetServiceDetail(bookingID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, record)
}

func (h *ServiceRecordHandler) GetServiceHistory(c *gin.Context) {
	userID := c.MustGet("userID").(uuid.UUID)

	records, err := h.service.GetServiceHistory(userID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, records)
}
