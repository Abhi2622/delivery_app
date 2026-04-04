# Delivery App — Project Guide

## Project Overview
A full-stack delivery application with a Flutter frontend and Go backend, running locally via Docker.

## Monorepo Structure
```
delivery_app/
├── frontend/          # Flutter app (Provider + Clean Architecture)
├── backend/           # Go REST API
├── docker-compose.yml # PostgreSQL + Redis
└── CLAUDE.md
```

---

## Backend (Go)

### Stack
- **Framework:** Gin
- **Database:** PostgreSQL (via GORM)
- **Cache / Token Blacklist:** Redis
- **Auth:** JWT (access + refresh tokens)
- **Password hashing:** bcrypt
- **Migrations:** golang-migrate
- **Logging:** zap
- **WebSocket:** gorilla/websocket (live tracking)

### Directory Structure
```
backend/
├── cmd/api/main.go
├── internal/
│   ├── config/
│   ├── domain/
│   ├── repository/postgres/
│   ├── repository/redis/
│   ├── usecase/
│   └── delivery/http/
│       ├── handler/
│       ├── middleware/
│       └── router.go
├── pkg/
│   ├── jwt/
│   ├── hash/
│   └── logger/
├── migrations/
├── .env
├── Dockerfile
└── go.mod
```

### Environment Variables (backend/.env)
```
SERVER_PORT=8080
DB_HOST=localhost
DB_PORT=5432
DB_USER=delivery_user
DB_PASSWORD=delivery_pass
DB_NAME=delivery_db
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=
JWT_SECRET=supersecretjwtkey
JWT_REFRESH_SECRET=supersecretrefreshkey
JWT_ACCESS_EXPIRY=15m
JWT_REFRESH_EXPIRY=7d
```

### API Endpoints
#### Auth
- POST `/api/v1/auth/register`
- POST `/api/v1/auth/login`
- POST `/api/v1/auth/refresh`
- POST `/api/v1/auth/logout`

#### Users
- GET    `/api/v1/users/me`
- PUT    `/api/v1/users/me`
- GET    `/api/v1/users/me/addresses`
- POST   `/api/v1/users/me/addresses`
- DELETE `/api/v1/users/me/addresses/:id`

#### Restaurants
- GET `/api/v1/restaurants`
- GET `/api/v1/restaurants/:id`
- GET `/api/v1/restaurants/:id/menu`
- GET `/api/v1/categories`

#### Orders
- POST `/api/v1/orders`
- GET  `/api/v1/orders`
- GET  `/api/v1/orders/:id`
- PUT  `/api/v1/orders/:id/cancel`

#### Tracking
- GET `/api/v1/orders/:id/track`
- WS  `/ws/orders/:id/track`

### Database Schema
```
users            — id, name, email, phone, password_hash, created_at
addresses        — id, user_id, label, lat, lng, full_address
restaurants      — id, name, category_id, rating, image_url, lat, lng
categories       — id, name, icon
menu_items       — id, restaurant_id, name, price, description, image_url
orders           — id, user_id, restaurant_id, address_id, status, total, created_at
order_items      — id, order_id, menu_item_id, quantity, price
drivers          — id, user_id, current_lat, current_lng, is_available
order_tracking   — id, order_id, driver_id, lat, lng, updated_at
```

---

## Frontend (Flutter)

### Stack
- **State Management:** Provider (ChangeNotifier)
- **Architecture:** Clean Architecture (data / domain / presentation)
- **HTTP Client:** Dio
- **Local Storage:** flutter_secure_storage (tokens), Hive (cart/cache)
- **DI:** get_it
- **Navigation:** go_router
- **Maps:** google_maps_flutter
- **Push Notifications:** firebase_messaging

### Directory Structure
```
frontend/lib/
├── core/
│   ├── constants/
│   ├── errors/
│   ├── network/          # Dio client + interceptors
│   └── utils/
├── features/
│   ├── auth/
│   ├── home/
│   ├── cart/
│   ├── orders/
│   ├── tracking/
│   ├── profile/
│   └── notifications/
└── main.dart
```

### Feature Layer Pattern (each feature)
```
feature/
├── data/
│   ├── datasources/      # remote_datasource.dart, local_datasource.dart
│   ├── models/           # JSON models extending domain entities
│   └── repositories/     # Concrete repo implementations
├── domain/
│   ├── entities/         # Pure Dart classes
│   ├── repositories/     # Abstract interfaces
│   └── usecases/         # One class per action
└── presentation/
    ├── providers/        # ChangeNotifier classes
    ├── screens/
    └── widgets/
```

### Environment
```
frontend/.env
API_BASE_URL=http://localhost:8080
GOOGLE_MAPS_API_KEY=        # add when needed
```

---

## Local Development

### Start infrastructure
```bash
docker-compose up -d        # starts PostgreSQL + Redis
```

### Run backend
```bash
cd backend
go run cmd/api/main.go
```

### Run frontend
```bash
cd frontend
flutter pub get
flutter run
```

---

## Development Phases
- **Phase 1:** Foundation — DB, migrations, auth (backend) + auth screens (frontend)
- **Phase 2:** Core — restaurants, menu, orders (backend) + home, cart, checkout (frontend)
- **Phase 3:** Real-time — WebSocket tracking (backend) + map screen (frontend)
- **Phase 4:** Polish — push notifications, profile, order history, error handling

## Current Phase
Phase 1 — In Progress
