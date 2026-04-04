package usecase

import (
	"delivery_app/backend/internal/domain"
)

type UserUsecase struct {
	userRepo domain.UserRepository
}

func NewUserUsecase(userRepo domain.UserRepository) *UserUsecase {
	return &UserUsecase{userRepo: userRepo}
}

func (u *UserUsecase) GetProfile(userID uint) (*domain.User, error) {
	return u.userRepo.FindByID(userID)
}

func (u *UserUsecase) UpdateProfile(userID uint, name, phone string) (*domain.User, error) {
	user, err := u.userRepo.FindByID(userID)
	if err != nil {
		return nil, err
	}
	user.Name = name
	user.Phone = phone
	if err := u.userRepo.Update(user); err != nil {
		return nil, err
	}
	return user, nil
}

func (u *UserUsecase) GetAddresses(userID uint) ([]domain.Address, error) {
	return u.userRepo.GetAddresses(userID)
}

func (u *UserUsecase) AddAddress(userID uint, label, fullAddress string, lat, lng float64) (*domain.Address, error) {
	address := &domain.Address{
		UserID:      userID,
		Label:       label,
		FullAddress: fullAddress,
		Lat:         lat,
		Lng:         lng,
	}
	if err := u.userRepo.AddAddress(address); err != nil {
		return nil, err
	}
	return address, nil
}

func (u *UserUsecase) DeleteAddress(userID, addressID uint) error {
	return u.userRepo.DeleteAddress(userID, addressID)
}
