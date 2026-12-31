# ARCHITECTURE: KosFinder

Acuan: [docs/PRD.md](PRD.md) dan [AGENTS.md](../AGENTS.md). Dokumen ini merancang arsitektur paling sederhana yang memenuhi PRD tanpa menambah fitur di luar scope.

## 1. Komponen Aplikasi (Screen → Provider → Repository → Supabase)
| Komponen | Lokasi | Tugas | Story |
| --- | --- | --- | --- |
| **Config & Util** | `lib/core/config/env.dart`, `lib/core/utils/format.dart`, `lib/core/errors/app_exception.dart` | Baca `--dart-define`, format Rupiah (`int`) & WITA, normalisasi WA (`628...`), bungkus error ramah | N02, N04, US02 |
| **Models** | `lib/data/models/` (`kos.dart`, `kos_filter.dart`, `kamar.dart`) | Struktur data immutable + `fromJson` dengan harga bertipe `int` | US01–US04, US06, US08 |
| **Repositories** | `lib/data/repositories/` (`kos_repository.dart`, `auth_repository.dart`) | `abstract class` + implementasi Supabase (query, RPC/view, mapping error Postgres/Auth ke `AppException`) | US01–US06 |
| **Providers** | `lib/providers/` (`kos_list_provider.dart`, `kos_detail_provider.dart`, `auth_provider.dart`, `my_kos_provider.dart`) | State UI (`loading`, `data`, `empty`, `error`), paginasi 20 item, debounce cari, validasi form | US01–US06, N03, N05 |
| **Screens & Widgets** | `lib/screens/` dan `lib/widgets/state_views.dart` | Tampilan berbahasa Indonesia, tombol *Coba lagi*, nonaktifkan tombol saat simpan | US01–US07, N03, N04 |

## 2. Daftar Layar dan Alur Navigasi
Navigasi memakai `Navigator` bawaan Flutter dari `lib/app.dart`:
- **Publik (tanpa login):**
  - `DaftarKosScreen` (Beranda: daftar kos, cari, tombol Filter, menu *Masuk* / *Kos Saya*, menu *About*) → `FilterSheet` (bottom sheet filter harga maks, tipe, fasilitas OR) → `DetailKosScreen` (detail kos + tombol *Hubungi via WhatsApp*)
  - `AboutScreen` (menampilkan `2415051117 - nova`)
- **Autentikasi & Pemilik (wajib login):**
  - `LoginScreen` ↔ `RegisterScreen` / `ForgotPasswordScreen` (kirim email reset password)
  - `KosSayaScreen` (daftar kos milik sendiri termasuk nonaktif) → `FormKosScreen` (tambah/ubah/sembunyikan/hapus kos)
  - *Tahap Lanjutan (US08):* `KelolaKamarScreen`, `PenghuniScreen`, `TagihanScreen`, `PembayaranScreen`, `PengeluaranScreen`, `LaporanScreen` diakses dari detail kos milik sendiri di `KosSayaScreen`.

## 3. Rencana Database & Aturan Akses (Supabase Postgres + RLS)
Semua nominal harga/uang bertipe `integer` (Rupiah bulat).

| Tabel / View | Kolom Utama | Relasi | Aturan Akses (RLS) | Story |
| --- | --- | --- | --- | --- |
| `profiles` | `id` (PK), `nama_lengkap`, `no_whatsapp`, `created_at` | `id` → `auth.users(id)` (cascade) | **SELECT/UPDATE:** hanya pemilik (`auth.uid() = id`). **INSERT:** via trigger saat daftar atau `auth.uid() = id` | US05 |
| `kos` | `id` (PK), `pemilik_id`, `nama`, `alamat`, `area`, `tipe`, `harga_dasar` (`int`), `fasilitas` (`text[]`), `deskripsi`, `aktif`, `created_at`, `updated_at` | `pemilik_id` → `profiles(id)` (cascade) | **SELECT:** `aktif = true` atau `auth.uid() = pemilik_id`. **INSERT/UPDATE/DELETE:** hanya `auth.uid() = pemilik_id` | US01–US04, US06 |
| `kamar` | `id` (PK), `kos_id`, `nomor`, `harga` (`int` nullable), `status` (`tersedia`/`terisi`/`perawatan`) | `kos_id` → `kos(id)` (cascade), `unique(kos_id, nomor)` | **SELECT:** publik jika kos `aktif = true`, atau pemilik kos. **INSERT/UPDATE/DELETE:** hanya pemilik kos | US01, US08 |
| `v_kos_publik` (View) | Kolom `kos` + `nama_pemilik`, `no_whatsapp`, `jumlah_kamar`, `kamar_tersedia` | Join `kos`, `profiles`, `kamar` | Hanya menampilkan kos `aktif = true` yang punya `jumlah_kamar > 0` | US01, US02, N06 |
| *Tahap Lanjutan (`002_...`)* | `penghuni`, `tagihan`, `pembayaran`, `pengeluaran` | Berantai ke `kos(id)` (`ON DELETE CASCADE`) | **Semua aksi:** hanya pemilik kos terkait (`auth.uid() = pemilik_id`); tamu & pemilik lain ditolak | US08, N06 |

## 4. Konfigurasi & Keamanan
- `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dibaca lewat `String.fromEnvironment` di `lib/core/config/env.dart` (N02).
- Jika salah satu kosong saat startup, aplikasi menampilkan layar *"Konfigurasi belum diisi"*.
- Contoh perintah run/build di `README.md` hanya memakai nilai palsu. File `.env` dan `.env.json` diabaikan di `.gitignore`. `service_role` key tidak pernah dipakai di aplikasi.

## 5. Cara Rilis (APK & GitHub Release)
1. Pastikan `flutter analyze` bersih dan `flutter test` lulus.
2. Build APK rilis dengan parameter define:
   `flutter build apk --release --dart-define=SUPABASE_URL=<URL> --dart-define=SUPABASE_ANON_KEY=<KEY>`
3. Buat tag versi (misal `v0.1.0`), push tag ke GitHub, lalu unggah `build/app/outputs/flutter-apk/app-release.apk` ke **GitHub Releases**.

## 6. Package yang Dibutuhkan
| Package | Alasan | Story |
| --- | --- | --- |
| `provider` | State management sederhana sesuai konvensi `Screen → Provider → Repository` | US01–US08 |
| `supabase_flutter` | Klien resmi Supabase untuk Auth (termasuk reset password) dan Postgres/RLS | US01–US08, N01 |
| `url_launcher` | Membuka WhatsApp dengan nomor pemilik dan pesan awal nama kos | US02-AC3 |
| `intl` | Format angka Rupiah dan tanggal berbahasa Indonesia zona WITA | N04 |
