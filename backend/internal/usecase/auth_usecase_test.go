package usecase_test

import (
	"errors"
	"testing"
	"time"

	"delivery_app/backend/internal/config"
	"delivery_app/backend/internal/domain"
	"delivery_app/backend/internal/usecase"
	"delivery_app/backend/pkg/hash"
)

// --- mocks ---

type mockUserRepo struct {
	users map[string]*domain.User
	byID  map[uint]*domain.User
	nextID uint
}

func newMockUserRepo() *mockUserRepo {
	return &mockUserRepo{users: make(map[string]*domain.User), byID: make(map[uint]*domain.User)}
}

func (m *mockUserRepo) Create(u *domain.User) error {
	if _, exists := m.users[u.Email]; exists {
		return errors.New("duplicate email")
	}
	m.nextID++
	u.ID = m.nextID
	u.CreatedAt = time.Now()
	m.users[u.Email] = u
	m.byID[u.ID] = u
	return nil
}
func (m *mockUserRepo) FindByEmail(email string) (*domain.User, error) {
	u, ok := m.users[email]
	if !ok {
		return nil, errors.New("not found")
	}
	return u, nil
}
func (m *mockUserRepo) FindByID(id uint) (*domain.User, error) {
	u, ok := m.byID[id]
	if !ok {
		return nil, errors.New("not found")
	}
	return u, nil
}
func (m *mockUserRepo) FindByPhone(phone string) (*domain.User, error) {
	for _, u := range m.byID {
		if u.Phone == phone {
			return u, nil
		}
	}
	return nil, errors.New("not found")
}
func (m *mockUserRepo) Update(u *domain.User) error          { return nil }
func (m *mockUserRepo) GetAddresses(uint) ([]domain.Address, error) { return nil, nil }
func (m *mockUserRepo) AddAddress(*domain.Address) error     { return nil }
func (m *mockUserRepo) DeleteAddress(uint, uint) error       { return nil }

type mockTokenRepo struct {
	blacklist map[string]bool
}

func newMockTokenRepo() *mockTokenRepo {
	return &mockTokenRepo{blacklist: make(map[string]bool)}
}
func (m *mockTokenRepo) BlacklistToken(token string, _ int64) error {
	m.blacklist[token] = true
	return nil
}
func (m *mockTokenRepo) IsBlacklisted(token string) (bool, error) {
	return m.blacklist[token], nil
}

// --- helpers ---

func testConfig() *config.Config {
	return &config.Config{
		JWTSecret:        "test_jwt_secret_that_is_long_enough_32ch",
		JWTRefreshSecret: "test_refresh_secret_that_is_long_32chars",
		JWTAccessExpiry:  15 * time.Minute,
		JWTRefreshExpiry: 168 * time.Hour,
	}
}

// --- tests ---

func TestRegister_Success(t *testing.T) {
	uc := usecase.NewAuthUsecase(newMockUserRepo(), newMockTokenRepo(), testConfig())
	out, err := uc.Register(usecase.RegisterInput{
		Name: "Alice", Email: "alice@example.com", Password: "password123",
	})
	if err != nil {
		t.Fatalf("expected no error, got %v", err)
	}
	if out.User.Email != "alice@example.com" {
		t.Errorf("expected email alice@example.com, got %s", out.User.Email)
	}
	if out.AccessToken == "" {
		t.Error("expected access token to be non-empty")
	}
	if out.RefreshToken == "" {
		t.Error("expected refresh token to be non-empty")
	}
}

func TestRegister_DuplicateEmail(t *testing.T) {
	repo := newMockUserRepo()
	uc := usecase.NewAuthUsecase(repo, newMockTokenRepo(), testConfig())
	input := usecase.RegisterInput{Name: "Alice", Email: "alice@example.com", Password: "password123"}

	if _, err := uc.Register(input); err != nil {
		t.Fatalf("first register failed: %v", err)
	}
	_, err := uc.Register(input)
	if err == nil {
		t.Fatal("expected error for duplicate email, got nil")
	}
}

func TestLogin_Success(t *testing.T) {
	repo := newMockUserRepo()
	uc := usecase.NewAuthUsecase(repo, newMockTokenRepo(), testConfig())

	if _, err := uc.Register(usecase.RegisterInput{Name: "Bob", Email: "bob@example.com", Password: "secret123"}); err != nil {
		t.Fatalf("setup failed: %v", err)
	}

	out, err := uc.Login("bob@example.com", "secret123")
	if err != nil {
		t.Fatalf("expected login success, got %v", err)
	}
	if out.AccessToken == "" {
		t.Error("expected access token")
	}
}

func TestLogin_WrongPassword(t *testing.T) {
	repo := newMockUserRepo()
	uc := usecase.NewAuthUsecase(repo, newMockTokenRepo(), testConfig())

	if _, err := uc.Register(usecase.RegisterInput{Name: "Bob", Email: "bob@example.com", Password: "secret123"}); err != nil {
		t.Fatalf("setup failed: %v", err)
	}

	_, err := uc.Login("bob@example.com", "wrongpassword")
	if err == nil {
		t.Fatal("expected error for wrong password")
	}
}

func TestLogin_UnknownEmail(t *testing.T) {
	uc := usecase.NewAuthUsecase(newMockUserRepo(), newMockTokenRepo(), testConfig())
	_, err := uc.Login("nobody@example.com", "pass")
	if err == nil {
		t.Fatal("expected error for unknown email")
	}
}

func TestLogout_BlacklistsToken(t *testing.T) {
	tokenRepo := newMockTokenRepo()
	uc := usecase.NewAuthUsecase(newMockUserRepo(), tokenRepo, testConfig())

	expiry := time.Now().Add(15 * time.Minute).Unix()
	if err := uc.Logout("sometoken", expiry); err != nil {
		t.Fatalf("logout failed: %v", err)
	}
	blacklisted, _ := tokenRepo.IsBlacklisted("sometoken")
	if !blacklisted {
		t.Error("expected token to be blacklisted after logout")
	}
}

func TestHashPassword_RoundTrip(t *testing.T) {
	hashed, err := hash.HashPassword("mypassword")
	if err != nil {
		t.Fatalf("hash failed: %v", err)
	}
	if !hash.CheckPassword("mypassword", hashed) {
		t.Error("expected password check to pass")
	}
	if hash.CheckPassword("wrongpassword", hashed) {
		t.Error("expected wrong password check to fail")
	}
}
