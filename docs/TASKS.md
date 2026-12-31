# TASKS: KosFinder

Acuan: [docs/PRD.md](PRD.md), [docs/ARCHITECTURE.md](ARCHITECTURE.md), [AGENTS.md](../AGENTS.md).
Status: `Belum` | `Dikerjakan` | `Review` | `Selesai`.
Aturan: satu task per permintaan, satu commit per task (pesan menyebut ID task). Slice 1–4 **minimum wajib**; Slice 5 **tahap lanjutan**. Task bertanda **[SE]** dikerjakan SE sendiri.

## Slice 1 (Wajib): Daftar Kos, Detail Kos & About (US01, US02, US07)
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T01 | Tambah 4 package, `Env` dari `--dart-define`, layar "Konfigurasi belum diisi", README (nilai palsu) | N02 | `pubspec.yaml`; `lib/main.dart`; `lib/app.dart`; `lib/core/config/env.dart`; `README.md` | Tanpa define: layar konfigurasi. Dengan define: app terbuka | Belum |
| T02 | Util format (Rupiah `int`, WITA, WA `628xx`), `AppException`, widget `StateViews` (loading/kosong/gagal) | N03, N04, US02-AC3 | `lib/core/utils/format.dart`; `lib/core/errors/app_exception.dart`; `lib/widgets/state_views.dart`; `test/core/format_test.dart`; `test/widgets/state_views_test.dart` | Unit & widget test lulus | Belum |
| T03 | **[SE]** Isi data contoh di Supabase (1 akun pemilik, 4 kos aktif/nonaktif + kamar di Table Editor) | US01-AC1 | `(tidak ada file kode)` | Data tampil di Table Editor | Belum |
| T04 | Model `KosRingkas` & `Kos` (`int` harga) + `KosRepository` (20/halaman dari `v_kos_publik`, detail kos) | US01-AC1, AC3, US02-AC1, AC2 | `lib/data/models/kos.dart`; `lib/data/repositories/kos_repository.dart`; `test/data/kos_test.dart` | Unit test `fromJson` & uji mode pesawat | Belum |
| T05 | `KosListProvider` & `DaftarKosScreen` (kartu kos, Muat lagi, tarik segarkan, state kosong/gagal) | US01-AC1, AC2, AC3, N05 | `lib/providers/kos_list_provider.dart`; `lib/screens/publik/daftar_kos_screen.dart`; `lib/app.dart`; `test/providers/kos_list_provider_test.dart` | Unit test fake repo & jalankan di device | Belum |
| T06 | `KosDetailProvider`, `DetailKosScreen`, tombol WhatsApp (`<queries>` Android), & `AboutScreen` (`2415051117 - nova`) | US02-AC1, AC2, AC3, US07-AC1, AC2 | `lib/providers/kos_detail_provider.dart`; `lib/screens/publik/detail_kos_screen.dart`; `lib/screens/publik/about_screen.dart`; `lib/app.dart`; `android/app/src/main/AndroidManifest.xml` | Ketuk kos, WhatsApp terbuka, About tampil `2415051117 - nova` | Belum |

## Slice 2 (Wajib): Pencarian & Filter (US03, US04)
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T07 | Model `KosFilter`, `sanitizeQuery`, query cari (nama/alamat/area) & filter (harga maks, tipe, fasilitas **OR**) di `KosRepository` | US03-AC1, US04-AC1 | `lib/data/models/kos_filter.dart`; `lib/data/repositories/kos_repository.dart`; `test/data/kos_filter_test.dart` | Unit test sanitasi & uji filter OR | Belum |
| T08 | Debounce 400 ms di `KosListProvider`, kolom cari, `FilterSheet` (pilihan tetap fasilitas OR), & tombol Reset | US03-AC1, AC2, AC3, US04-AC1, AC2, AC3, N05 | `lib/providers/kos_list_provider.dart`; `lib/screens/publik/daftar_kos_screen.dart`; `lib/screens/publik/filter_sheet.dart`; `test/providers/kos_list_provider_test.dart` | Ketik "singaraja", uji kosong + Reset | Belum |

## Slice 3 (Wajib): Autentikasi Pemilik (US05)
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T09 | Validator, `AuthRepository` (daftar, masuk, keluar, reset password, sesi), & `AuthProvider` | US05-AC1, AC2, AC3 | `lib/core/utils/validators.dart`; `lib/data/repositories/auth_repository.dart`; `lib/providers/auth_provider.dart`; `test/core/validators_test.dart`; `test/providers/auth_provider_test.dart` | Unit test validator & auth provider | Belum |
| T10 | `LoginScreen`, `RegisterScreen`, `ForgotPasswordScreen`, serta menu Masuk / Kos Saya & Keluar | US05-AC1, AC2, AC3 | `lib/screens/auth/login_screen.dart`; `lib/screens/auth/register_screen.dart`; `lib/screens/auth/forgot_password_screen.dart`; `lib/screens/publik/daftar_kos_screen.dart`; `lib/app.dart` | Daftar, masuk, lupa password, keluar di device | Belum |

## Slice 4 (Wajib): Kelola Kos Milik Sendiri (US06)
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T11 | Metode tulis `KosRepository` (daftar milik sendiri, tambah, ubah, hapus, error `42501`), `MyKosProvider`, & `KosSayaScreen` | US06-AC1, AC2, AC3, AC4 | `lib/data/repositories/kos_repository.dart`; `lib/providers/my_kos_provider.dart`; `lib/screens/pemilik/kos_saya_screen.dart`; `lib/app.dart` | Akun baru tampil kosong; akun A tampil kos A | Belum |
| T12 | `FormKosScreen` (tambah/ubah, saklar `aktif`, isian tetap saat gagal) & dialog konfirmasi Hapus | US06-AC1, AC4, N03 | `lib/screens/pemilik/form_kos_screen.dart`; `lib/screens/pemilik/kos_saya_screen.dart` | Simpan, nonaktifkan, hapus kos di device | Belum |
| T13 | **[SE]** Uji dua akun: B mencoba ubah/hapus kos A lewat UI & API langsung dengan token B | US06-AC3, N01 | `docs/test-plan.md` | Kos A tidak berubah, API menolak/kosong | Belum |

## Slice 5 (Bonus): Ketersediaan Kamar (US08)
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T14 | Model `Kamar`, `KamarRepository`, `KamarProvider`, & `KelolaKamarScreen` (harga opsional, status tersedia/terisi/perawatan) | US08-AC1 | `lib/data/models/kamar.dart`; `lib/data/repositories/kamar_repository.dart`; `lib/providers/kamar_provider.dart`; `lib/screens/pemilik/kelola_kamar_screen.dart`; `lib/app.dart`; `test/data/kamar_test.dart` | Tambah/ubah kamar, nomor kembar ditolak, ketersediaan di detail ikut berubah | Belum |

## Slice 6 (Bonus Lanjutan): Penghuni, Tagihan, Pembayaran, Pengeluaran & Laporan (US08)
| ID | Tujuan | Story / AC | File yang boleh diubah | Cara uji | Status |
| --- | --- | --- | --- | --- | --- |
| T15 | Buat `supabase/migrations/002_keuangan.sql` (`penghuni`, `tagihan` prorata & +7 hari, `pembayaran`, `pengeluaran` + RLS) lalu **[SE]** jalankan | US08-AC2, AC3, N01, N06 | `supabase/migrations/002_keuangan.sql` | Review RLS & uji dua akun | Belum |
| T16 | Layar Penghuni, Tagihan prorata, Pembayaran cicilan, Pengeluaran, & Laporan bulanan | US08-AC2, AC3 | `lib/data/models/`; `lib/data/repositories/`; `lib/providers/`; `lib/screens/pemilik/` | Uji alur keuangan & laporan di device | Belum |
