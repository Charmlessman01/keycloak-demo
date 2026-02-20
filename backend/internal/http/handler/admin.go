package handler

import (
	"encoding/json"
	"net/http"

	"github.com/bayuhidayatullah/keycloak-demo-go/backend/internal/auth"
)

func AdminOnly(w http.ResponseWriter, r *http.Request) {
	claimsObj, err := auth.GetClaims(r.Context())
	if err != nil {
		http.Error(w, "Unauthorized", http.StatusUnauthorized)
		return
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(map[string]interface{}{
		"message": "Welcome to the Admin Panel. This endpoint is secured with RBAC.",
		"claims":  claimsObj,
	})
}
