package postgres

import (
	"delivery_app/backend/internal/domain"

	"gorm.io/gorm"
	"gorm.io/gorm/clause"
)

type orderRepository struct {
	db *gorm.DB
}

func NewOrderRepository(db *gorm.DB) domain.OrderRepository {
	return &orderRepository{db: db}
}

func (r *orderRepository) Create(order *domain.Order) error {
	items := make([]OrderItemModel, len(order.Items))
	for i, it := range order.Items {
		items[i] = OrderItemModel{
			MenuItemID: it.MenuItemID,
			Name:       it.Name,
			Quantity:   it.Quantity,
			Price:      it.Price,
		}
	}
	m := &OrderModel{
		UserID:       order.UserID,
		RestaurantID: order.RestaurantID,
		AddressID:    order.AddressID,
		Status:       string(order.Status),
		Total:        order.Total,
		Items:        items,
	}
	if err := r.db.Create(m).Error; err != nil {
		return err
	}
	order.ID = m.ID
	order.CreatedAt = m.CreatedAt
	return nil
}

func (r *orderRepository) FindByID(id uint) (*domain.Order, error) {
	var m OrderModel
	if err := r.db.Preload("Items").First(&m, id).Error; err != nil {
		return nil, err
	}
	o := toDomainOrder(m)
	return &o, nil
}

func (r *orderRepository) FindByUserID(userID uint, page, limit int) ([]domain.Order, int64, error) {
	var models []OrderModel
	var count int64

	query := r.db.Model(&OrderModel{}).Where("user_id = ?", userID)
	query.Count(&count)

	offset := (page - 1) * limit
	if err := query.Preload("Items").Order("created_at desc").Offset(offset).Limit(limit).Find(&models).Error; err != nil {
		return nil, 0, err
	}

	orders := make([]domain.Order, len(models))
	for i, m := range models {
		orders[i] = toDomainOrder(m)
	}
	return orders, count, nil
}

func (r *orderRepository) UpdateStatus(id uint, status domain.OrderStatus) error {
	return r.db.Model(&OrderModel{}).Where("id = ?", id).Update("status", string(status)).Error
}

func (r *orderRepository) GetTracking(orderID uint) (*domain.OrderTracking, error) {
	var m OrderTrackingModel
	if err := r.db.Where("order_id = ?", orderID).First(&m).Error; err != nil {
		return nil, err
	}
	return &domain.OrderTracking{
		ID:       m.ID,
		OrderID:  m.OrderID,
		DriverID: m.DriverID,
		Lat:      m.Lat,
		Lng:      m.Lng,
	}, nil
}

func (r *orderRepository) UpsertTracking(tracking *domain.OrderTracking) error {
	m := OrderTrackingModel{
		OrderID:  tracking.OrderID,
		DriverID: tracking.DriverID,
		Lat:      tracking.Lat,
		Lng:      tracking.Lng,
	}
	return r.db.Clauses(clause.OnConflict{
		Columns:   []clause.Column{{Name: "order_id"}},
		DoUpdates: clause.AssignmentColumns([]string{"driver_id", "lat", "lng", "updated_at"}),
	}).Create(&m).Error
}

func toDomainOrder(m OrderModel) domain.Order {
	items := make([]domain.OrderItem, len(m.Items))
	for i, it := range m.Items {
		items[i] = domain.OrderItem{
			ID:         it.ID,
			OrderID:    it.OrderID,
			MenuItemID: it.MenuItemID,
			Name:       it.Name,
			Quantity:   it.Quantity,
			Price:      it.Price,
		}
	}
	return domain.Order{
		ID:           m.ID,
		UserID:       m.UserID,
		RestaurantID: m.RestaurantID,
		AddressID:    m.AddressID,
		Status:       domain.OrderStatus(m.Status),
		Total:        m.Total,
		Items:        items,
		CreatedAt:    m.CreatedAt,
		UpdatedAt:    m.UpdatedAt,
	}
}
