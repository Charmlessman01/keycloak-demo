package auth

import (
	"context"
	"errors"
	"log"
	"net/http"
	"strings"

	"github.com/coreos/go-oidc/v3/oidc"
)

type OIDCMiddleware struct {
	provider *oidc.Provider
	verifier *oidc.IDTokenVerifier
}

func NewOIDCMiddleware(issuerURL, clientID string) (*OIDCMiddleware, error) {
	ctx := context.Background()
	provider, err := oidc.NewProvider(ctx, issuerURL)
	if err != nil {
		return nil, err
	}

	verifier := provider.Verifier(&oidc.Config{
		ClientID: clientID,
		// Skip client ID check because access tokens in Keycloak might
		// have a different aud or no aud depending on mapper config.
		SkipClientIDCheck: true,
	})

	return &OIDCMiddleware{
		provider: provider,
		verifier: verifier,
	}, nil
}

func (m *OIDCMiddleware) VerifyToken(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		authHeader := r.Header.Get("Authorization")
		if authHeader == "" {
			http.Error(w, "Missing Authorization header", http.StatusUnauthorized)
			return
		}

		parts := strings.Split(authHeader, " ")
		if len(parts) != 2 || strings.ToLower(parts[0]) != "bearer" {
			http.Error(w, "Invalid Authorization header", http.StatusUnauthorized)
			return
		}

		token := parts[1]
		idToken, err := m.verifier.Verify(r.Context(), token)
		if err != nil {
			log.Printf("Token verification failed: %v", err)
			http.Error(w, "Invalid or expired token", http.StatusUnauthorized)
			return
		}

		var claims struct {
			Email             string `json:"email"`
			EmailVerified     bool   `json:"email_verified"`
			Name              string `json:"name"`
			PreferredUsername string `json:"preferred_username"`
			RealmAccess       struct {
				Roles []string `json:"roles"`
			} `json:"realm_access"`
		}
		if err := idToken.Claims(&claims); err != nil {
			http.Error(w, "Failed to parse claims", http.StatusInternalServerError)
			return
		}

		// Store claims in context
		ctx := context.WithValue(r.Context(), "claims", claims)
		next.ServeHTTP(w, r.WithContext(ctx))
	})
}

// GetClaims is a helper to extract claims from context
func GetClaims(ctx context.Context) (any, error) {
	claims := ctx.Value("claims")
	if claims == nil {
		return nil, errors.New("no claims found")
	}
	return claims, nil
}

// RequireRealmRole is a middleware that checks if the user has the specified realm role
func RequireRealmRole(requiredRole string) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			claimsObj, err := GetClaims(r.Context())
			if err != nil {
				http.Error(w, "Unauthorized", http.StatusUnauthorized)
				return
			}

			// We need to assert the exact struct type used in VerifyToken
			claims, ok := claimsObj.(struct {
				Email             string `json:"email"`
				EmailVerified     bool   `json:"email_verified"`
				Name              string `json:"name"`
				PreferredUsername string `json:"preferred_username"`
				RealmAccess       struct {
					Roles []string `json:"roles"`
				} `json:"realm_access"`
			})
			if !ok {
				http.Error(w, "Invalid claims format", http.StatusInternalServerError)
				return
			}

			hasRole := false
			for _, role := range claims.RealmAccess.Roles {
				if role == requiredRole {
					hasRole = true
					break
				}
			}

			if !hasRole {
				http.Error(w, "Forbidden: insufficient permissions", http.StatusForbidden)
				return
			}

			next.ServeHTTP(w, r)
		})
	}
}
