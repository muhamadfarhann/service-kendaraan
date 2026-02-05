package repository

import (
	"service-kendaraan/internal/domain"
	"gorm.io/gorm"
	"github.com/google/uuid"
)

type ServiceRepository interface {
	Create(record *domain.ServiceRecord) error
	FindByBookingID(bookingID uuid.UUID) (*domain.ServiceRecord, error)
	FindByUserID(userID uuid.UUID) ([]domain.ServiceRecord, error)
	Update(record *domain.ServiceRecord) error
}

type serviceRepository struct {
	db *gorm.DB
}

func NewServiceRepository(db *gorm.DB) ServiceRepository {
	return &serviceRepository{db}
}

func (r *serviceRepository) Create(record *domain.ServiceRecord) error {
	return r.db.Create(record).Error
}

func (r *serviceRepository) FindByBookingID(bookingID uuid.UUID) (*domain.ServiceRecord, error) {
	var record domain.ServiceRecord
	err := r.db.Preload("Items").Preload("Photos").Preload("Booking.Vehicle").Where("booking_id = ?", bookingID).First(&record).Error
	if err != nil {
		return nil, err
	}
	return &record, nil
}

func (r *serviceRepository) FindByUserID(userID uuid.UUID) ([]domain.ServiceRecord, error) {
	var records []domain.ServiceRecord
	err := r.db.Preload("Items").Preload("Photos").Preload("Booking.Vehicle").
		Joins("JOIN bookings ON bookings.id = service_records.booking_id").
		Where("bookings.user_id = ?", userID).Find(&records).Error
	return records, err
}

func (r *serviceRepository) Update(record *domain.ServiceRecord) error {
	return r.db.Save(record).Error
}
