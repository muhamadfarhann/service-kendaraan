package service

import (
	"errors"
	"service-kendaraan/internal/domain"
	"service-kendaraan/internal/repository"
	"service-kendaraan/pkg/utils"

	"golang.org/x/crypto/bcrypt"
)

type OAuth2Token struct {
	AccessToken  string `json:"access_token"`
	TokenType    string `json:"token_type"`
	ExpiresIn    int64  `json:"expires_in"`
	RefreshToken string `json:"refresh_token,omitempty"`
	Scope        string `json:"scope,omitempty"`
}

type AuthService interface {
	Register(name, phone, password string, role domain.Role) error
	Login(phone, password string) (*OAuth2Token, error)
}

type authService struct {
	repo repository.UserRepository
}

func NewAuthService(repo repository.UserRepository) AuthService {
	return &authService{repo}
}

func (s *authService) Register(name, phone, password string, role domain.Role) error {
	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
	if err != nil {
		return err
	}

	user := &domain.User{
		Name:     name,
		Phone:    phone,
		Password: string(hashedPassword),
		Role:     role,
	}

	return s.repo.Create(user)
}

func (s *authService) Login(phone, password string) (*OAuth2Token, error) {
	user, err := s.repo.FindByPhone(phone)
	if err != nil {
		return nil, errors.New("invalid phone or password")
	}

	err = bcrypt.CompareHashAndPassword([]byte(user.Password), []byte(password))
	if err != nil {
		return nil, errors.New("invalid phone or password")
	}

	token, err := utils.GenerateToken(user.ID, string(user.Role))
	if err != nil {
		return nil, err
	}

	return &OAuth2Token{
		AccessToken: token,
		TokenType:   "Bearer",
		ExpiresIn:   86400, // 24 jam dalam detik
	}, nil
}
