package main

import (
	"fmt"
	"log"
	"service-kendaraan/internal/domain"
	"service-kendaraan/pkg/database"

	"golang.org/x/crypto/bcrypt"
)

func main() {
	database.ConnectDB()

	hashedPassword, _ := bcrypt.GenerateFromPassword([]byte("password123"), bcrypt.DefaultCost)

	users := []domain.User{
		{
			Name:     "Admin Bengkel",
			Phone:    "08111111111",
			Password: string(hashedPassword),
			Role:     domain.RoleAdmin,
		},
		{
			Name:     "Mekanik Handal",
			Phone:    "08222222222",
			Password: string(hashedPassword),
			Role:     domain.RoleMekanik,
		},
		{
			Name:     "Pelanggan Setia",
			Phone:    "08333333333",
			Password: string(hashedPassword),
			Role:     domain.RolePelanggan,
		},
	}

	for _, user := range users {
		var existingUser domain.User
		err := database.DB.Where("phone = ?", user.Phone).First(&existingUser).Error
		if err != nil {
			err = database.DB.Create(&user).Error
			if err != nil {
				log.Printf("Failed to seed user %s: %v\n", user.Name, err)
			} else {
				fmt.Printf("Seeded user: %s\n", user.Name)
			}
		} else {
			fmt.Printf("User %s already exists, skipping.\n", user.Name)
		}
	}

	fmt.Println("Seeding completed!")
}
