# Use Case — Perpustakaan Digital

## Aktor
- **Admin** — Pengelola perpustakaan (username/password)
- **Peminjam** — Pengunjung/mahasiswa (nomor HP)
- **Sistem** — Aplikasi Flutter + SQLite lokal

---

## Use Case Admin

| Kode | Use Case | Deskripsi |
|------|----------|-----------|
| UC-01 | Melihat Splash Screen | Sistem menampilkan layar selamat datang dengan animasi selama 3 detik, lalu otomatis pindah ke Login. |
| UC-02 | Login Admin | Admin memasukkan username & password, sistem memvalidasi dan mengarahkan ke MainShell. |
| UC-03 | Melihat Dashboard Beranda | Admin melihat 3 stat (Total Buku, Kategori, Dipinjam), daftar permintaan peminjaman yang menunggu, dan menu cepat. |
| UC-04 | Mengonfirmasi Peminjaman | Admin menekan tombol **Setujui** atau **Tolak** pada kartu permintaan pinjam langsung dari Beranda. |
| UC-05 | Melihat Koleksi Buku | Admin melihat daftar buku dalam bentuk carousel unggulan + daftar rak. |
| UC-06 | Mencari Buku | Admin mengetik kata kunci judul/penulis di kolom pencarian; sistem memfilter hasil secara real-time. |
| UC-07 | Menyaring Buku per Kategori | Admin memilih chip kategori untuk menampilkan buku dari kategori tertentu. |
| UC-08 | Menyaring Buku per Status Baca | Admin memilih chip status (Belum Dibaca / Sedang Dibaca / Sudah Dibaca). |
| UC-09 | Menyaring Buku Favorit | Admin menekan ikon hati untuk menampilkan hanya buku favorit. |
| UC-10 | Mengurutkan Buku | Admin membuka bottom sheet urutkan (Tanggal, Judul, Rating, Tahun, Halaman) naik/turun. |
| UC-11 | Menambah Buku Baru | Admin mengisi form (judul, penulis, deskripsi, konten, kategori, status, sampul, tahun, halaman) lalu menyimpan. |
| UC-12 | Mengedit Buku | Admin membuka form edit dari tombol **EDIT** di halaman detail atau menu popup, lalu menyimpan perubahan. |
| UC-13 | Menghapus Buku | Admin menekan tombol **HAPUS**, sistem meminta konfirmasi, lalu menghapus buku. |
| UC-14 | Melihat Detail Buku | Admin melihat cover hero 350px, judul, penulis, chip kategori/status, statistik, deskripsi, status ketersediaan, dan tombol aksi. |
| UC-15 | Membaca Buku (Teks) | Admin menekan tombol **BACA BUKU** untuk membaca konten teks buku. |
| UC-16 | Meminjamkan Buku ke Peminjam | Admin membuka dialog pinjam, memilih peminjam, tanggal pinjam dan jatuh tempo, lalu menyimpan. |
| UC-17 | Mengelola Peminjaman per Buku | Admin melihat riwayat pinjam, status aktif, permintaan pending, dan tombol **Kembalikan** pada layar BookLoanScreen. |
| UC-18 | Mengembalikan Buku | Admin menekan tombol **Kembalikan**, sistem mencatat tanggal kembali dan mengubah status pinjaman. |
| UC-19 | Melihat Daftar Peminjam | Admin melihat semua peminjam terdaftar dengan status disetujui/pending. |
| UC-20 | Mencari Peminjam | Admin mengetik nama/telepon di kolom pencarian untuk memfilter peminjam. |
| UC-21 | Menambah Peminjam Baru | Admin mengisi form nama, telepon, email, alamat lalu menyimpan. |
| UC-22 | Mengedit Peminjam | Admin membuka form edit dari ikon pensil di portal peminjam, lalu menyimpan perubahan. |
| UC-23 | Menghapus Peminjam | Admin menekan ikon hapus, sistem meminta konfirmasi, lalu menghapus peminjam beserta pinjamannya. |
| UC-24 | Menyetujui Peminjam | Admin menekan ikon **check** pada kartu peminjam yang masih pending (disetujui=0 → 1). |
| UC-25 | Menolak Peminjam | Admin menekan ikon **cancel** untuk mengembalikan status peminjam menjadi tidak disetujui. |
| UC-26 | Melihat Portal Peminjam | Admin melihat detail peminjam (nama, telepon, email, alamat), daftar buku yang sedang dipinjam, riwayat, dan dapat meminjamkan buku. |
| UC-27 | Melihat Statistik Grafik | Admin melihat pie chart kategori, bar chart status baca, dan bar chart peminjaman per bulan (fl_chart). |
| UC-28 | Melihat Laporan Peminjaman | Admin melihat seluruh data peminjaman dalam bentuk daftar kartu. |
| UC-29 | Menyaring Laporan per Tanggal | Admin memilih tanggal awal dan akhir untuk memfilter data laporan. |
| UC-30 | Mengexport Laporan CSV | Admin menekan tombol download untuk mengexport data laporan ke file CSV dan membagikannya. |
| UC-31 | Melihat Profil Admin | Admin melihat foto KTM, username, NIM, program studi, logo kampus/prodi, dan info aplikasi. |
| UC-32 | Mengedit Profil Admin | Admin mengubah username, NIM, dan program studi lalu menyimpan. |
| UC-33 | Mengubah Password Admin | Admin mengaktifkan opsi ubah password, memasukkan password saat ini dan password baru, lalu menyimpan. |
| UC-34 | Logout | Admin menekan tombol **LOGOUT**, sistem meminta konfirmasi, lalu kembali ke LoginScreen. |
| UC-35 | Memindai Barcode ISBN | Admin menekan tombol **Scan ISBN Barcode** di form buku, kamera aktif, hasil scan diisi ke form. |

---

## Use Case Peminjam

| Kode | Use Case | Deskripsi |
|------|----------|-----------|
| UC-36 | Registrasi Peminjam Baru | Pengunjung mengisi form nama, nomor telepon, email (opsional), alamat (opsional) lalu mendaftar. Sistem mengecek no. telepon unik. |
| UC-37 | Login Peminjam | Peminjam memasukkan nomor telepon terdaftar, sistem validasi dan mengarahkan ke BorrowerMainShell. |
| UC-38 | Melihat Beranda Peminjam | Peminjam melihat sapaan, statistik (Dipinjam/Dikembalikan/Tersedia), rekomendasi buku trending, dan menu cepat. |
| UC-39 | Melihat Buku Trending | Peminjam melihat daftar buku paling banyak dipinjam dalam bentuk horizontal scroll. |
| UC-40 | Mengajukan Permintaan Pinjam | Peminjam menekan tombol **Pinjam** pada buku, sistem membuat pinjaman status "Menunggu Konfirmasi". Admin harus menyetujui. |
| UC-41 | Melihat Koleksi Buku (Grid) | Peminjam melihat seluruh buku dalam grid 2 kolom dengan cover visual. |
| UC-42 | Mencari Buku (Peminjam) | Peminjam mengetik judul/penulis, sistem mencari dengan debounce 300ms. |
| UC-43 | Melihat Detail Buku (Peminjam) | Peminjam melihat cover hero 480px, judul, penulis, ketersediaan, sinopsis, dan CTA Pinjam/Baca. |
| UC-44 | Membaca Buku (Peminjam yang sudah disetujui) | Peminjam menekan **BACA SEKARANG**, sistem membuka BookReaderScreen dengan konten teks. |
| UC-45 | Menandai Favorit (Peminjam) | Peminjam menekan ikon hati di detail buku untuk toggle favorit. |
| UC-46 | Melihat Buku Saya | Peminjam melihat 3 tab: **Menunggu Konfirmasi**, **Sedang Dipinjam**, **Riwayat**. |
| UC-47 | Membaca Buku dari Buku Saya | Peminjam menekan tombol **Baca** pada kartu pinjaman aktif untuk membaca buku. |
| UC-48 | Mengembalikan Buku (Peminjam) | Peminjam menekan **Kembalikan** pada kartu pinjaman aktif, sistem mengubah status menjadi "Dikembalikan". |
| UC-49 | Melihat Profil Peminjam | Peminjam melihat halaman profil yang sama dengan admin (informasi akun, logo, logout). |
| UC-50 | Logout Peminjam | Peminjam menekan **Logout** di drawer atau profil, sistem meminta konfirmasi, lalu kembali ke LoginScreen. |

---

## Catatan

- Semua data disimpan di SQLite lokal (offline, tanpa backend).
- Database diinisialisasi dengan 15 buku statis dan 1 admin (`admin`/`admin`).
- Sistem memiliki dua role: **Admin** (CRUD penuh) dan **Peminjam** (read-only + request pinjam).
- Alur pinjam: Peminjam request → Admin setujui → Peminjam baca → Peminjam/Admin kembalikan.
