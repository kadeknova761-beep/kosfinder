# ARCHITECTURE: KosFinder

Versi: 0.1 (draf untuk review SE) · Acuan: `docs/PRD.md` · Prinsip: solusi paling sederhana yang memenuhi PRD.

## 1. Gambaran

```
Screen  ->  Provider  ->  Repository (abstract)  ->  Supabase (Postgres + Auth + RLS)
(tampilan)  (state)       (akses data)               (aturan akses dan aturan uang)
```

- **Screen**: hanya tampilan dan input. Tidak memanggil Supabase.
- **Provider** (`ChangeNotifier`): menyimpan state (loading, data, kosong, gagal) dan memanggil repository.
- **Repository**: `abstract class` + implementasi Supabase. Menerjemahkan error teknis menjadi `AppException` berpesan Indonesia. Fake manual dipakai pada unit test Provider.
- **Supabase**: satu-satunya sumber kebenaran. Hak akses dan aturan keuangan ditegakkan di sini (N03, N08).

## 2. Struktur folder

```
lib/
  main.dart                  inisialisasi Supabase dan Provider
  app.dart                   MaterialApp, tema, tabel rute
  core/
    config/env.dart          baca --dart-define
    errors/app_exception.dart
    utils/format.dart        Rupiah, tanggal, hari ini WITA, normalisasi WhatsApp
    utils/validators.dart
  data/
    models/                  kos, kamar, penghuni, tagihan, pembayaran, pengeluaran, profil, laporan, kos_filter
    repositories/            satu abstract + satu impl Supabase per area
  providers/                 satu Provider per kebutuhan layar
  screens/                   publik/, auth/, pemilik/
  widgets/                   state_views.dart (loading, kosong, gagal), rupiah_field.dart, dll
test/                        cermin struktur lib/, nama test memuat ID AC
supabase/migrations/         001_init.sql ... 004_pengeluaran_laporan.sql
docs/                        PRD, ARCHITECTURE, TASKS, test-plan, input/
```

## 3. Komponen utama

| Komponen | Tugas | Story |
| --- | --- | --- |
| `KosRepository` | Daftar (paginasi 20), detail, cari dan filter, tambah, ubah, hapus, daftar milik sendiri | US01 sampai US04, US06 sampai US08 |
| `AuthRepository` | Daftar (nama dan WhatsApp dikirim sebagai metadata), masuk, keluar, sesi | US05 |
| `KamarRepository` | CRUD kamar per kos | US09 |
| `PenghuniRepository` | Tambah, daftar, tandai keluar | US10 |
| `TagihanRepository` | Daftar per kos dan bulan, buat massal (RPC), hapus | US11 |
| `PembayaranRepository` | Catat dan hapus pembayaran | US12 |
| `PengeluaranRepository` | CRUD pengeluaran, daftar per bulan dan kos | US13 |
| `LaporanRepository` | Ringkasan bulanan (RPC) | US14 |
| `AuthProvider` | Status sesi, guard menu pemilik | US05 |
| `KosListProvider` | Daftar, halaman berikutnya, filter, kata kunci (debounce 400 ms) | US01, US03, US04 |
| `format.dart` | `Rp2.000.000`, tanggal Indonesia, hari ini WITA, 08xx menjadi 628xx | N05, N09, US02-AC4 |
| `state_views.dart` | Tampilan seragam untuk loading, kosong, gagal + Coba lagi | N04 |

## 4. Layar dan navigasi

| Layar | Akses | Story |
| --- | --- | --- |
| Daftar Kos (beranda), Filter (bottom sheet) | Publik | US01, US03, US04 |
| Detail Kos | Publik | US02 |
| About | Publik | US15 |
| Masuk, Daftar | Publik | US05 |
| Kos Saya | Login | US06 sampai US08 |
| Form Kos (tambah dan ubah) | Login | US06, US07 |
| Kelola Kamar | Login | US09 |
| Penghuni, Form Penghuni | Login | US10 |
| Tagihan, Detail Tagihan, Form Pembayaran | Login | US11, US12 |
| Pengeluaran, Form Pengeluaran | Login | US13 |
| Laporan | Login | US14 |

```
Beranda (Daftar Kos) -> Detail Kos -> WhatsApp
   |-> Filter / Cari
   |-> Masuk / Daftar -> Kos Saya -> Form Kos
                                  |-> Kelola Kamar
                                  |-> Penghuni -> Form Penghuni
                                  |-> Tagihan -> Detail Tagihan -> Form Pembayaran
                                  |-> Pengeluaran -> Form Pengeluaran
                                  |-> Laporan
   |-> About
```

Navigasi memakai `Navigator` dan rute bernama bawaan Flutter. Menu pemilik disembunyikan untuk tamu **dan** setiap layar pemilik mengecek sesi (US05-AC5). Keamanan sebenarnya tetap di RLS.

## 5. Rencana database

Semua tabel di schema `public`, RLS aktif (N01). Uang bertipe `bigint` Rupiah bulat (N08).

**Prinsip pemilik konsisten.** Setiap tabel anak menyimpan `owner_id` dan memakai **foreign key komposit** `(kos_id, owner_id) -> kos(id, owner_id)`. Baris anak tidak mungkin menunjuk kos milik orang lain, walaupun policy salah tulis.

### Tabel

**`profiles`**: `id` uuid PK (FK `auth.users`, on delete cascade), `nama` text wajib, `whatsapp` text wajib (format `62...`, check regex), `created_at`.

**`kos`**: `id` uuid PK, `owner_id` uuid wajib default `auth.uid()` (FK `profiles`), `nama`, `alamat`, `area` text wajib, `tipe` text check (`putra`, `putri`, `campur`), `harga_per_bulan` **bigint** check > 0, `fasilitas` text[] default `{}`, `deskripsi` text, `aktif` boolean default true, `created_at`, `updated_at`. Unique `(id, owner_id)`.

**`kamar`**: `id`, `owner_id`, `kos_id`, `nomor` text, `harga_per_bulan` bigint null (null = ikut kos), `status` check (`tersedia`, `terisi`, `perawatan`) default `tersedia`. Unique `(kos_id, nomor)`. FK komposit ke `kos`, on delete **cascade**. Unique `(id, kos_id)`.

**`penghuni`** (002): `id`, `owner_id`, `kos_id`, `kamar_id`, `nama`, `no_hp` null, `tanggal_masuk`, `tanggal_keluar` null, `deposit` bigint default 0 check >= 0, `status` (`aktif`, `keluar`), `catatan`. Check: status `aktif` berarti `tanggal_keluar` kosong. Status `keluar` berarti `tanggal_keluar` terisi dan tidak lebih awal dari `tanggal_masuk`. **Partial unique index** `(kamar_id) where status = 'aktif'` (satu penghuni aktif per kamar). FK komposit ke `kos` dan `(kamar_id, kos_id)` ke `kamar`. FK ke kamar **restrict**.

**`tagihan`** (003): `id`, `owner_id`, `kos_id`, `penghuni_id` (FK **restrict**), `periode` date (selalu tanggal 1, check), `jumlah` bigint > 0, `jatuh_tempo` date >= `periode`, `keterangan`. Unique `(penghuni_id, periode)` mencegah tagihan ganda.

**`pembayaran`** (003): `id`, `owner_id`, `tagihan_id` (FK **restrict**), `jumlah` bigint > 0, `tanggal` date, `metode` check (`tunai`, `transfer`, `lainnya`), `catatan`.

**`pengeluaran`** (004): `id`, `owner_id`, `kos_id` (FK **restrict**), `tanggal` date, `kategori` check (`listrik`, `air`, `internet`, `kebersihan`, `perbaikan`, `gaji`, `pajak`, `lainnya`), `jumlah` bigint > 0, `keterangan`.

**Indeks:** `kos(owner_id)`, `kos(area)`, `kos(harga_per_bulan)`, GIN `kos(fasilitas)`, `kamar(kos_id)`, `tagihan(kos_id, periode)`, `pembayaran(tagihan_id)`, `pengeluaran(kos_id, tanggal)`.

### View, fungsi, trigger

| Objek | Fungsi | Story |
| --- | --- | --- |
| `hari_ini_wita()` | `(now() at time zone 'Asia/Makassar')::date`. Satu-satunya sumber "hari ini" di database. | N09 |
| trigger `handle_new_user` | Saat akun dibuat, isi `profiles` dari metadata (nama, whatsapp). | US05 |
| trigger `set_updated_at` | Perbarui `kos.updated_at`. | US07 |
| view `v_kos_ringkas` (`security_invoker`) | Kolom kos + nama pemilik + `jumlah_kamar` + `kamar_tersedia`. Dipakai daftar dan detail. | US01, US02 |
| trigger `sync_status_kamar` (002) | Penghuni aktif masuk: kamar `terisi`. Penghuni keluar: kamar `tersedia`. Tolak ubah status kamar manual yang bertentangan dengan penghuni aktif. | US09-AC5, US10 |
| view `v_tagihan_status` (`security_invoker`) | Tagihan + `total_dibayar`, `sisa`, `status`: lunas bila sisa 0; terlambat bila sisa > 0 dan lewat jatuh tempo; sebagian bila sudah ada pembayaran; selain itu belum. Status **dihitung**, tidak disimpan. | US11-AC4 |
| trigger `cek_pembayaran` (003) | Kunci baris tagihan (`for update`), tolak bila jumlah <= 0, melebihi sisa, atau tanggal lebih dari `hari_ini_wita()`. Pesan `raise exception` ramah. | US12, N08 |
| fungsi `buat_tagihan_bulanan(p_kos_id, p_periode, p_jatuh_tempo)` (003) | Sisipkan tagihan untuk semua penghuni aktif, `on conflict do nothing`. Kembalikan jumlah dibuat dan sudah ada. `security invoker`, jadi RLS tetap berlaku. | US11 |
| fungsi `laporan_bulanan(p_bulan, p_kos_id default null)` (004) | Pemasukan (pembayaran bulan itu), pengeluaran, selisih, tunggakan (sisa tagihan lewat jatuh tempo per `hari_ini_wita()`). `security invoker`. | US14 |

### Aturan akses (RLS)

`pemilik` = `owner_id = auth.uid()`. `W` = `with check` yang memastikan `owner_id = auth.uid()` sehingga kepemilikan tidak bisa dipindah (US07-AC4).

| Tabel | Baca | Tambah | Ubah | Hapus |
| --- | --- | --- | --- | --- |
| `profiles` | Diri sendiri, atau pemilik yang punya kos aktif (untuk nama dan WhatsApp di detail) | Lewat trigger saja | Diri sendiri | Tidak ada policy |
| `kos` | Siapa saja bila `aktif`, atau pemilik | Login, W | Pemilik, W | Pemilik (terhalang FK bila ada riwayat keuangan) |
| `kamar` | Siapa saja bila kos aktif, atau pemilik | Pemilik, W | Pemilik, W | Pemilik (terhalang FK bila ada riwayat penghuni) |
| `penghuni` | **Hanya pemilik** | Pemilik, W | Pemilik, W | Pemilik (terhalang FK bila ada tagihan) |
| `tagihan` | **Hanya pemilik** | Pemilik, W | Tidak ada policy | Pemilik (terhalang FK bila ada pembayaran) |
| `pembayaran` | **Hanya pemilik** | Pemilik, W | Tidak ada policy | Pemilik |
| `pengeluaran` | **Hanya pemilik** | Pemilik, W | Pemilik, W | Pemilik |

Tamu (`anon`) hanya mendapat SELECT pada `kos`, `kamar`, `profiles` (dengan syarat di atas), dan `v_kos_ringkas`. Selain itu nol akses.

### Migrasi

Setiap migrasi dibuat agen di awal slice-nya dan **dijalankan SE** di SQL Editor. File yang sudah dijalankan tidak diedit. Perubahan skema = file baru.

| File | Isi | Slice |
| --- | --- | --- |
| `001_init.sql` | `hari_ini_wita`, `profiles`, `kos`, `kamar`, `v_kos_ringkas`, trigger dasar, RLS | 1 sampai 5 |
| `002_penghuni.sql` | `penghuni`, `sync_status_kamar`, RLS | 6 |
| `003_tagihan_pembayaran.sql` | `tagihan`, `pembayaran`, `v_tagihan_status`, `cek_pembayaran`, `buat_tagihan_bulanan`, RLS | 7 |
| `004_pengeluaran_laporan.sql` | `pengeluaran`, `laporan_bulanan`, RLS | 8 |

## 6. Penanganan error

Repository menangkap error dan melempar `AppException(pesan)`.

| Sumber | Pesan untuk pengguna |
| --- | --- |
| Tidak ada koneksi (`SocketException`, timeout) | "Tidak ada koneksi internet. Coba lagi." |
| Auth: kredensial salah | "Email atau password salah." |
| Auth: email sudah dipakai | "Email sudah terdaftar." |
| Postgres `42501` (RLS menolak) | "Anda tidak berhak melakukan tindakan ini." |
| Postgres `23505` (duplikat) | Disesuaikan konteks: nomor kamar sudah ada, tagihan sudah ada. |
| Postgres `23503` (masih dipakai) | "Data ini punya riwayat dan tidak bisa dihapus. Gunakan Nonaktifkan atau ubah ke Perawatan." |
| Postgres `23514` (check gagal) | "Data tidak valid." |
| Postgres `P0001` (trigger) | Pesan dari trigger ditampilkan apa adanya (sudah ramah). |

**Pencarian aman.** `KosRepository` membersihkan kata kunci sebelum membentuk filter: buang `,` `(` `)` `*`, escape `%` `_` `\`, trim spasi. Ini diuji unit (US03-AC3).

## 7. Konfigurasi

URL dan anon key dibaca dari `--dart-define` lewat `Env` (`String.fromEnvironment`). Bila kosong, aplikasi menampilkan layar "Konfigurasi belum diisi", bukan crash.

```
flutter run \
  --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=ISI_ANON_KEY_ANDA
```

Nilai di atas **palsu**. SE mengisi nilai asli sendiri di terminal, tidak di chat. Opsi: `--dart-define-from-file=.env.json` dengan `.env.json` di `.gitignore`.

Pengaturan Supabase (dilakukan SE di dashboard): Auth Email aktif, **Confirm email dimatikan** untuk demo (Q1), panjang password minimum 8.

## 8. Rilis

1. Pastikan `android/app/src/main/AndroidManifest.xml` memuat `<uses-permission android:name="android.permission.INTERNET"/>`. Template Flutter hanya menaruhnya di build debug, sehingga APK release **tanpa izin ini tidak bisa terhubung ke Supabase**.
2. Tambahkan `<queries>` untuk `https` dan `whatsapp` agar `url_launcher` bekerja di Android 11 ke atas.
3. `flutter analyze` dan `flutter test` harus bersih.
4. `flutter build apk --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...` (jika gagal karena signing, pakai debug dan jelaskan).
5. Buat tag `v0.1.0`, push. APK **tidak** masuk repository.
6. SE membuat GitHub Release, mengunggah APK dari `build/app/outputs/flutter-apk/`, lalu menjalankan smoke test di HP.

## 9. Package

| Package | Alasan | Story |
| --- | --- | --- |
| `supabase_flutter` | Klien Supabase, auth, penyimpanan sesi | Semua |
| `provider` | State management tunggal | Semua |
| `intl` | Format Rupiah dan tanggal Indonesia | N05, US11 sampai US14 |
| `url_launcher` | Membuka WhatsApp | US02-AC4 |

Tidak ada package lain: tanpa `go_router`, state management kedua, library grafik, atau mocking (fake ditulis manual). Menambah package butuh persetujuan SE.

## 10. Keputusan

- **K1. Otorisasi lewat RLS dan FK komposit.** Alasan: aturan akses harus ditegakkan di backend. Konsekuensi: setiap tabel baru wajib punya policy dan diuji dengan dua akun.
- **K2. Uang `bigint` Rupiah bulat.** Alasan: tidak ada pembulatan desimal. Konsekuensi: tidak boleh memakai `double` di Dart maupun SQL.
- **K3. Aturan pembayaran di trigger database.** Alasan: form bisa dilewati lewat API. Konsekuensi: pesan error datang dari database dan harus ramah.
- **K4. Status tagihan dihitung lewat view, tidak disimpan.** Alasan: status tersimpan bisa basi saat pembayaran diubah atau hari berganti. Konsekuensi: query sedikit lebih kompleks, datanya selalu benar.
- **K5. Riwayat keuangan dilindungi FK restrict; kos diarsipkan lewat `aktif`.** Alasan: data uang tidak boleh hilang tidak sengaja. Konsekuensi: hapus kos berpenghuni atau bertagihan ditolak, pemilik memakai Nonaktifkan.
- **K6. Zona waktu WITA lewat `hari_ini_wita()`.** Alasan: server berjalan di UTC, sehingga "hari ini" bisa meleset sehari. Konsekuensi: dilarang memakai `current_date` atau `DateTime.now()` mentah untuk logika tanggal.
