package service

import (
	"service-kendaraan/internal/domain"
	"service-kendaraan/internal/repository"
	"github.com/google/uuid"
)

type ServiceRecordService interface {
	GetServiceDetail(bookingID uuid.UUID) (*domain.ServiceRecord, error)
	GetServiceHistory(userID uuid.UUID) ([]domain.ServiceRecord, error)
	CreateServiceRecord(record *domain.ServiceRecord) error
}

type serviceRecordService struct {
	repo repository.ServiceRepository
}

func NewServiceRecordService(repo repository.ServiceRepository) ServiceRecordService {
	return &serviceRecordService{repo}
}

func (s *serviceRecordService) GetServiceDetail(bookingID uuid.UUID) (*domain.ServiceRecord, error) {
	return s.repo.FindByBookingID(bookingID)
}

func (s *serviceRecordService) GetServiceHistory(userID uuid.UUID) ([]domain.ServiceRecord, error) {
	return s.repo.FindByUserID(userID)
}

func (s *serviceRecordService) CreateServiceRecord(record *domain.ServiceRecord) error {
	return s.repo.Create(record)
}
