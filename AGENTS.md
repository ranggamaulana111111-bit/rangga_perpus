# AGENTS.md

Flutter app — Perpustakaan Digital (digital library catalog).

## Commands

- `flutter run` — launch on connected device/emulator
- `flutter analyze` — static analysis
- `flutter test test/widget_test.dart` — run widget tests (splash screen)
- `flutter pub get` — install dependencies
- `flutter build apk --debug` — build debug APK
- `flutter build apk --release` — build release APK

## Database

- SQLite via `sqflite` package
- `lib/database/database_helper.dart` — singleton with auto-init (v9)
- First run seeds 15 static books + 1 admin user (`admin` / `admin`, NIM `25343434734`)
- Tables: `users` (credentials), `books` (full CRUD), `borrowers` (with `disetujui`), `loans`
- `borrowers` table column `disetujui INTEGER NOT NULL DEFAULT 0` — admin must approve → 1
- Bump version to force recreate: change `version: N` in `_initDatabase`
- `db_init_stub.dart` — `sqflite_common_ffi` init for Windows/Linux/MacOS desktop

## Login

- Username: `admin`
- Password: `admin`
- Validasi input tidak boleh kosong, snackbar sukses/gagal
- Dual-mode: Admin (username+password) → MainShell | Peminjam (nomor HP) → BorrowerMainShell

## Role Architecture

- **Admin** (MainShell): 3 tabs + AppDrawer — full CRUD buku, kelola peminjam, konfirmasi peminjaman, grafik, laporan
- **Peminjam** (BorrowerMainShell): 4 tabs + simplified drawer — READ-ONLY katalog, request pinjam, my books, profil
- `user_role.dart` — `UserRole` enum (admin/borrower)
- `BookDetailScreen` (admin) vs `BorrowerBookDetailScreen` (borrower) — terpisah total, tidak ada cross-contamination
- **Borrower approval**: new borrower → `disetujui = 0` → admin approves via BorrowerListScreen (check icon) → `disetujui = 1` → borrower can borrow/read
- **Pending loan requests**: langsung di Beranda admin (home_screen.dart) — tombol Setujui/Tolak tanpa navigasi tambahan

## Structure

```
lib/
├── main.dart                            # Entrypoint → SplashScreen
├── database/
│   ├── database_helper.dart             # SQLite CRUD + seed (v9)
│   ├── db_init.dart                     # Conditional export (ffi/ffi-web)
│   ├── db_init_stub.dart                # sqflite_common_ffi desktop init
│   └── db_init_web.dart                 # sqflite_common_ffi_web init
├── models/
│   ├── book.dart                        # Book model with status, createdAt
│   ├── user.dart                        # User model
│   ├── borrower.dart                    # Borrower model with disetujui flag
│   ├── loan.dart                        # Loan model with status lifecycle
│   └── user_role.dart                   # 🆕 UserRole enum (admin/borrower)
├── data/books.dart                      # Static seed data (15 books with full content)
├── theme/
│   ├── app_colors.dart                  # Color tokens + legacy compat (bgDark #0B1124)
│   ├── app_theme.dart                   # ThemeData: Space Grotesk, cyber-slate palette
│   ├── app_sizes.dart                   # Spacing/radius/icon/button constants
│   └── app_curves.dart                  # premiumSpring, glassFade, duration constants
├── screens/
│   │── ADMIN FLOW (MainShell):
│   ├── splash_screen.dart               # 3 detik → LoginScreen, PulsingIcon
│   ├── login_screen.dart                # Dual-mode login (admin/peminjam)
│   ├── main_shell.dart                  # Admin: 4 tabs + AppDrawer
│   ├── home_screen.dart                 # Admin: dashboard stats + pending loans (setujui/tolak) + quick menu
│   ├── book_list_screen.dart            # Admin: Sliver arch, FeaturedCarousel, FAB
│   ├── book_detail_screen.dart          # Admin: 350px Hero, CRUD inline, loan mgmt
│   ├── book_form_screen.dart            # Admin: CRUD form (TextField, Dropdown, dll)
│   ├── book_loan_screen.dart            # Admin: loan management per-book
│   ├── confirm_loans_screen.dart        # Admin: approve/reject pending loans
│   ├── borrower_list_screen.dart        # Admin: manage borrowers
│   ├── borrower_portal_screen.dart      # Admin: view borrower details + loans
│   ├── borrower_form_screen.dart        # Admin: add/edit borrower
│   ├── stats_screen.dart                # Admin: fl_chart graphs
│   ├── report_screen.dart               # Admin: CSV export with filters
│   ├── profile_screen.dart              # Shared: profile with logout
│   ├── profile_form_screen.dart         # Admin: edit profile
│   │── BORROWER FLOW (BorrowerMainShell):
│   ├── borrower_main_shell.dart         # 4 tabs + simplified drawer
│   ├── borrower_home_screen.dart        # Dashboard with stats, trending, PremiumBookCover
│   ├── borrower_book_list_screen.dart   # 🆕 Visual grid library with cover images
│   ├── borrower_book_detail_screen.dart # 🆕 Immersive hero cover + Pinjam/Baca CTA
│   ├── my_books_screen.dart             # Personal loans (pending/dipinjam/riwayat)
│   ├── borrower_register_screen.dart    # Self-registration form
│   │── SHARED:
│   ├── book_reader_screen.dart          # Text-based reading view
│   ├── pdf_reader_screen.dart           # PDF viewer (native only)
│   └── barcode_scanner_screen.dart      # ISBN scan via mobile_scanner
├── widgets/
│   ├── app_drawer.dart                  # Admin drawer: Beranda, Koleksi, Tambah, dll
│   ├── ambient_background.dart          # CustomPainter: 4 auroral glows + 28 particles
│   ├── hover_widget.dart                # scale + glow on tap/hover
│   ├── animated_icon.dart               # AnimatedNavIcon, PulsingIcon
│   ├── glass_container.dart             # BackdropFilter blur + GlassCard
│   ├── glass_text_field.dart            # Reusable glass-styled input
│   ├── premium_chip.dart                # 5-style pill chip + status mapping
│   ├── premium_book_cover.dart          # 3D tilt, spine shadow, Hero, sheen
│   ├── borrower_book_card.dart          # 🆕 Visual card for borrower grid
│   ├── featured_carousel.dart           # Parallax PageView (admin)
│   ├── floating_shelf_card.dart         # Glassmorphic list card (admin)
│   ├── section_header.dart              # Accent bar + title + action
│   ├── stat_display.dart                # icon → value → label
│   ├── page_transition.dart             # premiumPush / premiumReplace
│   ├── holographic_sheen.dart           # ShaderMask metallic streak
│   ├── isometric_tilt.dart              # Transform.matrix 3D
│   ├── telemetry_stats.dart             # Micro-data dashboard
│   ├── glow_progress_bar.dart           # CustomPainter 2px + glow
│   └── premium_badge.dart               # Metallic teal pill badge
```

## Color System

| Token | Hex | Usage |
|-------|-----|-------|
| `bgDark` | `#0B1124` | Base canvas (dark blue navy) |
| `bgMid` | `#111A32` | Mid-layer depth |
| `bgSurface` | `#1A2442` | Surface/cards |
| `bgSurfaceLight` | `#222E52` | Elevated surfaces |
| `bgObsidian` | `#141E38` | Obsidian accent |
| `textPrimary` | `#F8FAFC` | Primary text (Crisp Silver-White) |
| `textSecondary` | `#94A3B8` | Secondary text (Muted Steel) |
| `textMuted` | `#64748B` | Muted text |
| `teal` (secondary) | `#00F5D4` | Electric Cyber Teal — active/premium indicators (≤10%) |
| `cyan` (tertiary) | `#48CAE4` | Laser Cyan — focus rings, glows, progress |
| `error` | `#EF4444` | Errors |
| `success` | `#22C55E` | Success |
| `warning` | `#F59E0B` | Warnings |
| `glassBg` | `0x14F8FAFC` | Glass base |
| `glassBorder` | `0x1FE2E8F0` | Glass 1px border (platinum) |

Also in cs (ColorScheme): `primary` = textPrimary, `secondary` = teal, `tertiary` = cyan.

## Screens

| Halaman | Navigasi | Fitur |
|---------|----------|-------|
| Splash | → Login | Timer 3 detik, PulsingIcon |
| Login | → MainShell | Glass inputs, HoverWidget, snackbar, dual-mode admin/peminjam |
| Beranda | Tab 0 | Asym header, GlassCard stats, pending loan cards (Setujui/Tolak), HoverWidget menu, PulsingIcon |
| Koleksi | Tab 1 | Sliver arch, FeaturedCarousel, FloatingShelfCard, capsule search, 24px padding |
| Profil | Tab 2 | Asym header, KTM foto (210px height), glass info cards, logout |
| Detail | Push | 480px Hero cover, PremiumChip, GlassContainer sections, gradient BACA button, inline EDIT/HAPUS (admin), Pinjam/Baca CTA (borrower) |
| Tambah/Edit | Push | Form: Textfield, Dropdown, DatePicker, RadioButton |
| Grafik | Push | Back arrow, fl_chart (pie/bar), GlassContainer charts |
| Laporan | Push | Back arrow, CSV export, date filter, GlassContainer cards |

## Layout Conventions

- Global horizontal padding: **24px**
- Vertical spacing: **32px** between major sections, **16px** within, **8px** micro-related
- `CustomScrollView` + slivers for synchronized scrolling
- Transparent Scaffold on tab screens (AmbientBackground shows through)
- `AppColors.bgDark` on pushed screens (lost ambient bg)
- `RepaintBoundary` isolating AmbientBackground for performance

## Widget System

- **AmbientBackground**: `CustomPainter` — 4 auroral glows (teal/cyan/violet/sky-blue at alpha 10-14) + 28 data particles on `AppColors.bgDark` base, 12s loop
- **HoverWidget**: Wraps any widget with `premiumSpring` scale + glow on tap/hover
- **GlassContainer/GlassCard**: `BackdropFilter` + `ImageFilter.blur` with 1px `glassBorder`
- **PremiumChip**: 5 styles (neutral/cyan/gold/error/green); `statusToChipStyle()` maps reading status
- **PremiumBookCover**: Unified 3D cover renderer — `Transform.matrix` tilt, realistic spine shadow, tap compression (0.97x), `HolographicSheen` on premium books, Hero tag
- **FeaturedCarousel**: `PageView` with 0.8 viewportFraction, parallax offset, `PremiumBookCover`, `PremiumBadge`, telemetry overlay
- **FloatingShelfCard**: Horizontal glassmorphic card with `PremiumBookCover` thumbnail, `GlowProgressBar`, `TelemetryRow`

## Assets

- `assets/images/logo_kampus.png`
- `assets/images/logo_prodi.png`
- `assets/images/foto_ktm.png`
- Ganti dengan file asli untuk produksi

## Conventions

- Material 3, dark theme, `ColorScheme.dark(...)` with hand-picked colors (not `fromSeed`)
- Typography: Space Grotesk (geometric sans-serif) via `google_fonts`
- Border radius: uniform **6px** (`AppSizes.radiusMd`) on all cards/inputs
- All styling references `Theme.of(context).colorScheme`; no hardcoded colors in widgets
- `const` constructors everywhere; `RepaintBoundary` on animated renders
- Motion: `Cubic(0.16, 1.0, 0.3, 1.0)` for transitions, `premiumSpring` for micro-interactions
- Gold (#D4AF37) fully removed; `PremiumChipStyle.gold` maps to teal (`#00F5D4`)
- SQLite local — no backend
