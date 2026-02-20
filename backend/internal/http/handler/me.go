package handler

import (
	"encoding/json"
	"net/http"

	"github.com/bayuhidayatullah/keycloak-demo-go/backend/internal/auth"
)

func Me(w http.ResponseWriter, r *http.Request) {
	claims, err := auth.GetClaims(r.Context())
	if err != nil {
		http.Error(w, "Unauthorized", http.StatusUnauthorized)
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(map[string]any{
		"message": "Successfully authenticated via Keycloak!",
		"user":    claims,
	})
}
