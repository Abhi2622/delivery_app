package redis

import (
	"context"
	"fmt"
	"time"

	"delivery_app/backend/internal/domain"

	"github.com/redis/go-redis/v9"
)

type tokenRepository struct {
	client *redis.Client
}

func NewTokenRepository(client *redis.Client) domain.TokenRepository {
	return &tokenRepository{client: client}
}

func (r *tokenRepository) BlacklistToken(token string, expiry int64) error {
	ttl := time.Until(time.Unix(expiry, 0))
	if ttl <= 0 {
		return nil
	}
	key := fmt.Sprintf("blacklist:%s", token)
	return r.client.Set(context.Background(), key, "1", ttl).Err()
}

func (r *tokenRepository) IsBlacklisted(token string) (bool, error) {
	key := fmt.Sprintf("blacklist:%s", token)
	val, err := r.client.Exists(context.Background(), key).Result()
	if err != nil {
		return false, err
	}
	return val > 0, nil
}
