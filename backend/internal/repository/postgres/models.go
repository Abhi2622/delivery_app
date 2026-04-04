package postgres

import (
	"time"

	"gorm.io/gorm"
)

// GORM models (DB representation)

type UserModel struct {
	gorm.Model
	Name         string `gorm:"not null"`
	Email        string `gorm:"uniqueIndex;not null"`
	Phone        string
	PasswordHash string `gorm:"not null"`
	Role         string `gorm:"default:customer"`
}

func (UserModel) TableName() string { return "users" }

type AddressModel struct {
	gorm.Model
	UserID      uint    `gorm:"not null"`
	Label       string  `gorm:"not null"`
	FullAddress string  `gorm:"not null"`
	Lat         float64 `gorm:"not null"`
	Lng         float64 `gorm:"not null"`
}

func (AddressModel) TableName() string { return "addresses" }

type CategoryModel struct {
	gorm.Model
	Name string `gorm:"not null"`
	Icon string
}

func (CategoryModel) TableName() string { return "categories" }

type RestaurantModel struct {
	gorm.Model
	Name       string        `gorm:"not null"`
	CategoryID uint          `gorm:"not null"`
	Category   CategoryModel `gorm:"foreignKey:CategoryID"`
	Rating     float64       `gorm:"default:0"`
	ImageURL   string
	Lat        float64
	Lng        float64
	IsOpen     bool    `gorm:"default:true"`
	Distance   float64 `gorm:"->"`
}

func (RestaurantModel) TableName() string { return "restaurants" }

type MenuItemModel struct {
	gorm.Model
	RestaurantID uint    `gorm:"not null"`
	Name         string  `gorm:"not null"`
	Description  string
	Price        float64 `gorm:"not null"`
	ImageURL     string
	IsAvailable  bool `gorm:"default:true"`
}

func (MenuItemModel) TableName() string { return "menu_items" }

type OrderModel struct {
	gorm.Model
	UserID       uint             `gorm:"not null"`
	RestaurantID uint             `gorm:"not null"`
	AddressID    uint             `gorm:"not null"`
	Status       string           `gorm:"default:pending"`
	Total        float64          `gorm:"not null"`
	Items        []OrderItemModel `gorm:"foreignKey:OrderID"`
}

func (OrderModel) TableName() string { return "orders" }

type OrderItemModel struct {
	gorm.Model
	OrderID    uint    `gorm:"not null"`
	MenuItemID uint    `gorm:"not null"`
	Name       string  `gorm:"not null"`
	Quantity   int     `gorm:"not null"`
	Price      float64 `gorm:"not null"`
}

func (OrderItemModel) TableName() string { return "order_items" }

type OrderTrackingModel struct {
	ID        uint      `gorm:"primaryKey"`
	OrderID   uint      `gorm:"not null;uniqueIndex"`
	DriverID  uint      `gorm:"not null"`
	Lat       float64
	Lng       float64
	UpdatedAt time.Time
}

func (OrderTrackingModel) TableName() string { return "order_tracking" }

type FavoriteModel struct {
	UserID       uint           `gorm:"primaryKey;autoIncrement:false"`
	RestaurantID uint           `gorm:"primaryKey;autoIncrement:false"`
	Restaurant   RestaurantModel `gorm:"foreignKey:RestaurantID"`
}

func (FavoriteModel) TableName() string { return "favorites" }
