# PRD: KosFinder

## 1. Masalah dan Tujuan Terukur
**Masalah:**
1. Pencari kos kesulitan membandingkan harga, fasilitas, dan ketersediaan kamar karena informasi tersebar di media sosial dan grup chat.
2. Pemilik kos mencatat penghuni, tagihan, cicilan, dan pengeluaran secara terpisah sehingga tunggakan terlupa, ketersediaan kamar tidak mutakhir, dan untung-rugi bulanan tidak terlihat.

**Tujuan Terukur:**
- Pencari dapat menemukan dan menyaring kos yang sesuai lalu menghubungi pemilik via WhatsApp dalam ≤ 3 ketukan tanpa login.
- Pemilik dapat mempublikasikan kos dan mengelola ketersediaan/keuangan dari satu aplikasi Android dengan tingkat kebocoran data lintas pemilik = 0 (diverifikasi lewat uji dua akun).

## 2. Pengguna
- **Pencari kos (tamu):** Mahasiswa/masyarakat yang mencari kos di sekitar kampus. Tidak perlu login.
- **Pemilik kos:** Pengelola satu atau lebih kos. Wajib mendaftar dan login untuk mengelola data miliknya.

## 3. Scope Versi 1
**Masuk (Minimum Wajib Versi 1):**
- **Publik:** Daftar kos aktif yang memiliki minimal 1 kamar, detail kos (harga dasar, fasilitas, alamat, ketersediaan), pencarian (nama/alamat/area, tidak peka huruf), filter (harga maks, tipe putra/putri/campur, fasilitas logika OR), kontak WhatsApp pemilik, dan halaman About (`2415051117 - Kadek Nova Krisna Putra`).
- **Pemilik:** Daftar (nama lengkap & WhatsApp wajib), masuk, keluar, lupa password, serta tambah, ubah, sembunyikan, dan hapus kos milik sendiri.

**Tahap Lanjutan (Bertahap setelah Minimum Wajib):**
- Kelola kamar (harga opsional, status tersedia/terisi/perawatan), kelola penghuni (1 kamar 1 penghuni aktif), tagihan bulanan (prorata jika masuk tengah bulan, terlambat > 1 minggu setelah tenggat), pembayaran/cicilan, pengeluaran, dan laporan bulanan (uang masuk, pengeluaran, selisih, tunggakan).

**TIDAK Masuk Versi 1:**
- Pembayaran online/payment gateway, chat dalam aplikasi, ulasan/rating, rekomendasi AI, verifikasi KTP, upload foto, peta, notifikasi otomatis, denda/bunga, akun penghuni/staf, ekspor PDF/Excel, aplikasi iOS/web.

## 4. Non-Functional Requirements (NFR)
- **N01 Keamanan:** Hak akses ditegakkan lewat Row Level Security (RLS) Supabase. Uji: permintaan API dengan token pemilik B tidak dapat mengubah/menghapus kos pemilik A.
- **N02 Konfigurasi:** Key Supabase dibaca dari `--dart-define`, tidak ada rahasia di kode/repo. Uji: jalankan tanpa define menampilkan layar konfigurasi; `git grep` tidak menemukan key.
- **N03 Keandalan:** Setiap operasi jaringan memiliki state loading, kosong, dan gagal dengan tombol *Coba lagi*; tombol simpan nonaktif saat proses. Uji: mode pesawat tidak crash dan isian form tetap ada.
- **N04 Kemudahan Pakai:** Seluruh teks UI berbahasa Indonesia, format Rupiah bulat (`int`) dan tanggal WITA. Uji: review seluruh layar dan unit test format.
- **N05 Performa:** Daftar kos dimuat bertahap (20 per halaman) dan pencarian memakai debounce. Uji: gulir daftar dan ketik cepat tetap responsif.
- **N06 Privasi:** Data penghuni dan keuangan hanya dapat dibaca pemilik kos terkait; nomor WhatsApp pemilik hanya tampil untuk kontak kos. Uji: akses tanpa token ke tabel privat mengembalikan kosong/ditolak.

## 5. User Story & 6. Acceptance Criteria

### US01 — Melihat Daftar Kos
Sebagai **pencari kos**, saya ingin melihat daftar kos yang aktif dan memiliki kamar, agar saya dapat membandingkan pilihan dengan cepat.
- **US01-AC1:** *Given* ada kos aktif yang memiliki kamar dan kos nonaktif/tanpa kamar, *When* pencari membuka beranda, *Then* hanya kos aktif yang memiliki minimal 1 kamar yang tampil beserta nama, area, tipe, harga dasar, dan ketersediaan.
- **US01-AC2:** *Given* tidak ada kos yang memenuhi syarat, *When* beranda dimuat, *Then* muncul pesan data kosong yang ramah.
- **US01-AC3:** *Given* perangkat tidak terhubung internet, *When* beranda dimuat, *Then* muncul pesan gagal koneksi dan tombol *Coba lagi* tanpa crash.

### US02 — Melihat Detail & Menghubungi Pemilik
Sebagai **pencari kos**, saya ingin melihat detail kos dan menghubungi pemilik lewat WhatsApp, agar saya bisa menanyakan kamar secara langsung.
- **US02-AC1:** *Given* kos tampil di daftar, *When* pencari mengetuk kos tersebut, *Then* tampil detail lengkap (alamat, harga dasar, fasilitas, tipe, jumlah kamar tersedia).
- **US02-AC2:** *Given* kos baru saja dihapus/disembunyikan pemilik, *When* pencari menyegarkan halaman detail, *Then* tampil pesan bahwa kos tidak ditemukan.
- **US02-AC3:** *Given* perangkat punya aplikasi WhatsApp, *When* pencari menekan *Hubungi via WhatsApp*, *Then* WhatsApp terbuka ke nomor pemilik dengan pesan awal menyebut nama kos (atau pesan error ramah jika WhatsApp tidak terpasang).

### US03 — Mencari Kos
Sebagai **pencari kos**, saya ingin mencari kos berdasarkan nama, alamat, atau area, agar saya cepat menemukan lokasi yang diinginkan.
- **US03-AC1:** *Given* ada kos di area "Singaraja", *When* pencari mengetik "singaraja" (huruf kecil), *Then* kos tersebut tetap muncul (tidak peka huruf besar/kecil).
- **US03-AC2:** *Given* kata kunci tidak cocok dengan kos mana pun, *When* hasil dimuat, *Then* tampil pesan hasil kosong dan tombol *Reset*.
- **US03-AC3:** *Given* koneksi terputus saat mencari, *When* pencarian dijalankan, *Then* tampil pesan gagal dan tombol *Coba lagi*.

### US04 — Menyaring Kos (Filter)
Sebagai **pencari kos**, saya ingin menyaring kos berdasarkan harga maksimal, tipe, dan fasilitas, agar hasil sesuai kebutuhan saya.
- **US04-AC1:** *Given* pencari memilih fasilitas WiFi dan AC, *When* filter diterapkan, *Then* tampil kos yang memiliki **minimal salah satu** (OR) dari WiFi atau AC, serta memenuhi harga maksimal dan tipe yang dipilih.
- **US04-AC2:** *Given* kombinasi filter tidak menghasilkan kos, *When* filter diterapkan, *Then* tampil pesan kosong dan tombol *Reset*.
- **US04-AC3:** *Given* koneksi gagal saat menerapkan filter, *When* memuat ulang daftar, *Then* tampil pesan gagal dan tombol *Coba lagi*.

### US05 — Autentikasi Pemilik (Daftar, Masuk, Keluar, Lupa Password)
Sebagai **pemilik kos**, saya ingin mendaftar, masuk, keluar, dan memulihkan password, agar saya dapat mengelola kos saya dengan aman.
- **US05-AC1:** *Given* pemilik mengisi nama lengkap, nomor WhatsApp, email valid, dan password minimal 8 karakter, *When* menekan *Daftar*, *Then* akun dan profil tersimpan dan pemilik masuk ke aplikasi (input kosong/password pendek ditolak dengan pesan jelas).
- **US05-AC2:** *Given* email atau password salah, *When* menekan *Masuk*, *Then* tampil pesan kesalahan kredensial tanpa crash; jika koneksi gagal, tampil pesan koneksi gagal.
- **US05-AC3:** *Given* pemilik lupa password, *When* memasukkan email terdaftar di *Lupa Password*, *Then* sistem mengirim tautan reset password via email dan menampilkan konfirmasi.

### US06 — Kelola Kos Milik Sendiri (Tambah, Ubah, Sembunyikan, Hapus)
Sebagai **pemilik kos**, saya ingin menambah, mengubah, menyembunyikan, dan menghapus kos saya sendiri, agar informasi kos selalu akurat.
- **US06-AC1:** *Given* pemilik sudah login, *When* mengisi form kos valid (harga `int` > 0) dan menekan *Simpan*, *Then* tombol nonaktif selama proses dan kos tersimpan; jika gagal koneksi, isian form tidak hilang.
- **US06-AC2:** *Given* pemilik belum memiliki kos, *When* membuka *Kos Saya*, *Then* tampil pesan kosong disertai ajakan menambah kos.
- **US06-AC3:** *Given* pemilik B mencoba mengubah atau menghapus kos milik pemilik A (lewat UI atau API langsung), *When* permintaan dikirim, *Then* server/RLS menolak permintaan dan data kos A tidak berubah.
- **US06-AC4:** *Given* pemilik memilih *Hapus* pada kos miliknya dan menyetujui konfirmasi, *When* proses selesai, *Then* kos terhapus (termasuk jika memiliki riwayat).

### US07 — Halaman About (Identitas)
Sebagai **pengguna**, saya ingin melihat halaman About aplikasi, agar mengetahui identitas pembuat aplikasi.
- **US07-AC1:** *Given* pengguna belum login, *When* membuka menu *About*, *Then* tampil teks `2415051117 - Kadek Nova Krisna Putra`.
- **US07-AC2:** *Given* pengguna menekan tombol kembali di halaman *About*, *When* kembali ke beranda, *Then* daftar kos tetap tampil normal tanpa perlu memuat ulang dari awal.

### US08 — Tahap Lanjutan: Kamar, Penghuni, Tagihan, Pembayaran, Pengeluaran & Laporan
Sebagai **pemilik kos**, saya ingin mendata kamar (harga opsional), penghuni aktif, tagihan bulanan prorata, cicilan pembayaran, pengeluaran, dan laporan bulanan, agar operasional dan untung-rugi kos tercatat rapi.
- **US08-AC1:** *Given* kamar baru ditambahkan tanpa mengisi harga, *When* kamar disimpan, *Then* kamar mengikuti harga dasar kos; nomor kamar kembar di kos yang sama ditolak.
- **US08-AC2:** *Given* penghuni masuk di tengah bulan, *When* tagihan bulanan dibuat, *Then* nominal dihitung prorata, total pembayaran cicilan dibatasi ≤ nominal tagihan, dan tagihan berstatus terlambat jika lewat 1 minggu setelah tanggal tenggat.
- **US08-AC3:** *Given* pengguna tamu atau pemilik lain mengakses data penghuni/keuangan kos A, *When* permintaan dikirim, *Then* RLS menolak/mengembalikan kosong; jika belum ada transaksi, laporan menampilkan saldo 0 dan pesan kosong; jika koneksi gagal, tampil tombol *Coba lagi*.

---

## Pertanyaan Terbuka (Hal yang Masih Ambigu)
1. Untuk tagihan **prorata** penghuni yang masuk di tengah bulan (US08), rumus apa yang dipakai: `(sisa hari dalam bulan / jumlah hari bulan tersebut) × harga kamar`, atau pembagian tetap per 30 hari?
2. Tanggal **tenggat (jatuh tempo)** tagihan bulanan default-nya tanggal berapa setiap bulan (misalnya tanggal 5 atau tanggal 10), sebelum dihitung +7 hari sebagai status terlambat?
3. Saat pemilik **menghapus kos yang masih memiliki penghuni aktif/riwayat**, apakah semua data kamar, penghuni, tagihan, dan pembayaran di dalamnya ikut terhapus otomatis (`ON DELETE CASCADE`)?
4. Daftar **pilihan tetap fasilitas** apa saja yang disepakati untuk versi 1 (misalnya: WiFi, AC, Kamar Mandi Dalam, Kasur, Lemari, Parkir Motor, Parkir Mobil, Dapur Bersama)?
