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

func (r *restaurantRepository) FindAll(search string, categoryID uint, page, limit int) ([]domain.Restaurant, int64, error) {
	var models []RestaurantModel
	var count int64

	query := r.db.Model(&RestaurantModel{}).Preload("Category")
	if search != "" {
		query = query.Where("name ILIKE ?", "%"+search+"%")
	}
	if categoryID > 0 {
		query = query.Where("category_id = ?", categoryID)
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
	}
}
