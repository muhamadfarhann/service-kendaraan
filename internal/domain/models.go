package domain

import (
	"time"
	"github.com/google/uuid"
	"gorm.io/gorm"
)

type Role string

const (
	RolePelanggan Role = "pelanggan"
	RoleMekanik   Role = "mekanik"
	RoleAdmin     Role = "admin"
)

type User struct {
	ID        uuid.UUID `gorm:"type:uuid;primaryKey" json:"id"`
	Name      string    `gorm:"type:varchar(100);not null" json:"name"`
	Phone     string    `gorm:"type:varchar(20);unique;not null" json:"phone"`
	Password  string    `gorm:"not null" json:"-"`
	Role      Role      `gorm:"type:varchar(20);not null" json:"role"`
	CreatedAt time.Time `json:"created_at"`
	UpdatedAt time.Time `json:"updated_at"`
}

func (u *User) BeforeCreate(tx *gorm.DB) (err error) {
	u.ID = uuid.New()
	return
}

type Vehicle struct {
	ID           uuid.UUID `gorm:"type:uuid;primaryKey" json:"id"`
	UserID       uuid.UUID `gorm:"type:uuid;not null" json:"user_id"`
	Brand        string    `gorm:"type:varchar(50);not null" json:"brand"`
	Type         string    `gorm:"type:varchar(50);not null" json:"type"`
	Year         int       `json:"year"`
	PlateNumber  string    `gorm:"type:varchar(20);unique;not null" json:"plate_number"`
	LastKM       int       `json:"last_km"`
	CreatedAt    time.Time `json:"created_at"`
	UpdatedAt    time.Time `json:"updated_at"`
}

func (v *Vehicle) BeforeCreate(tx *gorm.DB) (err error) {
	v.ID = uuid.New()
	return
}

type ServiceStatus string

const (
	StatusAntrian      ServiceStatus = "Dalam Antrian"
	StatusPemeriksaan  ServiceStatus = "Pemeriksaan Awal"
	StatusDikerjakan   ServiceStatus = "Sedang Dikerjakan"
	StatusSelesai      ServiceStatus = "Selesai"
)

type Booking struct {
	ID            uuid.UUID     `gorm:"type:uuid;primaryKey" json:"id"`
	UserID        uuid.UUID     `gorm:"type:uuid;not null" json:"user_id"`
	VehicleID     uuid.UUID     `gorm:"type:uuid;not null" json:"vehicle_id"`
	ServiceDate   time.Time     `gorm:"not null" json:"service_date"`
	ServiceType   string        `gorm:"type:varchar(100);not null" json:"service_type"`
	Location      string        `gorm:"type:varchar(255)" json:"location"`
	Status        ServiceStatus `gorm:"type:varchar(50);default:'Dalam Antrian'" json:"status"`
	CreatedAt     time.Time     `json:"created_at"`
	UpdatedAt     time.Time     `json:"updated_at"`
	Vehicle       Vehicle       `gorm:"foreignKey:VehicleID" json:"vehicle"`
}

func (b *Booking) BeforeCreate(tx *gorm.DB) (err error) {
	b.ID = uuid.New()
	return
}

type ServiceRecord struct {
	ID          uuid.UUID     `gorm:"type:uuid;primaryKey" json:"id"`
	BookingID   uuid.UUID     `gorm:"type:uuid;unique;not null" json:"booking_id"`
	MekanikID   uuid.UUID     `gorm:"type:uuid" json:"mekanik_id"`
	TotalCost   float64       `json:"total_cost"`
	Notes       string        `json:"notes"`
	CreatedAt   time.Time     `json:"created_at"`
	UpdatedAt   time.Time     `json:"updated_at"`
	Booking     Booking       `gorm:"foreignKey:BookingID" json:"booking"`
	Items       []ServiceItem `json:"items"`
	Photos      []ServicePhoto `json:"photos"`
}

func (s *ServiceRecord) BeforeCreate(tx *gorm.DB) (err error) {
	s.ID = uuid.New()
	return
}

type ServiceItem struct {
	ID              uuid.UUID `gorm:"type:uuid;primaryKey" json:"id"`
	ServiceRecordID uuid.UUID `gorm:"type:uuid;not null" json:"service_record_id"`
	ItemName        string    `json:"item_name"`
	Quantity        int       `json:"quantity"`
	Price           float64   `json:"price"`
}

func (si *ServiceItem) BeforeCreate(tx *gorm.DB) (err error) {
	si.ID = uuid.New()
	return
}

type PhotoType string

const (
	PhotoBefore PhotoType = "Sebelum"
	PhotoAfter  PhotoType = "Sesudah"
)

type ServicePhoto struct {
	ID              uuid.UUID `gorm:"type:uuid;primaryKey" json:"id"`
	ServiceRecordID uuid.UUID `gorm:"type:uuid;not null" json:"service_record_id"`
	PhotoURL        string    `json:"photo_url"`
	Type            PhotoType `json:"type"`
}

func (sp *ServicePhoto) BeforeCreate(tx *gorm.DB) (err error) {
	sp.ID = uuid.New()
	return
}

type Review struct {
	ID              uuid.UUID `gorm:"type:uuid;primaryKey" json:"id"`
	ServiceRecordID uuid.UUID `gorm:"type:uuid;unique;not null" json:"service_record_id"`
	UserID          uuid.UUID `gorm:"type:uuid;not null" json:"user_id"`
	Rating          int       `gorm:"check:rating >= 1 AND rating <= 5" json:"rating"`
	Comment         string    `json:"comment"`
	CreatedAt       time.Time `json:"created_at"`
}

func (r *Review) BeforeCreate(tx *gorm.DB) (err error) {
	r.ID = uuid.New()
	return
}
