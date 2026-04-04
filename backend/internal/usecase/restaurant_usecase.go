package usecase

import (
	"delivery_app/backend/internal/domain"
)

type RestaurantUsecase struct {
	restaurantRepo domain.RestaurantRepository
}

func NewRestaurantUsecase(restaurantRepo domain.RestaurantRepository) *RestaurantUsecase {
	return &RestaurantUsecase{restaurantRepo: restaurantRepo}
}

func (u *RestaurantUsecase) GetRestaurants(search string, categoryID uint, lat, lng float64, page, limit int) ([]domain.Restaurant, int64, error) {
	if page <= 0 {
		page = 1
	}
	if limit <= 0 || limit > 50 {
		limit = 20
	}
	return u.restaurantRepo.FindAll(search, categoryID, lat, lng, page, limit)
}

func (u *RestaurantUsecase) GetRestaurant(id uint) (*domain.Restaurant, error) {
	return u.restaurantRepo.FindByID(id)
}

func (u *RestaurantUsecase) GetMenu(restaurantID uint) ([]domain.MenuItem, error) {
	return u.restaurantRepo.GetMenuItems(restaurantID)
}

func (u *RestaurantUsecase) GetCategories() ([]domain.Category, error) {
	return u.restaurantRepo.GetCategories()
}

func (u *RestaurantUsecase) ToggleFavorite(userID, restaurantID uint) error {
	return u.restaurantRepo.ToggleFavorite(userID, restaurantID)
}

func (u *RestaurantUsecase) IsFavorite(userID, restaurantID uint) (bool, error) {
	return u.restaurantRepo.IsFavorite(userID, restaurantID)
}

func (u *RestaurantUsecase) GetFavorites(userID uint) ([]domain.Restaurant, error) {
	return u.restaurantRepo.GetFavorites(userID)
}
