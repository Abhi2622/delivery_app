package postgres

import "gorm.io/gorm"

func AutoMigrate(db *gorm.DB) error {
	return db.AutoMigrate(
		&UserModel{},
		&AddressModel{},
		&CategoryModel{},
		&RestaurantModel{},
		&MenuItemModel{},
		&OrderModel{},
		&OrderItemModel{},
		&OrderTrackingModel{},
		&FavoriteModel{},
	)
}
