package usecase_test

import (
	"errors"
	"testing"

	"delivery_app/backend/internal/domain"
	"delivery_app/backend/internal/usecase"
)

type mockOrderRepo struct {
	orders map[uint]*domain.Order
	nextID uint
}

func newMockOrderRepo() *mockOrderRepo {
	return &mockOrderRepo{orders: make(map[uint]*domain.Order)}
}

func (m *mockOrderRepo) Create(o *domain.Order) error {
	m.nextID++
	o.ID = m.nextID
	cp := *o
	m.orders[o.ID] = &cp
	return nil
}
func (m *mockOrderRepo) FindByID(id uint) (*domain.Order, error) {
	o, ok := m.orders[id]
	if !ok {
		return nil, errors.New("not found")
	}
	cp := *o
	return &cp, nil
}
func (m *mockOrderRepo) FindByUserID(userID uint, _, _ int) ([]domain.Order, int64, error) {
	var result []domain.Order
	for _, o := range m.orders {
		if o.UserID == userID {
			result = append(result, *o)
		}
	}
	return result, int64(len(result)), nil
}
func (m *mockOrderRepo) UpdateStatus(id uint, status domain.OrderStatus) error {
	o, ok := m.orders[id]
	if !ok {
		return errors.New("not found")
	}
	o.Status = status
	return nil
}
func (m *mockOrderRepo) GetTracking(uint) (*domain.OrderTracking, error) {
	return nil, errors.New("not found")
}
func (m *mockOrderRepo) UpsertTracking(*domain.OrderTracking) error { return nil }

// --- tests ---

func TestCreateOrder_Success(t *testing.T) {
	uc := usecase.NewOrderUsecase(newMockOrderRepo())
	order, err := uc.CreateOrder(usecase.CreateOrderInput{
		UserID:       1,
		RestaurantID: 2,
		AddressID:    3,
		Items: []usecase.OrderItemInput{
			{MenuItemID: 10, Name: "Burger", Quantity: 2, Price: 9.99},
			{MenuItemID: 11, Name: "Fries", Quantity: 1, Price: 3.49},
		},
	})
	if err != nil {
		t.Fatalf("expected no error, got %v", err)
	}
	if order.ID == 0 {
		t.Error("expected order ID to be set")
	}
	expectedTotal := 2*9.99 + 3.49
	if order.Total != expectedTotal {
		t.Errorf("expected total %.2f, got %.2f", expectedTotal, order.Total)
	}
	if order.Status != domain.OrderStatusPending {
		t.Errorf("expected status pending, got %s", order.Status)
	}
}

func TestCreateOrder_EmptyItems(t *testing.T) {
	uc := usecase.NewOrderUsecase(newMockOrderRepo())
	_, err := uc.CreateOrder(usecase.CreateOrderInput{
		UserID: 1, RestaurantID: 2, AddressID: 3, Items: nil,
	})
	if err == nil {
		t.Fatal("expected error for empty items")
	}
}

func TestCancelOrder_Success(t *testing.T) {
	repo := newMockOrderRepo()
	uc := usecase.NewOrderUsecase(repo)

	order, _ := uc.CreateOrder(usecase.CreateOrderInput{
		UserID: 1, RestaurantID: 2, AddressID: 3,
		Items: []usecase.OrderItemInput{{MenuItemID: 1, Name: "Pizza", Quantity: 1, Price: 12.0}},
	})

	if err := uc.CancelOrder(order.ID, 1); err != nil {
		t.Fatalf("expected cancel to succeed, got %v", err)
	}

	updated, _ := repo.FindByID(order.ID)
	if updated.Status != domain.OrderStatusCancelled {
		t.Errorf("expected status cancelled, got %s", updated.Status)
	}
}

func TestCancelOrder_WrongUser(t *testing.T) {
	uc := usecase.NewOrderUsecase(newMockOrderRepo())
	order, _ := uc.CreateOrder(usecase.CreateOrderInput{
		UserID: 1, RestaurantID: 2, AddressID: 3,
		Items: []usecase.OrderItemInput{{MenuItemID: 1, Name: "Pizza", Quantity: 1, Price: 12.0}},
	})

	err := uc.CancelOrder(order.ID, 99) // different user
	if err == nil {
		t.Fatal("expected forbidden error")
	}
}

func TestGetOrder_NotFound(t *testing.T) {
	uc := usecase.NewOrderUsecase(newMockOrderRepo())
	_, err := uc.GetOrder(999, 1)
	if err == nil {
		t.Fatal("expected not found error")
	}
}
