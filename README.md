# ☕ Pingopi — Modern Cafe Ordering Website & Management System

Website pemesanan menu cafe modern **Pingopi** dengan desain *mobile-first* yang terinspirasi dari antarmuka aplikasi pemesanan kopi premium (warna *Emerald Forest Green*, aksen *Warm Gold*, dan kartu modern yang bersih). Dilengkapi portal pelanggan, portal admin/dapur *real-time*, basis data persisten JSON, serta skema basis data relasional SQL.

---

## 🌟 Fitur Utama

### 1. 🛍️ Akses Pelanggan (`index.html`)
- **Desain Sesuai Inspirasi**: Header hijau melengkung, bar pemilih meja (`Meja #04` atau `Takeaway`), sapaan dinamis waktu, kotak pencarian instan, dan filter *quick pills* (Semua, Paling Laris, Rating 4.8+, Paket Hemat, Cepat Saji).
- **4 Kategori Menu Utama**:
  1. 🍱 **Paketan**: Paket sarapan, paket nongkrong berdua, paket hemat ayam geprek, dll. (lengkap dengan rincian isi paket).
  2. 🍛 **Makanan**: Nasi Goreng Pingopi, Ayam Geprek Sambal Korek, Spaghetti Carbonara, Mie Goreng, Rice Bowl Teriyaki.
  3. 🥤 **Minuman**: Kopi Susu Aren Pingopi, Cappuccino Latte Art, Blue Mountain Single Origin, Dalgona Coffee, Matcha Latte, Es Teh Lemon Sereh.
  4. 🍟 **Snack Ringan**: Kentang Goreng Keju, Dimsum Ayam Udang, Pisang Goreng Karamel, Cireng Crispy, Butter Croissant, Churros Cokelat.
- **Tampilan Fleksibel**: Pilihan mode tampilan **Grid 2 Kolom** atau **List Lebar**, serta menu urutkan (*Sort*: Paling Laris, Rating, Harga).
- **Modal Kustomisasi Menu**: Pemilihan suhu (Dingin / Hangat / Normal), tingkat manis (Normal / Less Sugar / Tanpa Gula), dan catatan khusus dapur.
- **Keranjang Belanja & Drawer Checkout**: Menghitung otomatis subtotal, pemilihan Dine-In vs Bawa Pulang, input nama pemesan & nomor meja.
- **Pembayaran QRIS Interaktif**: Simulasi kode QR QRIS dinamis Pingopi Cafe, nominal pembayaran otomatis, dan hitung mundur waktu.
- **Struk Digital & Pelacakan Status Real-time**: Stepper pelacakan pesanan pelanggan (Diterima ➔ Dibuat di Dapur ➔ Siap Diantar ➔ Selesai).

### 2. 🔐 Akses Admin & Dapur (`admin.html`)
- **Login Aman**: Kredensial bawaan:
  - **Username**: `admin`
  - **Password**: `pingopi123` *(atau cukup masukkan PIN: `1234`)*
- **Ringkasan Metrik Bisnis**: Total omzet pendapatan harian, pesanan yang perlu diproses, pesanan siap saji, dan jumlah menu aktif.
- **Manajemen Pesanan Real-Time (Live Kitchen Board)**:
  - Melihat antrean pesanan baru dari pelanggan.
  - Memperbarui status pesanan dalam satu klik: `[⏳ Proses Dapur]`, `[🛎️ Siap Saji]`, `[✓ Selesai]`, `[Batalkan]`.
  - Filter pesanan berdasarkan status dan pencarian nama/meja.
- **Manajemen Menu Lengkap (CRUD)**:
  - Tambah menu baru dengan foto, kategori, harga, harga diskon, rating, waktu penyajian, dan isi paket.
  - Edit hidangan yang sudah ada.
  - *Toggle* status stok (Tersedia vs Habis).
  - Hapus menu dengan konfirmasi.
- **Laporan & Utilitas Database**:
  - Grafik distribusi menu per kategori.
  - Tombol **Export Data JSON** dan **Unduh Skema SQL**.

### 3. 🗄️ Database & Backend Server
- **REST API Backend (`server.js`)**: Server Node.js murni tanpa dependensi eksternal, menyediakan rute API:
  - `GET /api/menu`, `POST /api/menu`, `PUT /api/menu/:id`, `DELETE /api/menu/:id`
  - `GET /api/orders`, `POST /api/orders`, `PATCH /api/orders/:id`
  - `GET /api/stats`, `POST /api/admin/login`
- **File Database JSON (`data/database.json`)**: Berkas penyimpanan JSON persisten yang otomatis dibaca dan ditulis oleh server.
- **File Skema Relasional SQL (`database.sql`)**: Skema SQL standar yang siap diimpor ke **MySQL**, **PostgreSQL**, **MariaDB**, atau **SQLite** dengan 5 tabel lengkap (`categories`, `menu_items`, `orders`, `order_items`, `admin_users`) dan *seed data*.
- **Client Offline Fallback**: Tetap berjalan mulus dengan penyimpanan `localStorage` jika dibuka tanpa server Node.js.

---

## 📁 Struktur File Proyek

```
pingopi/
├── index.html              # Halaman pengarah otomatis
├── server.js               # Node.js HTTP & REST API Server
├── package.json            # Konfigurasi npm & scripts
├── database.sql            # Skema lengkap SQL untuk MySQL/PostgreSQL/SQLite
├── README.md               # Dokumentasi proyek
│
├── data/
│   └── database.json       # Basis data JSON aktif & persisten
│
└── pingopi/                # Direktori Utama Frontend
    ├── index.html          # Halaman Pelanggan (Desain Mobile-First Coffee App)
    ├── admin.html          # Portal Admin & Dapur Kasir
    ├── tsconfig.json       # Konfigurasi TypeScript Compiler
    │
    ├── css/
    │   ├── style.css       # Stylesheet tampilan pelanggan (Forest Green Cafe)
    │   └── admin.css       # Stylesheet tampilan portal admin & dashboard
    │
    ├── js/
    │   ├── app.js          # Logika interaksi frontend pelanggan
    │   ├── admin.js        # Logika dashboard admin, CRUD, & pembaruan pesanan
    │   ├── menu.js         # Logika menu & keranjang belanja (hasil kompilasi TS)
    │   ├── types.js        # Kompilasi tipe data TypeScript
    │   └── admin.js        # Kompilasi skrip admin
    │
    └── ts/
        ├── types.ts        # Definisi antarmuka TypeScript (MenuItem, Order, Cart)
        ├── menu.ts         # Sumber TypeScript logika menu & keranjang
        └── admin.ts        # Sumber TypeScript logika admin & statistik
```

---

## 🚀 Cara Menjalankan

### Cara 1: Menjalankan Menggunakan Server Node.js (Disarankan)

Pastikan Node.js sudah terinstal di komputer Anda, lalu buka terminal di folder proyek dan jalankan:

```bash
npm start
```
*atau:*
```bash
node server.js
```

Server akan aktif pada port `3000`:
- **Akses Pelanggan**: Buka [http://localhost:3000/](http://localhost:3000/) di browser.
- **Akses Admin / Dapur**: Buka [http://localhost:3000/admin.html](http://localhost:3000/admin.html) di browser.
- **Login Admin**: Username: `admin`, Password: `pingopi123` (atau PIN: `1234`).

### Cara 2: Menjalankan Langsung Tanpa Node.js (File HTML Langsung)

Anda juga dapat membuka berkas `pingopi/index.html` langsung di browser mana pun (Chrome, Edge, Firefox, Safari). Sistem telah dilengkapi *fallback* otomatis menggunakan `localStorage`, sehingga Anda tetap dapat memilih meja, menambah pesanan, mencoba simulasi QRIS, dan mengelola menu di `pingopi/admin.html` secara lokal.

### Cara 3: Kompilasi Ulang TypeScript

Bila Anda mengubah berkas di folder `pingopi/ts/`, Anda dapat mengompilasinya kembali ke folder `pingopi/js/` dengan perintah:

```bash
npm run build
```
*atau:*
```bash
tsc -p pingopi
```

---

## 🗃️ Integrasi Basis Data SQL Produksi

Bila Anda ingin mempublikasikan situs ini ke hosting cPanel, VPS, Supabase, Neon, atau database server MySQL/PostgreSQL lainnya:

1. Buka berkas [database.sql](file:///c:/Users/Boyfonz/Downloads/pingopi/database.sql).
2. Jalankan berkas tersebut melalui phpMyAdmin, DBeaver, TablePlus, atau CLI:
   ```bash
   mysql -u username -p database_pingopi < database.sql
   ```
3. Skema tabel dan seluruh menu bawaan (Paketan, Makanan, Minuman, Snack) akan langsung terisi secara otomatis.
