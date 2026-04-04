package postgres

import (
	"delivery_app/backend/internal/domain"

	"gorm.io/gorm"
)

type restaurantRepository struct {
	db *gorm.DB
}

func NewRestaurantRepository(db *gorm.DB) domain.RestaurantRepository {
	return &restaurantRepository{db: db}
}

func (r *restaurantRepository) FindAll(search string, categoryID uint, lat, lng float64, page, limit int) ([]domain.Restaurant, int64, error) {
	var models []RestaurantModel
	var count int64

	query := r.db.Model(&RestaurantModel{}).Preload("Category")
	if search != "" {
		query = query.Where("name ILIKE ?", "%"+search+"%")
	}
	if categoryID > 0 {
		query = query.Where("category_id = ?", categoryID)
	}

	if lat != 0 && lng != 0 {
		// Use Haversine formula to calculate distance in km
		// 6371 is Earth's radius in km
		query = query.Select("*, (6371 * acos(cos(radians(?)) * cos(radians(lat)) * cos(radians(lng) - radians(?)) + sin(radians(?)) * sin(radians(lat)))) AS distance", lat, lng, lat).Order("distance ASC")
	}

	query.Count(&count)

	offset := (page - 1) * limit
	if err := query.Offset(offset).Limit(limit).Find(&models).Error; err != nil {
		return nil, 0, err
	}

	restaurants := make([]domain.Restaurant, len(models))
	for i, m := range models {
		restaurants[i] = toDomainRestaurant(m)
	}
	return restaurants, count, nil
}

func (r *restaurantRepository) FindByID(id uint) (*domain.Restaurant, error) {
	var m RestaurantModel
	if err := r.db.Preload("Category").First(&m, id).Error; err != nil {
		return nil, err
	}
	res := toDomainRestaurant(m)
	return &res, nil
}

func (r *restaurantRepository) GetMenuItems(restaurantID uint) ([]domain.MenuItem, error) {
	var models []MenuItemModel
	if err := r.db.Where("restaurant_id = ?", restaurantID).Find(&models).Error; err != nil {
		return nil, err
	}
	items := make([]domain.MenuItem, len(models))
	for i, m := range models {
		items[i] = domain.MenuItem{
			ID:           m.ID,
			RestaurantID: m.RestaurantID,
			Name:         m.Name,
			Description:  m.Description,
			Price:        m.Price,
			ImageURL:     m.ImageURL,
			IsAvailable:  m.IsAvailable,
		}
	}
	return items, nil
}

func (r *restaurantRepository) GetCategories() ([]domain.Category, error) {
	var models []CategoryModel
	if err := r.db.Find(&models).Error; err != nil {
		return nil, err
	}
	cats := make([]domain.Category, len(models))
	for i, m := range models {
		cats[i] = domain.Category{ID: m.ID, Name: m.Name, Icon: m.Icon}
	}
	return cats, nil
}

func toDomainRestaurant(m RestaurantModel) domain.Restaurant {
	return domain.Restaurant{
		ID:         m.ID,
		Name:       m.Name,
		CategoryID: m.CategoryID,
		Category:   domain.Category{ID: m.Category.ID, Name: m.Category.Name, Icon: m.Category.Icon},
		Rating:     m.Rating,
		ImageURL:   m.ImageURL,
		Lat:        m.Lat,
		Lng:        m.Lng,
		IsOpen:     m.IsOpen,
		Distance:   m.Distance,
	}
}

func (r *restaurantRepository) ToggleFavorite(userID, restaurantID uint) error {
	var fav FavoriteModel
	result := r.db.Where("user_id = ? AND restaurant_id = ?", userID, restaurantID).First(&fav)
	if result.Error == nil {
		return r.db.Delete(&fav).Error
	}
	return r.db.Create(&FavoriteModel{UserID: userID, RestaurantID: restaurantID}).Error
}

func (r *restaurantRepository) IsFavorite(userID, restaurantID uint) (bool, error) {
	var count int64
	err := r.db.Model(&FavoriteModel{}).Where("user_id = ? AND restaurant_id = ?", userID, restaurantID).Count(&count).Error
	return count > 0, err
}

func (r *restaurantRepository) GetFavorites(userID uint) ([]domain.Restaurant, error) {
	var models []FavoriteModel
	err := r.db.Preload("Restaurant.Category").Where("user_id = ?", userID).Find(&models).Error
	if err != nil {
		return nil, err
	}
	res := make([]domain.Restaurant, len(models))
	for i, m := range models {
		res[i] = toDomainRestaurant(m.Restaurant)
	}
	return res, nil
}
