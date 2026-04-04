.PHONY: up down backend-run backend-test frontend-run frontend-test frontend-run-staging frontend-run-prod

## Infrastructure
up:
	docker compose up -d

down:
	docker compose down

## Backend
backend-run:
	cd backend && go run cmd/api/main.go

backend-test:
	cd backend && go test -v -race ./...

backend-build:
	cd backend && go build -o bin/server ./cmd/api

backend-lint:
	cd backend && golangci-lint run ./...

## Frontend
frontend-run:
	cd frontend && flutter run --dart-define-from-file=env/dev.json

frontend-run-staging:
	cd frontend && flutter run --dart-define-from-file=env/staging.json

frontend-run-prod:
	cd frontend && flutter run --dart-define-from-file=env/prod.json

frontend-test:
	cd frontend && flutter test --coverage

frontend-build-android:
	cd frontend && flutter build apk --dart-define-from-file=env/prod.json

frontend-build-ios:
	cd frontend && flutter build ipa --dart-define-from-file=env/prod.json

## All
test: backend-test frontend-test
