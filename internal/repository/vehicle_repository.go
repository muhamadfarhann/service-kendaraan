package repository

import (
	"service-kendaraan/internal/domain"
	"gorm.io/gorm"
	"github.com/google/uuid"
)

type VehicleRepository interface {
	Create(vehicle *domain.Vehicle) error
	FindByUserID(userID uuid.UUID) ([]domain.Vehicle, error)
	FindByID(id uuid.UUID) (*domain.Vehicle, error)
	Update(vehicle *domain.Vehicle) error
	Delete(id uuid.UUID) error
}

type vehicleRepository struct {
	db *gorm.DB
}

func NewVehicleRepository(db *gorm.DB) VehicleRepository {
	return &vehicleRepository{db}
}

func (r *vehicleRepository) Create(vehicle *domain.Vehicle) error {
	return r.db.Create(vehicle).Error
}

func (r *vehicleRepository) FindByUserID(userID uuid.UUID) ([]domain.Vehicle, error) {
	var vehicles []domain.Vehicle
	err := r.db.Where("user_id = ?", userID).Find(&vehicles).Error
	return vehicles, err
}

func (r *vehicleRepository) FindByID(id uuid.UUID) (*domain.Vehicle, error) {
	var vehicle domain.Vehicle
	err := r.db.Where("id = ?", id).First(&vehicle).Error
	if err != nil {
		return nil, err
	}
	return &vehicle, nil
}

func (r *vehicleRepository) Update(vehicle *domain.Vehicle) error {
	return r.db.Save(vehicle).Error
}

func (r *vehicleRepository) Delete(id uuid.UUID) error {
	return r.db.Delete(&domain.Vehicle{}, id).Error
}
