# TASKS: KosFinder

Acuan: `docs/PRD.md`, `docs/ARCHITECTURE.md`, `AGENTS.md`. Status: `Belum`, `Dikerjakan`, `Review`, `Selesai`.

Aturan: satu task, satu commit, pesan memuat ID task. Slice 1 sampai 4 **wajib**. Slice 5 sampai 8 **bonus**, dikerjakan berurutan dan boleh berhenti di slice mana pun karena tiap slice menghasilkan aplikasi yang bisa dijalankan. Task bertanda **[SE]** dikerjakan SE sendiri, bukan agen.

Semua path relatif terhadap root project. Semua task Dart juga boleh menambah file test pasangannya di `test/`.

## Slice 1: Daftar dan detail kos (US01, US02, US15)

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T01 | Tambah package, `Env` dari `--dart-define`, layar "Konfigurasi belum diisi", README bagian Cara menjalankan (nilai palsu) | N02 | pubspec.yaml; lib/main.dart; lib/app.dart; lib/core/config/env.dart; README.md | Jalankan tanpa define: layar konfigurasi. Dengan define: app terbuka | Belum |
| T02 | Util format: Rupiah, tanggal Indonesia, hari ini WITA, normalisasi WhatsApp 08xx ke 628xx | N05, N09, US02-AC4 | lib/core/utils/format.dart; test/core/format_test.dart | Unit test: 2000000 menjadi Rp2.000.000; 0812... menjadi 62812... | Belum |
| T03 | Widget seragam loading, kosong, gagal + Coba lagi, dan `AppException` | N04, US01-AC2, US01-AC3 | lib/widgets/state_views.dart; lib/core/errors/app_exception.dart; test/widgets/state_views_test.dart | Widget test tiga kondisi tampil dan tombol memanggil callback | Belum |
| T04 | **[SE]** Jalankan `001_init.sql` di SQL Editor lalu isi 4 kos contoh dan 3 kamar via Table Editor | N01 | (tidak ada file kode) | Data muncul di Table Editor, RLS tertulis aktif | Belum |
| T05 | Model `KosRingkas` dan `Kos` dengan `fromJson` (harga `int`) | US01-AC1 | lib/data/models/kos.dart; test/data/kos_test.dart | Unit test parsing JSON, harga bertipe int | Belum |
| T06 | `KosRepository` (abstract + impl Supabase): daftar 20 per halaman dari `v_kos_ringkas`, ambil detail; error menjadi `AppException` | US01-AC1, US01-AC3, US02-AC3 | lib/data/repositories/kos_repository.dart | Jalankan, daftar tampil dari Supabase. Mode pesawat: pesan, tidak crash | Belum |
| T07 | `KosListProvider`: state, muat halaman pertama, muat lagi, segarkan | US01-AC1, AC2, AC3 | lib/providers/kos_list_provider.dart; test/providers/kos_list_provider_test.dart | Unit test dengan fake repo: data, kosong, gagal, halaman kedua | Belum |
| T08 | Layar Daftar Kos: kartu (nama, area, tipe, harga, label ketersediaan), tombol Muat lagi, tarik untuk segarkan | US01-AC1, AC2, AC4 | lib/screens/publik/daftar_kos_screen.dart; lib/app.dart | Daftar tampil, kos nonaktif tidak tampil, data kosong menampilkan pesan | Belum |
| T09 | `KosDetailProvider` dan layar Detail Kos (semua kolom, label Penuh dan Ketersediaan belum diisi) | US02-AC1, AC2, AC3 | lib/providers/kos_detail_provider.dart; lib/screens/publik/detail_kos_screen.dart; lib/app.dart | Ketuk kos: detail tampil. Hapus kos di dashboard lalu segarkan: "Kos tidak ditemukan" | Belum |
| T10 | Tombol Hubungi lewat WhatsApp (`url_launcher`), izin `<queries>` Android | US02-AC4, AC5 | lib/screens/publik/detail_kos_screen.dart; android/app/src/main/AndroidManifest.xml | WhatsApp terbuka dengan pesan nama kos. Tanpa WhatsApp: pesan jelas | Belum |
| T11 | Layar About dengan NIM dan Nama, menu menuju About | US15-AC1, AC2 | lib/screens/publik/about_screen.dart; lib/app.dart | About tampil `2415051117 - Kadek Nova Krisna Putra` tanpa login | Belum |

## Slice 2: Pencarian dan filter (US03, US04)

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T12 | Model `KosFilter` dan fungsi `sanitizeQuery` | US03-AC3 | lib/data/models/kos_filter.dart; test/data/kos_filter_test.dart | Unit test: `%`, `_`, koma, kurung, spasi saja | Belum |
| T13 | Terapkan kata kunci (nama, alamat, area, tidak peka huruf) dan filter harga, tipe, fasilitas (semua terpilih) di repository | US03-AC1, US04-AC1, AC3 | lib/data/repositories/kos_repository.dart | Cari "singaraja" dan "Singaraja" sama. Maks Rp2.000.000: 900rb dan 2jt tampil, 2,5jt tidak | Belum |
| T14 | Provider menyimpan filter dan kata kunci (debounce 400 ms), reset, validasi min tidak boleh lebih besar dari maks | US03-AC1, US04-AC2, AC4 | lib/providers/kos_list_provider.dart; test/providers/kos_list_provider_test.dart | Unit test: filter berubah memicu muat ulang, reset mengosongkan, min lebih besar dari maks ditolak | Belum |
| T15 | Kolom cari di beranda dan tampilan hasil kosong dengan tombol Reset | US03-AC2, US04-AC4 | lib/screens/publik/daftar_kos_screen.dart | Ketik kata ngawur: "Tidak ada kos yang cocok" + Reset | Belum |
| T16 | Bottom sheet Filter (harga min dan maks, tipe, fasilitas) dengan pesan validasi | US04-AC2, AC3, AC4 | lib/screens/publik/filter_sheet.dart; lib/screens/publik/daftar_kos_screen.dart | Isi min 2jt maks 1jt: ditolak. Kombinasi cari + filter: hasil memenuhi keduanya | Belum |

## Slice 3: Login pemilik (US05)

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T17 | Validator email, password (min 8), nama, WhatsApp | US05-AC2 | lib/core/utils/validators.dart; test/core/validators_test.dart | Unit test valid dan tidak valid | Belum |
| T18 | `AuthRepository` (abstract + impl): daftar dengan metadata, masuk, keluar, sesi; terjemah error auth | US05-AC1, AC2, AC3 | lib/data/repositories/auth_repository.dart | Daftar akun A: baris muncul di `profiles` | Belum |
| T19 | `AuthProvider`: status sesi, pulihkan sesi saat buka ulang, guard | US05-AC4, AC5 | lib/providers/auth_provider.dart; test/providers/auth_provider_test.dart | Unit test fake repo: masuk, keluar, sesi awal | Belum |
| T20 | Layar Masuk | US05-AC3 | lib/screens/auth/login_screen.dart; lib/app.dart | Kredensial salah: "Email atau password salah". Benar: masuk | Belum |
| T21 | Layar Daftar (nama, WhatsApp, email, password, catatan bahwa nomor WhatsApp tampil publik) | US05-AC1, AC2 | lib/screens/auth/register_screen.dart; lib/app.dart | Daftar valid berhasil. Email dobel dan password pendek ditolak dengan pesan | Belum |
| T22 | Menu Masuk atau Kos Saya di beranda, Keluar, redirect bila belum login | US05-AC4, AC5 | lib/app.dart; lib/screens/publik/daftar_kos_screen.dart | Buka Kos Saya tanpa login: ke Masuk. Keluar lalu buka ulang app: tetap keluar. Login lalu tutup app: tetap login | Belum |

## Slice 4: Kelola kos milik sendiri (US06, US07, US08)

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T23 | Tulis kos di repository: tambah, ubah, hapus, daftar milik sendiri (termasuk nonaktif); mapping error 42501 dan 23503 | US06-AC1, US07-AC1, US08-AC1, AC4 | lib/data/repositories/kos_repository.dart | Jalankan T24 sampai T28 lalu uji | Belum |
| T24 | `MyKosProvider` dan layar Kos Saya dengan keadaan kosong | US06-AC1 | lib/providers/my_kos_provider.dart; lib/screens/pemilik/kos_saya_screen.dart; lib/app.dart | Akun baru: "Belum ada kos". Akun A: daftar kos A saja | Belum |
| T25 | Form Kos mode tambah, validasi, tombol nonaktif saat proses, isian tidak hilang bila gagal | US06-AC1, AC2, AC3 | lib/screens/pemilik/form_kos_screen.dart; lib/widgets/rupiah_field.dart; test/widgets/rupiah_field_test.dart | Harga kosong atau 0 atau huruf: ditolak. Matikan internet saat Simpan: isian tetap | Belum |
| T26 | Form Kos mode ubah (prefill) dan saklar "Tampilkan di pencarian" | US07-AC1, AC3, AC4 | lib/screens/pemilik/form_kos_screen.dart | Ubah harga: berubah di detail publik. Nonaktifkan: hilang dari beranda, tetap di Kos Saya | Belum |
| T27 | Hapus kos dengan dialog konfirmasi dan pesan saat gagal karena riwayat | US08-AC1, AC2, AC4 | lib/screens/pemilik/kos_saya_screen.dart | Batal: tidak terhapus. Setuju: terhapus | Belum |
| T28 | **[SE]** Uji dua akun: A tambah kos; masuk sebagai B lalu coba ubah dan hapus kos A, baik lewat UI maupun permintaan API langsung dengan token B | US06-AC4, US07-AC2, US08-AC3, N03 | docs/test-plan.md (kolom hasil) | Kos A tidak berubah. Respons API menolak atau kosong | Belum |

## Slice 5: Kamar dan ketersediaan (US09, bonus)

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T29 | Model `Kamar` dan `KamarRepository` (daftar, tambah, ubah, hapus; mapping 23505 dan 23503) | US09-AC1, AC2, AC4 | lib/data/models/kamar.dart; lib/data/repositories/kamar_repository.dart; test/data/kamar_test.dart | Unit test parsing; harga null berarti ikut kos | Belum |
| T30 | `KamarProvider` dan layar Kelola Kamar (daftar, tambah, ubah, hapus, pilih status tersedia atau perawatan) | US09-AC1, AC2, AC3 | lib/providers/kamar_provider.dart; lib/screens/pemilik/kelola_kamar_screen.dart; lib/screens/pemilik/kos_saya_screen.dart; lib/app.dart | Tambah kamar nomor sama: ditolak. Ubah status ke perawatan | Belum |
| T31 | Pastikan label ketersediaan di beranda dan detail ikut berubah setelah kamar diubah | US09-AC3 | lib/providers/kos_list_provider.dart; lib/providers/kos_detail_provider.dart | 3 kamar (2 tersedia): detail menunjukkan 2. Semua perawatan: "Penuh" | Belum |
| T32 | **[SE]** Uji dua akun untuk kamar | US09-AC4 | docs/test-plan.md (kolom hasil) | B tidak bisa menambah atau mengubah kamar kos A | Belum |

## Slice 6: Penghuni (US10, bonus)

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T33 | Buat `supabase/migrations/002_penghuni.sql` (tabel, partial unique, trigger sinkron kamar, RLS). Agen tidak menjalankannya | US10, US09-AC5, N01 | supabase/migrations/002_penghuni.sql | Review SQL bersama agen (Prompt 6) | Belum |
| T34 | **[SE]** Jalankan 002 di SQL Editor | N01 | (tidak ada file kode) | Tabel `penghuni` ada, RLS aktif | Belum |
| T35 | Model `Penghuni` dan `PenghuniRepository` (tambah, daftar per kos, tandai keluar) | US10-AC1, AC3 | lib/data/models/penghuni.dart; lib/data/repositories/penghuni_repository.dart; test/data/penghuni_test.dart | Unit test parsing | Belum |
| T36 | `PenghuniProvider` dengan validasi (nama, HP, tanggal, deposit) | US10-AC5 | lib/providers/penghuni_provider.dart; lib/core/utils/validators.dart; test/providers/penghuni_provider_test.dart | Unit test: tanggal keluar lebih awal dari masuk ditolak | Belum |
| T37 | Layar Penghuni dan Form Penghuni (pilih kamar tersedia saja) | US10-AC1, AC2, AC5 | lib/screens/pemilik/penghuni_screen.dart; lib/screens/pemilik/form_penghuni_screen.dart; lib/screens/pemilik/kos_saya_screen.dart; lib/app.dart | Tambah penghuni: kamar menjadi terisi. Kamar terisi tidak muncul sebagai pilihan | Belum |
| T38 | Aksi Tandai Keluar dengan tanggal keluar | US10-AC3 | lib/screens/pemilik/penghuni_screen.dart | Setelah keluar: kamar tersedia kembali, status penghuni keluar | Belum |
| T39 | **[SE]** Uji dua akun untuk penghuni; pastikan tamu dan pemilik lain tidak bisa membaca | US10-AC4, N07 | docs/test-plan.md (kolom hasil) | Query penghuni dengan token B atau tanpa token: kosong | Belum |

## Slice 7: Tagihan dan pembayaran (US11, US12, bonus)

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T40 | Buat `003_tagihan_pembayaran.sql` (tabel, view status, trigger `cek_pembayaran`, fungsi `buat_tagihan_bulanan`, RLS) | US11, US12, N08 | supabase/migrations/003_tagihan_pembayaran.sql | Review SQL bersama agen (Prompt 6) | Belum |
| T41 | **[SE]** Jalankan 003 di SQL Editor | N01 | (tidak ada file kode) | Tabel dan view ada | Belum |
| T42 | Model `Tagihan` (dengan status) dan `Pembayaran`; `TagihanRepository` (daftar per kos dan bulan, buat massal, hapus) | US11-AC1, AC2, AC4, AC6 | lib/data/models/tagihan.dart; lib/data/models/pembayaran.dart; lib/data/repositories/tagihan_repository.dart; test/data/tagihan_test.dart | Unit test parsing status | Belum |
| T43 | `TagihanProvider` dan layar Tagihan (pilih kos dan bulan, chip status, tombol Buat tagihan dengan jatuh tempo) | US11-AC1, AC2, AC3, AC4 | lib/providers/tagihan_provider.dart; lib/screens/pemilik/tagihan_screen.dart; lib/screens/pemilik/kos_saya_screen.dart; lib/app.dart | Buat tagihan 2 kali: kedua kali "0 dibuat, N sudah ada" | Belum |
| T44 | `PembayaranRepository` dan `PembayaranProvider` (catat, hapus, pesan trigger ditampilkan) | US12-AC1, AC2, AC3, AC4, AC5 | lib/data/repositories/pembayaran_repository.dart; lib/providers/pembayaran_provider.dart; test/providers/pembayaran_provider_test.dart | Unit test fake repo | Belum |
| T45 | Layar Detail Tagihan (total dibayar, sisa, riwayat pembayaran), Form Pembayaran, hapus pembayaran dengan konfirmasi, hapus tagihan | US12-AC1, AC2, AC3, AC4, AC5, US11-AC6 | lib/screens/pemilik/detail_tagihan_screen.dart; lib/screens/pemilik/form_pembayaran_screen.dart; lib/app.dart | Tagihan 1jt: bayar 400rb sebagian, 600rb lunas. Bayar 2jt: ditolak. Tanggal besok: ditolak | Belum |
| T46 | **[SE]** Uji dua akun untuk tagihan dan pembayaran, termasuk kirim pembayaran melebihi sisa langsung ke API | US11-AC5, US12-AC3, N03, N08 | docs/test-plan.md (kolom hasil) | Server menolak walau UI dilewati | Belum |

## Slice 8: Pengeluaran dan laporan (US13, US14, bonus)

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T47 | Buat `004_pengeluaran_laporan.sql` (tabel, fungsi `laporan_bulanan`, RLS) | US13, US14 | supabase/migrations/004_pengeluaran_laporan.sql | Review SQL bersama agen (Prompt 6) | Belum |
| T48 | **[SE]** Jalankan 004 di SQL Editor | N01 | (tidak ada file kode) | Tabel dan fungsi ada | Belum |
| T49 | Model, repository, dan provider Pengeluaran | US13-AC1, AC2, AC3, AC4 | lib/data/models/pengeluaran.dart; lib/data/repositories/pengeluaran_repository.dart; lib/providers/pengeluaran_provider.dart; test/providers/pengeluaran_provider_test.dart | Unit test fake repo: validasi jumlah dan kategori | Belum |
| T50 | Layar Pengeluaran (filter bulan dan kos) dan Form Pengeluaran (tambah, ubah, hapus) | US13-AC1, AC2, AC3, AC4 | lib/screens/pemilik/pengeluaran_screen.dart; lib/screens/pemilik/form_pengeluaran_screen.dart; lib/screens/pemilik/kos_saya_screen.dart; lib/app.dart | Catat Rp150.000 listrik: tampil. Jumlah 0: ditolak | Belum |
| T51 | Model `LaporanBulanan`, `LaporanRepository`, `LaporanProvider` | US14-AC1, AC2, AC5 | lib/data/models/laporan.dart; lib/data/repositories/laporan_repository.dart; lib/providers/laporan_provider.dart; test/providers/laporan_provider_test.dart | Unit test: kosong, data, gagal | Belum |
| T52 | Layar Laporan (pilih bulan, kos atau Semua kos, kartu pemasukan, pengeluaran, selisih, tunggakan) | US14-AC1, AC2, AC3, AC4, AC5 | lib/screens/pemilik/laporan_screen.dart; lib/screens/pemilik/kos_saya_screen.dart; lib/app.dart | Bandingkan angka dengan hitungan manual. Bulan kosong: Rp0 + pesan | Belum |
| T53 | **[SE]** Uji akurasi laporan dan uji dua akun | US14-AC3, AC4 | docs/test-plan.md (kolom hasil) | Angka sama persis. Data B tidak ikut | Belum |

## Penutup

| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T54 | Rilis v0.1.0 sesuai Prompt 14: izin INTERNET, `<queries>`, README lengkap, build APK, tag. SE membuat GitHub Release dan smoke test | N02, N11 | android/app/src/main/AndroidManifest.xml; README.md; pubspec.yaml | Pasang APK dari halaman rilis: daftar tampil dari Supabase produksi, About benar, tidak ada key di repo | Belum |
