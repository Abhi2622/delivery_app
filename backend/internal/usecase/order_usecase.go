package usecase

import (
	"errors"

	"delivery_app/backend/internal/domain"
)

type OrderUsecase struct {
	orderRepo domain.OrderRepository
}

func NewOrderUsecase(orderRepo domain.OrderRepository) *OrderUsecase {
	return &OrderUsecase{orderRepo: orderRepo}
}

type CreateOrderInput struct {
	UserID       uint
	RestaurantID uint
	AddressID    uint
	Items        []OrderItemInput
}

type OrderItemInput struct {
	MenuItemID uint
	Name       string
	Quantity   int
	Price      float64
}

func (u *OrderUsecase) CreateOrder(input CreateOrderInput) (*domain.Order, error) {
	if len(input.Items) == 0 {
		return nil, errors.New("order must have at least one item")
	}

	var total float64
	items := make([]domain.OrderItem, len(input.Items))
	for i, it := range input.Items {
		items[i] = domain.OrderItem{
			MenuItemID: it.MenuItemID,
			Name:       it.Name,
			Quantity:   it.Quantity,
			Price:      it.Price,
		}
		total += it.Price * float64(it.Quantity)
	}

	order := &domain.Order{
		UserID:       input.UserID,
		RestaurantID: input.RestaurantID,
		AddressID:    input.AddressID,
		Status:       domain.OrderStatusPending,
		Total:        total,
		Items:        items,
	}

	if err := u.orderRepo.Create(order); err != nil {
		return nil, err
	}
	return order, nil
}

func (u *OrderUsecase) GetOrder(id, userID uint) (*domain.Order, error) {
	order, err := u.orderRepo.FindByID(id)
	if err != nil {
		return nil, errors.New("order not found")
	}
	if order.UserID != userID {
		return nil, errors.New("forbidden")
	}
	return order, nil
}

func (u *OrderUsecase) GetUserOrders(userID uint, page, limit int) ([]domain.Order, int64, error) {
	if page <= 0 {
		page = 1
	}
	if limit <= 0 || limit > 50 {
		limit = 20
	}
	return u.orderRepo.FindByUserID(userID, page, limit)
}

func (u *OrderUsecase) CancelOrder(id, userID uint) error {
	order, err := u.orderRepo.FindByID(id)
	if err != nil {
		return errors.New("order not found")
	}
	if order.UserID != userID {
		return errors.New("forbidden")
	}
	if order.Status != domain.OrderStatusPending {
		return errors.New("only pending orders can be cancelled")
	}
	return u.orderRepo.UpdateStatus(id, domain.OrderStatusCancelled)
}

func (u *OrderUsecase) GetTracking(orderID, userID uint) (*domain.OrderTracking, error) {
	order, err := u.orderRepo.FindByID(orderID)
	if err != nil {
		return nil, errors.New("order not found")
	}
	if order.UserID != userID {
		return nil, errors.New("forbidden")
	}
	return u.orderRepo.GetTracking(orderID)
}
