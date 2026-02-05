package service

import (
	"service-kendaraan/internal/domain"
	"service-kendaraan/internal/repository"
	"github.com/google/uuid"
)

type ReviewService interface {
	AddReview(userID uuid.UUID, serviceRecordID uuid.UUID, rating int, comment string) error
}

type reviewService struct {
	repo repository.ReviewRepository
}

func NewReviewService(repo repository.ReviewRepository) ReviewService {
	return &reviewService{repo}
}

func (s *reviewService) AddReview(userID uuid.UUID, serviceRecordID uuid.UUID, rating int, comment string) error {
	review := &domain.Review{
		UserID:          userID,
		ServiceRecordID: serviceRecordID,
		Rating:          rating,
		Comment:         comment,
	}
	return s.repo.Create(review)
}
