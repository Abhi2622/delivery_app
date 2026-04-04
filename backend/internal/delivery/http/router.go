package http

import (
	"net/http"

	"delivery_app/backend/internal/delivery/http/handler"
	"delivery_app/backend/internal/delivery/http/middleware"
	"delivery_app/backend/internal/domain"

	"github.com/gin-gonic/gin"
)

func NewRouter(
	authHandler *handler.AuthHandler,
	userHandler *handler.UserHandler,
	restaurantHandler *handler.RestaurantHandler,
	orderHandler *handler.OrderHandler,
	paymentHandler *handler.PaymentHandler,
	jwtSecret string,
	tokenRepo domain.TokenRepository,
	allowedOrigins []string,
) *gin.Engine {
	r := gin.New()
	r.Use(gin.Recovery())
	r.Use(corsMiddleware(allowedOrigins))

	// Health / readiness probes
	r.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"status": "ok"})
	})
	r.GET("/ready", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"status": "ready"})
	})

	v1 := r.Group("/api/v1")

	// Public auth routes
	auth := v1.Group("/auth")
	{
		auth.POST("/register", authHandler.Register)
		auth.POST("/login", authHandler.Login)
		auth.POST("/refresh", authHandler.Refresh)
		auth.POST("/phone", authHandler.PhoneAuth)
	}

	// Public browse routes
	public := v1.Group("")
	{
		public.GET("/restaurants", restaurantHandler.GetRestaurants)
		public.GET("/restaurants/:id", restaurantHandler.GetRestaurant)
		public.GET("/restaurants/:id/menu", restaurantHandler.GetMenu)
		public.GET("/categories", restaurantHandler.GetCategories)
	}

	// Protected routes
	protected := v1.Group("")
	protected.Use(middleware.AuthMiddleware(jwtSecret, tokenRepo))
	{
		protected.POST("/auth/logout", authHandler.Logout)

		users := protected.Group("/users/me")
		{
			users.GET("", userHandler.GetProfile)
			users.PUT("", userHandler.UpdateProfile)
			users.GET("/addresses", userHandler.GetAddresses)
			users.POST("/addresses", userHandler.AddAddress)
			users.DELETE("/addresses/:id", userHandler.DeleteAddress)
			users.GET("/favorites", restaurantHandler.GetFavorites)
			users.GET("/favorites/:id", restaurantHandler.IsFavorite)
			users.POST("/favorites/:id", restaurantHandler.ToggleFavorite)
		}


		orders := protected.Group("/orders")
		{
			orders.POST("", orderHandler.CreateOrder)
			orders.GET("", orderHandler.GetOrders)
			orders.GET("/:id", orderHandler.GetOrder)
			orders.PUT("/:id/cancel", orderHandler.CancelOrder)
			orders.GET("/:id/track", orderHandler.GetTracking)
		}

		payments := protected.Group("/payments")
		{
			payments.POST("/create-order", paymentHandler.CreateRazorpayOrder)
			payments.POST("/verify-and-place", paymentHandler.VerifyAndPlaceOrder)
		}
	}

	return r
}

func corsMiddleware(allowedOrigins []string) gin.HandlerFunc {
	originSet := make(map[string]struct{}, len(allowedOrigins))
	for _, o := range allowedOrigins {
		originSet[o] = struct{}{}
	}

	return func(c *gin.Context) {
		origin := c.Request.Header.Get("Origin")
		if _, ok := originSet[origin]; ok {
			c.Header("Access-Control-Allow-Origin", origin)
			c.Header("Vary", "Origin")
		}
		c.Header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		c.Header("Access-Control-Allow-Headers", "Authorization, Content-Type")
		c.Header("Access-Control-Max-Age", "86400")
		if c.Request.Method == http.MethodOptions {
			c.AbortWithStatus(http.StatusNoContent)
			return
		}
		c.Next()
	}
}
