package handler

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"net/http"

	"delivery_app/backend/internal/config"
	"delivery_app/backend/internal/usecase"

	"github.com/gin-gonic/gin"
	razorpay "github.com/razorpay/razorpay-go"
)

type PaymentHandler struct {
	cfg          *config.Config
	orderUsecase *usecase.OrderUsecase
}

func NewPaymentHandler(cfg *config.Config, orderUsecase *usecase.OrderUsecase) *PaymentHandler {
	return &PaymentHandler{cfg: cfg, orderUsecase: orderUsecase}
}

// CreateRazorpayOrder creates a Razorpay order and returns the order id + key.
func (h *PaymentHandler) CreateRazorpayOrder(c *gin.Context) {
	var req struct {
		Amount int `json:"amount" binding:"required,min=1"` // in paise
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	client := razorpay.NewClient(h.cfg.RazorpayKeyID, h.cfg.RazorpayKeySecret)
	data := map[string]interface{}{
		"amount":   req.Amount,
		"currency": "INR",
		"receipt":  "delivery_app_receipt",
	}

	order, err := client.Order.Create(data, nil)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to create payment order"})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"razorpay_order_id": order["id"],
		"amount":            req.Amount,
		"currency":          "INR",
		"key":               h.cfg.RazorpayKeyID,
	})
}

// VerifyAndPlaceOrder verifies Razorpay signature then creates the app order.
func (h *PaymentHandler) VerifyAndPlaceOrder(c *gin.Context) {
	userID := c.GetUint("user_id")

	var req struct {
		// Razorpay payment details
		RazorpayOrderID   string `json:"razorpay_order_id" binding:"required"`
		RazorpayPaymentID string `json:"razorpay_payment_id" binding:"required"`
		RazorpaySignature string `json:"razorpay_signature" binding:"required"`
		// App order details
		RestaurantID uint `json:"restaurant_id" binding:"required"`
		AddressID    uint `json:"address_id" binding:"required"`
		Items        []struct {
			MenuItemID uint    `json:"menu_item_id" binding:"required"`
			Name       string  `json:"name" binding:"required"`
			Quantity   int     `json:"quantity" binding:"required,min=1"`
			Price      float64 `json:"price" binding:"required"`
		} `json:"items" binding:"required,min=1"`
	}

	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	// Verify signature
	body := req.RazorpayOrderID + "|" + req.RazorpayPaymentID
	mac := hmac.New(sha256.New, []byte(h.cfg.RazorpayKeySecret))
	mac.Write([]byte(body))
	expected := hex.EncodeToString(mac.Sum(nil))

	if expected != req.RazorpaySignature {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid payment signature"})
		return
	}

	// Place the order
	items := make([]usecase.OrderItemInput, len(req.Items))
	for i, it := range req.Items {
		items[i] = usecase.OrderItemInput{
			MenuItemID: it.MenuItemID,
			Name:       it.Name,
			Quantity:   it.Quantity,
			Price:      it.Price,
		}
	}

	order, err := h.orderUsecase.CreateOrder(usecase.CreateOrderInput{
		UserID:       userID,
		RestaurantID: req.RestaurantID,
		AddressID:    req.AddressID,
		Items:        items,
	})
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusCreated, order)
}
