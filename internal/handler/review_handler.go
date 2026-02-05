package handler

import (
	"net/http"
	"service-kendaraan/internal/service"
	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type ReviewHandler struct {
	service service.ReviewService
}

func NewReviewHandler(s service.ReviewService) *ReviewHandler {
	return &ReviewHandler{s}
}

type ReviewRequest struct {
	ServiceRecordID string `json:"service_record_id" binding:"required"`
	Rating          int    `json:"rating" binding:"required,min=1,max=5"`
	Comment         string `json:"comment" binding:"required"`
}

func (h *ReviewHandler) AddReview(c *gin.Context) {
	var req ReviewRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	recordID, err := uuid.Parse(req.ServiceRecordID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid service record ID"})
		return
	}

	userID := c.MustGet("userID").(uuid.UUID)

	err = h.service.AddReview(userID, recordID, req.Rating, req.Comment)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, gin.H{"message": "review added successfully"})
}
