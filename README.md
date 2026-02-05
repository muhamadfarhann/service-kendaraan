# Service Kendaraan API

Aplikasi manajemen servis kendaraan menggunakan Golang, Gin, Gorm, dan PostgreSQL.

## Fitur
- Autentikasi JWT (Register/Login menggunakan nomor HP dan Password)
- Role User: Pelanggan, Mekanik, Admin
- Manajemen Kendaraan (Pelanggan)
- Booking Jadwal Servis (Pelanggan)
- Tracking Status Servis Real-time (Pelanggan)
- Riwayat Servis & Detail (Pelanggan)
- Ulasan & Rating (Pelanggan)

## Cara Menjalankan

1.  **Persiapan Database:**
    - Pastikan PostgreSQL berjalan di localhost:5432.
    - Buat database bernama `service-kendaraan`.
    - Sesuaikan konfigurasi di file `.env`.

2.  **Install Dependencies:**
    ```bash
    go mod tidy
    ```

3.  **Run Migrations & Seeders:**
    ```bash
    go run seeds/seeder.go
    ```
    *Seeder akan membuat user default:*
    - Admin: `08111111111` / `password123`
    - Mekanik: `08222222222` / `password123`
    - Pelanggan: `08333333333` / `password123`

4.  **Jalankan Server:**
    ```bash
    go run cmd/api/main.go
    ```
    API akan berjalan di `http://localhost:8080`.

## API Endpoints (Pelanggan)

### Auth
- `POST /auth/register` - Daftar akun baru
- `POST /auth/login` - Login untuk mendapatkan token JWT

### Kendaraan (Membutuhkan Token)
- `POST /pelanggan/vehicles/` - Tambah kendaraan
- `GET /pelanggan/vehicles/` - Lihat daftar kendaraan
- `PUT /pelanggan/vehicles/:id` - Update data kendaraan
- `DELETE /pelanggan/vehicles/:id` - Hapus data kendaraan

### Booking (Membutuhkan Token)
- `POST /pelanggan/bookings/` - Buat jadwal servis
- `GET /pelanggan/bookings/` - Lihat daftar booking
- `GET /pelanggan/bookings/:id` - Lihat detail booking & status

### Servis & Riwayat (Membutuhkan Token)
- `GET /pelanggan/services/history` - Lihat riwayat servis
- `GET /pelanggan/services/:booking_id` - Lihat detail pengerjaan, suku cadang, dan foto

### Ulasan (Membutuhkan Token)
- `POST /pelanggan/reviews/` - Berikan rating dan ulasan setelah servis selesai
