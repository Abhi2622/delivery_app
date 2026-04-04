package main

import (
	"context"
	"fmt"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"delivery_app/backend/internal/config"
	httpDelivery "delivery_app/backend/internal/delivery/http"
	"delivery_app/backend/internal/delivery/http/handler"
	"delivery_app/backend/internal/repository/postgres"
	"delivery_app/backend/internal/repository/redis"
	"delivery_app/backend/internal/usecase"
	"delivery_app/backend/pkg/logger"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		logger.Fatal("invalid configuration", "error", err)
	}

	// DB
	db, err := postgres.NewDB(cfg)
	if err != nil {
		logger.Fatal("DB connection failed", "error", err)
	}

	// Auto-migrate (dev only — gate behind env flag in production)
	if os.Getenv("RUN_MIGRATIONS") != "false" {
		if err := postgres.AutoMigrate(db); err != nil {
			logger.Fatal("migration failed", "error", err)
		}
	}

	// Redis
	redisClient, err := redis.NewClient(cfg)
	if err != nil {
		logger.Fatal("Redis connection failed", "error", err)
	}

	// Repositories
	userRepo := postgres.NewUserRepository(db)
	restaurantRepo := postgres.NewRestaurantRepository(db)
	orderRepo := postgres.NewOrderRepository(db)
	tokenRepo := redis.NewTokenRepository(redisClient)

	// Usecases
	authUsecase := usecase.NewAuthUsecase(userRepo, tokenRepo, cfg)
	userUsecase := usecase.NewUserUsecase(userRepo)
	restaurantUsecase := usecase.NewRestaurantUsecase(restaurantRepo)
	orderUsecase := usecase.NewOrderUsecase(orderRepo)

	// Handlers
	authHandler := handler.NewAuthHandler(authUsecase)
	userHandler := handler.NewUserHandler(userUsecase)
	restaurantHandler := handler.NewRestaurantHandler(restaurantUsecase)
	orderHandler := handler.NewOrderHandler(orderUsecase)
	paymentHandler := handler.NewPaymentHandler(cfg, orderUsecase)

	// Router
	engine := httpDelivery.NewRouter(
		authHandler,
		userHandler,
		restaurantHandler,
		orderHandler,
		paymentHandler,
		cfg.JWTSecret,
		tokenRepo,
		cfg.AllowedOrigins,
	)

	srv := &http.Server{
		Addr:         fmt.Sprintf(":%s", cfg.ServerPort),
		Handler:      engine,
		ReadTimeout:  15 * time.Second,
		WriteTimeout: 15 * time.Second,
		IdleTimeout:  60 * time.Second,
	}

	// Start server in background
	go func() {
		logger.Info("server starting", "addr", srv.Addr)
		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			logger.Fatal("server error", "error", err)
		}
	}()

	// Graceful shutdown on SIGINT / SIGTERM
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit

	logger.Info("shutting down server...")
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	if err := srv.Shutdown(ctx); err != nil {
		logger.Error("forced shutdown", "error", err)
	}
	logger.Info("server stopped")
}
