# Keycloak Demo (Go + SvelteKit)

Sebuah demonstrasi full-stack tentang cara mengintegrasikan autentikasi **Keycloak** dengan backend **Go** dan frontend **SvelteKit**.

## Fitur Utama
- **Frontend**: Aplikasi SvelteKit yang menggunakan `oidc-client-ts` untuk autentikasi OpenID Connect (OIDC).
- **Backend**: REST API Go menggunakan router `chi` dan middleware `coreos/go-oidc/v3` untuk validasi token JWT.
- **Identity Provider**: Keycloak berjalan di dalam Docker, sudah terkonfigurasi dengan realm `demo-realm` (melalui `realm-export.json`).
- **Database**: PostgreSQL sebagai database untuk Keycloak.

## Prasyarat
- Docker dan Docker Compose
- Node.js (v18+ direkomendasikan) dan `pnpm`
- Go (v1.24)

## Cara Menjalankan (Getting Started)

### 1. Jalankan Keycloak dan PostgreSQL
File `docker-compose.yml` yang disediakan akan menjalankan Keycloak dan mengimpor konfigurasi realm yang sudah ada.
```bash
docker-compose up -d
```
Keycloak dapat diakses di `http://localhost:8080`.
- Kredensial Admin Keycloak: `admin` / `admin`
- Realm `demo-realm` akan diimpor secara otomatis saat Keycloak pertama kali dijalankan.

### 2. Jalankan Frontend (SvelteKit)
Pindah ke direktori `frontend` dan mulai *development server*:
```bash
cd frontend
pnpm install
pnpm dev
```
Aplikasi SvelteKit akan berjalan dan dapat diakses di `http://localhost:5173`.

### 3. Jalankan Backend (Go)
Pindah ke direktori `backend` dan jalankan server API:
```bash
cd backend
go mod download
go run cmd/main.go
```
Backend API akan berjalan di `http://localhost:8082`.

## Arsitektur & Alur Kerja
1. **Frontend** menginisiasi proses login OIDC (Authorization Code Flow) ke server Keycloak.
2. Setelah login berhasil, pengguna mendapatkan *Access Token* (JWT).
3. **Frontend** menyertakan token ini pada header `Authorization: Bearer <token>` saat memanggil *protected API* ke backend (misalnya `/api/me`).
4. **Backend** memvalidasi *Access Token* tersebut ke Keycloak (menggunakan *public key* dari endpoint Keycloak).
5. Jika token valid, backend akan meneruskan *request* tersebut dan mengembalikan *response*.
