# Perpustakaan Digital 📚

Aplikasi perpustakaan digital berbasis Flutter dengan SQLite lokal. Mendukung dua role: **Admin** (CRUD penuh) dan **Peminjam** (katalog + request pinjam).

## Fitur

### Role Admin
- Dashboard dengan statistik (total buku, kategori, buku dipinjam)
- CRUD buku (tambah, edit, hapus, detail)
- Pencarian, filter kategori/status, sortir, favorit
- Carousel buku unggulan + daftar rak
- Manajemen peminjaman (setujui/tolak, kembalikan)
- Manajemen peminjam (tambah, edit, setujui, hapus)
- Portal peminjam (detail + pinjaman aktif/riwayat)
- Statistik grafik (pie chart kategori, bar chart status/bulan)
- Laporan peminjaman (filter tanggal, export CSV)
- Scan barcode ISBN
- Profil (edit, ubah password)

### Role Peminjam
- Registrasi & login via nomor telepon
- Beranda (statistik, trending, menu cepat)
- Katalog buku tampilan grid visual
- Detail buku (cover hero, sinopsis, ketersediaan)
- Request peminjaman (menunggu konfirmasi admin)
- Baca buku teks setelah disetujui
- Manajemen pinjaman pribadi (pending/dipinjam/riwayat)
- Favorit buku
- Profil & logout

## Tech Stack

- **Framework:** Flutter (Material 3)
- **Database:** SQLite via `sqflite` (offline, tanpa backend)
- **State Management:** StatefulWidget + inherited
- **Typography:** Space Grotesk (`google_fonts`)
- **Charts:** `fl_chart`
- **PDF:** `syncfusion_flutter_pdfviewer`
- **Barcode:** `mobile_scanner`
- **Theme:** Dark cyber-slate palette (bgDark #0B1124, teal #00F5D4, cyan #48CAE4)

## Login

| Role | Kredensial |
|------|-----------|
| Admin | `admin` / `admin` |
| Peminjam | Nomor HP terdaftar |

Database diinisialisasi dengan 15 buku statis & 1 admin default.

## Screenshots (Fitur Utama)

| Halaman | Deskripsi |
|---------|-----------|
| Splash | Animasi 3 detik → Login |
| Login | Dual-mode (admin username/password, peminjam nomor HP) |
| Beranda (Admin) | Statistik + pending loan cards + menu cepat |
| Koleksi (Admin) | Carousel unggulan + daftar rak + search/filter/sort |
| Detail Buku | Cover hero, info, status, CTA |
| Grafik (Admin) | Pie & bar charts (`fl_chart`) |
| Laporan (Admin) | Data peminjaman + filter tanggal + export CSV |
| Beranda (Peminjam) | Statistik + trending + menu cepat |
| Katalog (Peminjam) | Grid 2 kolom visual |
| Buku Saya | Tab pending/dipinjam/riwayat |

## Perintah

```bash
flutter run              # Jalankan di device/emulator
flutter analyze          # Static analysis
flutter test             # Widget tests
flutter pub get          # Install dependencies
flutter build apk        # Build APK (debug/release)
```

## Struktur Proyek

```
lib/
├── main.dart
├── database/            # SQLite helper, init (desktop/web)
├── models/              # Book, User, Borrower, Loan, UserRole
├── data/                # Seed data (15 buku)
├── theme/               # Colors, theme, sizes, curves
├── screens/             # Semua halaman (admin, peminjam, shared)
├── widgets/             # Komponen reusable
└── assets/              # Gambar logo & KTM
```

## Catatan

- Aplikasi **offline-first** — semua data di SQLite lokal
- Database diinisialisasi di `database_helper.dart` (v9)
- Ganti gambar di `assets/images/` dengan file asli untuk produksi
