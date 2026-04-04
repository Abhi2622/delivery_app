package handler

import (
	"net/http"
	"strconv"

	"delivery_app/backend/internal/usecase"

	"github.com/gin-gonic/gin"
)

type RestaurantHandler struct {
	restaurantUsecase *usecase.RestaurantUsecase
}

func NewRestaurantHandler(restaurantUsecase *usecase.RestaurantUsecase) *RestaurantHandler {
	return &RestaurantHandler{restaurantUsecase: restaurantUsecase}
}

func (h *RestaurantHandler) GetRestaurants(c *gin.Context) {
	search := c.Query("search")
	categoryID, _ := strconv.ParseUint(c.Query("category_id"), 10, 64)
	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "20"))

	restaurants, total, err := h.restaurantUsecase.GetRestaurants(search, uint(categoryID), page, limit)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{
		"data":  restaurants,
		"total": total,
		"page":  page,
		"limit": limit,
	})
}

func (h *RestaurantHandler) GetRestaurant(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id"})
		return
	}

	restaurant, err := h.restaurantUsecase.GetRestaurant(uint(id))
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "restaurant not found"})
		return
	}
	c.JSON(http.StatusOK, restaurant)
}

func (h *RestaurantHandler) GetMenu(c *gin.Context) {
	id, err := strconv.ParseUint(c.Param("id"), 10, 64)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id"})
		return
	}

	items, err := h.restaurantUsecase.GetMenu(uint(id))
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"items": items})
}

func (h *RestaurantHandler) GetCategories(c *gin.Context) {
	categories, err := h.restaurantUsecase.GetCategories()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"categories": categories})
}
