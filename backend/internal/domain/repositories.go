package domain

// UserRepository defines persistence operations for users.
type UserRepository interface {
	Create(user *User) error
	FindByEmail(email string) (*User, error)
	FindByPhone(phone string) (*User, error)
	FindByID(id uint) (*User, error)
	Update(user *User) error
	GetAddresses(userID uint) ([]Address, error)
	AddAddress(address *Address) error
	DeleteAddress(userID, addressID uint) error
}

// RestaurantRepository defines persistence operations for restaurants.
type RestaurantRepository interface {
	FindAll(search string, categoryID uint, lat, lng float64, page, limit int) ([]Restaurant, int64, error)
	FindByID(id uint) (*Restaurant, error)
	GetMenuItems(restaurantID uint) ([]MenuItem, error)
	GetCategories() ([]Category, error)
	ToggleFavorite(userID, restaurantID uint) error
	IsFavorite(userID, restaurantID uint) (bool, error)
	GetFavorites(userID uint) ([]Restaurant, error)
}

// OrderRepository defines persistence operations for orders.
type OrderRepository interface {
	Create(order *Order) error
	FindByID(id uint) (*Order, error)
	FindByUserID(userID uint, page, limit int) ([]Order, int64, error)
	UpdateStatus(id uint, status OrderStatus) error
	GetTracking(orderID uint) (*OrderTracking, error)
	UpsertTracking(tracking *OrderTracking) error
}

// TokenRepository defines operations for JWT token blacklisting.
type TokenRepository interface {
	BlacklistToken(token string, expiry int64) error
	IsBlacklisted(token string) (bool, error)
}
