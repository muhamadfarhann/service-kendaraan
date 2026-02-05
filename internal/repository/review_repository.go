package repository

import (
	"service-kendaraan/internal/domain"
	"gorm.io/gorm"
)

type ReviewRepository interface {
	Create(review *domain.Review) error
}

type reviewRepository struct {
	db *gorm.DB
}

func NewReviewRepository(db *gorm.DB) ReviewRepository {
	return &reviewRepository{db}
}

func (r *reviewRepository) Create(review *domain.Review) error {
	return r.db.Create(review).Error
}
