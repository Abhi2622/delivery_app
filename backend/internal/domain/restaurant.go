package domain

type Category struct {
	ID   uint   `json:"id"`
	Name string `json:"name"`
	Icon string `json:"icon"`
}

type Restaurant struct {
	ID         uint     `json:"id"`
	Name       string   `json:"name"`
	CategoryID uint     `json:"category_id"`
	Category   Category `json:"category"`
	Rating     float64  `json:"rating"`
	ImageURL   string   `json:"image_url"`
	Lat        float64  `json:"lat"`
	Lng        float64  `json:"lng"`
	IsOpen     bool     `json:"is_open"`
	Distance   float64  `json:"distance"`
}

type MenuItem struct {
	ID           uint    `json:"id"`
	RestaurantID uint    `json:"restaurant_id"`
	Name         string  `json:"name"`
	Description  string  `json:"description"`
	Price        float64 `json:"price"`
	ImageURL     string  `json:"image_url"`
	IsAvailable  bool    `json:"is_available"`
}
