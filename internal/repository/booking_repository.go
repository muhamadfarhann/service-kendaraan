package repository

import (
	"service-kendaraan/internal/domain"
	"gorm.io/gorm"
	"github.com/google/uuid"
)

type BookingRepository interface {
	Create(booking *domain.Booking) error
	FindByUserID(userID uuid.UUID) ([]domain.Booking, error)
	FindAll() ([]domain.Booking, error)
	FindByID(id uuid.UUID) (*domain.Booking, error)
	UpdateStatus(id uuid.UUID, status domain.ServiceStatus) error
}

type bookingRepository struct {
	db *gorm.DB
}

func NewBookingRepository(db *gorm.DB) BookingRepository {
	return &bookingRepository{db}
}

func (r *bookingRepository) Create(booking *domain.Booking) error {
	return r.db.Create(booking).Error
}

func (r *bookingRepository) FindByUserID(userID uuid.UUID) ([]domain.Booking, error) {
	var bookings []domain.Booking
	err := r.db.Preload("Vehicle").Where("user_id = ?", userID).Find(&bookings).Error
	return bookings, err
}

func (r *bookingRepository) FindAll() ([]domain.Booking, error) {
	var bookings []domain.Booking
	err := r.db.Preload("Vehicle").Find(&bookings).Error
	return bookings, err
}

func (r *bookingRepository) FindByID(id uuid.UUID) (*domain.Booking, error) {
	var booking domain.Booking
	err := r.db.Preload("Vehicle").Where("id = ?", id).First(&booking).Error
	if err != nil {
		return nil, err
	}
	return &booking, nil
}

func (r *bookingRepository) UpdateStatus(id uuid.UUID, status domain.ServiceStatus) error {
	return r.db.Model(&domain.Booking{}).Where("id = ?", id).Update("status", status).Error
}
