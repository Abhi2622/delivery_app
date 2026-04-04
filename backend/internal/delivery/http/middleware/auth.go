package middleware

import (
	"net/http"
	"strings"

	"delivery_app/backend/internal/domain"
	"delivery_app/backend/pkg/jwt"

	"github.com/gin-gonic/gin"
)

func AuthMiddleware(jwtSecret string, tokenRepo domain.TokenRepository) gin.HandlerFunc {
	return func(c *gin.Context) {
		authHeader := c.GetHeader("Authorization")
		if authHeader == "" || !strings.HasPrefix(authHeader, "Bearer ") {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "missing or invalid authorization header"})
			return
		}

		tokenStr := strings.TrimPrefix(authHeader, "Bearer ")

		blacklisted, err := tokenRepo.IsBlacklisted(tokenStr)
		if err != nil || blacklisted {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "token has been revoked"})
			return
		}

		claims, err := jwt.ValidateToken(tokenStr, jwtSecret)
		if err != nil {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "invalid or expired token"})
			return
		}

		c.Set("user_id", claims.UserID)
		c.Set("email", claims.Email)
		c.Set("role", claims.Role)
		c.Set("token", tokenStr)
		c.Set("token_expiry", claims.ExpiresAt.Unix())
		c.Next()
	}
}
