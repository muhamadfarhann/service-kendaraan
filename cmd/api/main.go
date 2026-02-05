package main

import (
	"fmt"
	"log"
	"os"
	"service-kendaraan/internal/domain"
	"service-kendaraan/internal/handler"
	"service-kendaraan/internal/middleware"
	"service-kendaraan/internal/repository"
	"service-kendaraan/internal/service"
	"service-kendaraan/pkg/database"

	"github.com/gin-gonic/gin"
)

func main() {
	// Initialize Database
	database.ConnectDB()

	// Run Migrations
	err := database.DB.AutoMigrate(
		&domain.User{},
		&domain.Vehicle{},
		&domain.Booking{},
		&domain.ServiceRecord{},
		&domain.ServiceItem{},
		&domain.ServicePhoto{},
		&domain.Review{},
	)
	if err != nil {
		log.Fatal("Migration failed:", err)
	}

	// Repositories
	userRepo := repository.NewUserRepository(database.DB)
	vehicleRepo := repository.NewVehicleRepository(database.DB)
	bookingRepo := repository.NewBookingRepository(database.DB)
	serviceRepo := repository.NewServiceRepository(database.DB)
	reviewRepo := repository.NewReviewRepository(database.DB)

	// Services
	authService := service.NewAuthService(userRepo)
	vehicleService := service.NewVehicleService(vehicleRepo)
	bookingService := service.NewBookingService(bookingRepo)
	serviceRecordService := service.NewServiceRecordService(serviceRepo)
	reviewService := service.NewReviewService(reviewRepo)

	// Handlers
	authHandler := handler.NewAuthHandler(authService)
	vehicleHandler := handler.NewVehicleHandler(vehicleService)
	bookingHandler := handler.NewBookingHandler(bookingService)
	serviceRecordHandler := handler.NewServiceRecordHandler(serviceRecordService)
	reviewHandler := handler.NewReviewHandler(reviewService)
	mekanikHandler := handler.NewMekanikHandler(bookingService, serviceRecordService)
	adminHandler := handler.NewAdminHandler(userRepo)

	r := gin.Default()

	// Routes
	auth := r.Group("/auth")
	{
		auth.POST("/register", authHandler.Register)
	}
	r.POST("/oauth/token", authHandler.Token)

	// Pelanggan Routes
	pelanggan := r.Group("/pelanggan")
	pelanggan.Use(middleware.AuthMiddleware(), middleware.RoleMiddleware(string(domain.RolePelanggan)))
	{
		vehicles := pelanggan.Group("/vehicles")
		{
			vehicles.POST("/", vehicleHandler.AddVehicle)
			vehicles.GET("/", vehicleHandler.GetVehicles)
			vehicles.PUT("/:id", vehicleHandler.UpdateVehicle)
			vehicles.DELETE("/:id", vehicleHandler.DeleteVehicle)
		}

		bookings := pelanggan.Group("/bookings")
		{
			bookings.POST("/", bookingHandler.CreateBooking)
			bookings.GET("/", bookingHandler.GetUserBookings)
			bookings.GET("/:id", bookingHandler.GetBookingDetail)
		}

		services := pelanggan.Group("/services")
		{
			services.GET("/history", serviceRecordHandler.GetServiceHistory)
			services.GET("/:booking_id", serviceRecordHandler.GetServiceDetail)
		}

		reviews := pelanggan.Group("/reviews")
		{
			reviews.POST("/", reviewHandler.AddReview)
		}
	}

	// Mekanik Routes
	mekanik := r.Group("/mekanik")
	mekanik.Use(middleware.AuthMiddleware(), middleware.RoleMiddleware(string(domain.RoleMekanik)))
	{
		bookings := mekanik.Group("/bookings")
		{
			bookings.GET("/", mekanikHandler.GetBookings)
			bookings.PUT("/:id/status", mekanikHandler.UpdateStatus)
		}
		mekanik.POST("/services", mekanikHandler.CreateServiceRecord)
	}

	// Admin Routes
	admin := r.Group("/admin")
	admin.Use(middleware.AuthMiddleware(), middleware.RoleMiddleware(string(domain.RoleAdmin)))
	{
		admin.GET("/dashboard", adminHandler.GetDashboard)
		admin.GET("/users", adminHandler.GetUsers)
	}

	r.GET("/ping", func(c *gin.Context) {
		c.JSON(200, gin.H{
			"message": "pong",
		})
	})

	host := os.Getenv("APP_HOST")
	port := os.Getenv("APP_PORT")
	if host == "" {
		host = "0.0.0.0"
	}
	if port == "" {
		port = "8080"
	}

	address := fmt.Sprintf("%s:%s", host, port)
	log.Printf("Server starting on %s", address)
	r.Run(address)
}
