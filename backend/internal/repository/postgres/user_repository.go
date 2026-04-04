package postgres

import (
	"delivery_app/backend/internal/domain"

	"gorm.io/gorm"
)

type userRepository struct {
	db *gorm.DB
}

func NewUserRepository(db *gorm.DB) domain.UserRepository {
	return &userRepository{db: db}
}

func (r *userRepository) Create(user *domain.User) error {
	m := &UserModel{
		Name:         user.Name,
		Email:        user.Email,
		Phone:        user.Phone,
		PasswordHash: user.PasswordHash,
		Role:         string(user.Role),
	}
	if err := r.db.Create(m).Error; err != nil {
		return err
	}
	user.ID = m.ID
	user.CreatedAt = m.CreatedAt
	return nil
}

func (r *userRepository) FindByPhone(phone string) (*domain.User, error) {
	var m UserModel
	if err := r.db.Where("phone = ?", phone).First(&m).Error; err != nil {
		return nil, err
	}
	return toDomainUser(m), nil
}

func (r *userRepository) FindByEmail(email string) (*domain.User, error) {
	var m UserModel
	if err := r.db.Where("email = ?", email).First(&m).Error; err != nil {
		return nil, err
	}
	return toDomainUser(m), nil
}

func (r *userRepository) FindByID(id uint) (*domain.User, error) {
	var m UserModel
	if err := r.db.First(&m, id).Error; err != nil {
		return nil, err
	}
	return toDomainUser(m), nil
}

func (r *userRepository) Update(user *domain.User) error {
	return r.db.Model(&UserModel{}).Where("id = ?", user.ID).Updates(map[string]interface{}{
		"name":  user.Name,
		"phone": user.Phone,
	}).Error
}

func (r *userRepository) GetAddresses(userID uint) ([]domain.Address, error) {
	var models []AddressModel
	if err := r.db.Where("user_id = ?", userID).Find(&models).Error; err != nil {
		return nil, err
	}
	addresses := make([]domain.Address, len(models))
	for i, m := range models {
		addresses[i] = domain.Address{
			ID:          m.ID,
			UserID:      m.UserID,
			Label:       m.Label,
			FullAddress: m.FullAddress,
			Lat:         m.Lat,
			Lng:         m.Lng,
		}
	}
	return addresses, nil
}

func (r *userRepository) AddAddress(address *domain.Address) error {
	m := &AddressModel{
		UserID:      address.UserID,
		Label:       address.Label,
		FullAddress: address.FullAddress,
		Lat:         address.Lat,
		Lng:         address.Lng,
	}
	if err := r.db.Create(m).Error; err != nil {
		return err
	}
	address.ID = m.ID
	return nil
}

func (r *userRepository) DeleteAddress(userID, addressID uint) error {
	return r.db.Where("id = ? AND user_id = ?", addressID, userID).Delete(&AddressModel{}).Error
}

func toDomainUser(m UserModel) *domain.User {
	return &domain.User{
		ID:           m.ID,
		Name:         m.Name,
		Email:        m.Email,
		Phone:        m.Phone,
		PasswordHash: m.PasswordHash,
		Role:         domain.UserRole(m.Role),
		CreatedAt:    m.CreatedAt,
		UpdatedAt:    m.UpdatedAt,
	}
}
