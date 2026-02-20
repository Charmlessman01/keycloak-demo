package main

import (
	"log"
	"net/http"

	"github.com/bayuhidayatullah/keycloak-demo-go/backend/internal/auth"
	"github.com/bayuhidayatullah/keycloak-demo-go/backend/internal/http/handler"
	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"
	"github.com/go-chi/cors"
)

func main() {
	// Initialize OIDC Auth middleware
	authMiddleware, err := auth.NewOIDCMiddleware(
		"http://localhost:8080/realms/demo-realm",
		"svelte-app",
	)
	if err != nil {
		log.Fatalf("Failed to initialize OIDC middleware: %v", err)
	}

	r := chi.NewRouter()

	// Middleware
	r.Use(middleware.Logger)
	r.Use(middleware.Recoverer)
	r.Use(cors.Handler(cors.Options{
		AllowedOrigins:   []string{"http://localhost:5173", "http://127.0.0.1:5173"},
		AllowedMethods:   []string{"GET", "POST", "PUT", "DELETE", "OPTIONS"},
		AllowedHeaders:   []string{"Accept", "Authorization", "Content-Type", "X-CSRF-Token"},
		ExposedHeaders:   []string{"Link"},
		AllowCredentials: true,
		MaxAge:           300,
	}))

	// Public routes
	r.Get("/health", func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		w.Write([]byte("OK"))
	})

	// Protected routes (require valid token)
	r.Group(func(r chi.Router) {
		r.Use(authMiddleware.VerifyToken)
		r.Get("/api/me", handler.Me)

		// Admin-only routes
		r.Group(func(r chi.Router) {
			r.Use(auth.RequireRealmRole("admin"))
			r.Get("/api/admin", handler.AdminOnly)
		})
	})

	log.Println("Server listening on :8082")
	if err := http.ListenAndServe(":8082", r); err != nil {
		log.Fatalf("Server failed: %v", err)
	}
}
