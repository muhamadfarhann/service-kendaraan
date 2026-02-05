package service

import (
	"errors"
	"service-kendaraan/internal/domain"
	"service-kendaraan/internal/repository"
	"github.com/google/uuid"
)

type VehicleService interface {
	AddVehicle(userID uuid.UUID, brand, vType string, year int, plate string, lastKM int) error
	GetVehicles(userID uuid.UUID) ([]domain.Vehicle, error)
	UpdateVehicle(id uuid.UUID, userID uuid.UUID, brand, vType string, year int, plate string, lastKM int) error
	DeleteVehicle(id uuid.UUID, userID uuid.UUID) error
}

type vehicleService struct {
	repo repository.VehicleRepository
}

func NewVehicleService(repo repository.VehicleRepository) VehicleService {
	return &vehicleService{repo}
}

func (s *vehicleService) AddVehicle(userID uuid.UUID, brand, vType string, year int, plate string, lastKM int) error {
	vehicle := &domain.Vehicle{
		UserID:      userID,
		Brand:       brand,
		Type:        vType,
		Year:        year,
		PlateNumber: plate,
		LastKM:      lastKM,
	}
	return s.repo.Create(vehicle)
}

func (s *vehicleService) GetVehicles(userID uuid.UUID) ([]domain.Vehicle, error) {
	return s.repo.FindByUserID(userID)
}

func (s *vehicleService) UpdateVehicle(id uuid.UUID, userID uuid.UUID, brand, vType string, year int, plate string, lastKM int) error {
	vehicle, err := s.repo.FindByID(id)
	if err != nil {
		return err
	}

	if vehicle.UserID != userID {
		return domain.ErrUnauthorized // I should define this in domain/errors.go or just return error
	}

	vehicle.Brand = brand
	vehicle.Type = vType
	vehicle.Year = year
	vehicle.PlateNumber = plate
	vehicle.LastKM = lastKM

	return s.repo.Update(vehicle)
}

func (s *vehicleService) DeleteVehicle(id uuid.UUID, userID uuid.UUID) error {
	vehicle, err := s.repo.FindByID(id)
	if err != nil {
		return err
	}

	if vehicle.UserID != userID {
		return errors.New("unauthorized")
	}

	return s.repo.Delete(id)
}
