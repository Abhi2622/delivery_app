package usecase

import (
	"errors"

	"delivery_app/backend/internal/config"
	"delivery_app/backend/internal/domain"
	"delivery_app/backend/pkg/hash"
	"delivery_app/backend/pkg/jwt"
	"gorm.io/gorm"
)

type AuthUsecase struct {
	userRepo  domain.UserRepository
	tokenRepo domain.TokenRepository
	cfg       *config.Config
}

func NewAuthUsecase(userRepo domain.UserRepository, tokenRepo domain.TokenRepository, cfg *config.Config) *AuthUsecase {
	return &AuthUsecase{userRepo: userRepo, tokenRepo: tokenRepo, cfg: cfg}
}

type RegisterInput struct {
	Name     string
	Email    string
	Phone    string
	Password string
}

type AuthOutput struct {
	User         *domain.User
	AccessToken  string
	RefreshToken string
}

func (u *AuthUsecase) Register(input RegisterInput) (*AuthOutput, error) {
	existing, _ := u.userRepo.FindByEmail(input.Email)
	if existing != nil {
		return nil, errors.New("email already registered")
	}

	hashed, err := hash.HashPassword(input.Password)
	if err != nil {
		return nil, err
	}

	user := &domain.User{
		Name:         input.Name,
		Email:        input.Email,
		Phone:        input.Phone,
		PasswordHash: hashed,
		Role:         domain.RoleCustomer,
	}
	if err := u.userRepo.Create(user); err != nil {
		return nil, err
	}

	tokens, err := jwt.GenerateTokenPair(user.ID, user.Email, string(user.Role),
		u.cfg.JWTSecret, u.cfg.JWTRefreshSecret,
		u.cfg.JWTAccessExpiry, u.cfg.JWTRefreshExpiry)
	if err != nil {
		return nil, err
	}

	return &AuthOutput{User: user, AccessToken: tokens.AccessToken, RefreshToken: tokens.RefreshToken}, nil
}

func (u *AuthUsecase) Login(email, password string) (*AuthOutput, error) {
	user, err := u.userRepo.FindByEmail(email)
	if err != nil {
		return nil, errors.New("invalid credentials")
	}

	if !hash.CheckPassword(password, user.PasswordHash) {
		return nil, errors.New("invalid credentials")
	}

	tokens, err := jwt.GenerateTokenPair(user.ID, user.Email, string(user.Role),
		u.cfg.JWTSecret, u.cfg.JWTRefreshSecret,
		u.cfg.JWTAccessExpiry, u.cfg.JWTRefreshExpiry)
	if err != nil {
		return nil, err
	}

	return &AuthOutput{User: user, AccessToken: tokens.AccessToken, RefreshToken: tokens.RefreshToken}, nil
}

func (u *AuthUsecase) Refresh(refreshToken string) (*AuthOutput, error) {
	blacklisted, err := u.tokenRepo.IsBlacklisted(refreshToken)
	if err != nil || blacklisted {
		return nil, errors.New("token is invalid or expired")
	}

	claims, err := jwt.ValidateToken(refreshToken, u.cfg.JWTRefreshSecret)
	if err != nil {
		return nil, errors.New("invalid refresh token")
	}

	user, err := u.userRepo.FindByID(claims.UserID)
	if err != nil {
		return nil, errors.New("user not found")
	}

	tokens, err := jwt.GenerateTokenPair(user.ID, user.Email, string(user.Role),
		u.cfg.JWTSecret, u.cfg.JWTRefreshSecret,
		u.cfg.JWTAccessExpiry, u.cfg.JWTRefreshExpiry)
	if err != nil {
		return nil, err
	}

	return &AuthOutput{User: user, AccessToken: tokens.AccessToken, RefreshToken: tokens.RefreshToken}, nil
}

// PhoneAuth finds or creates a user by phone number (used after Firebase phone auth).
func (u *AuthUsecase) PhoneAuth(phone, name string) (*AuthOutput, error) {
	user, err := u.userRepo.FindByPhone(phone)
	if err != nil && !errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, err
	}
	if errors.Is(err, gorm.ErrRecordNotFound) {
		// User doesn't exist — create one
		user = &domain.User{
			Name:  name,
			Phone: phone,
			Email: phone + "@phone.local", // placeholder email
			Role:  domain.RoleCustomer,
		}
		hashed, _ := hash.HashPassword(phone + "_firebase")
		user.PasswordHash = hashed
		if err := u.userRepo.Create(user); err != nil {
			return nil, err
		}
	}

	tokens, err := jwt.GenerateTokenPair(user.ID, user.Email, string(user.Role),
		u.cfg.JWTSecret, u.cfg.JWTRefreshSecret,
		u.cfg.JWTAccessExpiry, u.cfg.JWTRefreshExpiry)
	if err != nil {
		return nil, err
	}

	return &AuthOutput{User: user, AccessToken: tokens.AccessToken, RefreshToken: tokens.RefreshToken}, nil
}

func (u *AuthUsecase) Logout(accessToken string, expiry int64) error {
	return u.tokenRepo.BlacklistToken(accessToken, expiry)
}
