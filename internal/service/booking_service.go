package service

import (
	"time"
	"service-kendaraan/internal/domain"
	"service-kendaraan/internal/repository"
	"github.com/google/uuid"
)

type BookingService interface {
	CreateBooking(userID uuid.UUID, vehicleID uuid.UUID, serviceDate time.Time, serviceType, location string) error
	GetUserBookings(userID uuid.UUID) ([]domain.Booking, error)
	GetAllBookings() ([]domain.Booking, error)
	GetBookingDetail(id uuid.UUID) (*domain.Booking, error)
	UpdateBookingStatus(id uuid.UUID, status domain.ServiceStatus) error
}

type bookingService struct {
	repo repository.BookingRepository
}

func NewBookingService(repo repository.BookingRepository) BookingService {
	return &bookingService{repo}
}

func (s *bookingService) CreateBooking(userID uuid.UUID, vehicleID uuid.UUID, serviceDate time.Time, serviceType, location string) error {
	booking := &domain.Booking{
		UserID:      userID,
		VehicleID:   vehicleID,
		ServiceDate: serviceDate,
		ServiceType: serviceType,
		Location:    location,
		Status:      domain.StatusAntrian,
	}
	return s.repo.Create(booking)
}

func (s *bookingService) GetUserBookings(userID uuid.UUID) ([]domain.Booking, error) {
	return s.repo.FindByUserID(userID)
}

func (s *bookingService) GetAllBookings() ([]domain.Booking, error) {
	return s.repo.FindAll()
}

func (s *bookingService) GetBookingDetail(id uuid.UUID) (*domain.Booking, error) {
	return s.repo.FindByID(id)
}

func (s *bookingService) UpdateBookingStatus(id uuid.UUID, status domain.ServiceStatus) error {
	return s.repo.UpdateStatus(id, status)
}
