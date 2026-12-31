# TEST PLAN: KosFinder

Acuan: `docs/PRD.md`. Setiap skenario dijalankan **sendiri oleh SE** di HP atau emulator. Kolom **Hasil nyata** dan **Lulus** dikosongkan dan diisi saat uji (tulis apa yang benar-benar terjadi, bukan sekadar "OK"). Lulus diisi `Ya` atau `Tidak`.

## Data uji awal

Siapkan sebelum menguji. Password tidak ditulis di dokumen ini.

| Item | Isi |
| --- | --- |
| Akun A | email uji-a (contoh `uji.a@example.com`), pemilik Kos Melati dan Kos Anggrek |
| Akun B | email uji-b (contoh `uji.b@example.com`), pemilik Kos Mawar |
| Kos Melati (A) | Singaraja, putra, Rp900.000, fasilitas wifi dan kamar mandi dalam, aktif, 3 kamar (2 tersedia, 1 terisi) |
| Kos Anggrek (A) | Singaraja, putri, Rp2.500.000, fasilitas wifi, AC, kamar mandi dalam, aktif, 2 kamar (keduanya terisi) |
| Kos Mawar (B) | Denpasar, campur, Rp2.000.000, fasilitas wifi, aktif, belum punya data kamar |
| Kos Lawas (A) | Singaraja, putra, Rp700.000, **nonaktif** |
| Tools | Dashboard Supabase untuk memeriksa data. Untuk uji API langsung, gunakan klien HTTP dengan token pemilik B (token tidak ditempel ke chat atau repo) |

Keterangan kolom Langkah: UI = lewat aplikasi, API = permintaan langsung ke Supabase, Unit = `flutter test`.

## Slice 1: Daftar dan detail kos

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP-001 | US01-AC1 | UI: buka aplikasi tanpa login | Daftar tampil dari Supabase: Melati, Anggrek, Mawar. Tiap kartu menampilkan nama, area, tipe, harga, label ketersediaan | | |
| TP-002 | US01-AC1 | UI: tambah data hingga lebih dari 20 kos aktif, gulir ke bawah | Awalnya 20 item, tombol Muat lagi memuat sisanya | | |
| TP-003 | US01-AC2 | UI: nonaktifkan semua kos (atau pakai proyek uji kosong), buka daftar | Pesan "Belum ada kos" | | |
| TP-004 | US01-AC3 | UI: aktifkan mode pesawat, buka aplikasi | Pesan gagal dimuat dan tombol Coba lagi, tidak crash. Nyalakan internet, Coba lagi: data tampil | | |
| TP-005 | US01-AC4 | UI: lihat daftar | Kos Lawas (nonaktif) tidak tampil | | |
| TP-006 | US02-AC1 | UI: ketuk Kos Melati | Detail menampilkan nama, alamat, area, tipe, harga, fasilitas, deskripsi, kamar tersedia (2), nama pemilik | | |
| TP-007 | US02-AC2 | UI: buka Kos Anggrek, lalu Kos Mawar | Anggrek: "Penuh". Mawar: "Ketersediaan belum diisi" | | |
| TP-008 | US02-AC3 | UI: buka detail Melati, hapus kos itu dari dashboard, lalu segarkan | "Kos tidak ditemukan", tidak crash | | |
| TP-009 | US02-AC4 | UI: ketuk Hubungi lewat WhatsApp pada Melati | WhatsApp terbuka ke nomor pemilik A dengan pesan awal menyebut Kos Melati | | |
| TP-010 | US02-AC5 | UI: uji di perangkat atau emulator tanpa WhatsApp, ketuk tombol | Pesan jelas, tidak crash | | |
| TP-011 | US15-AC1 | UI: buka menu About | Tampil `2415051117 - Kadek Nova Krisna Putra` dan versi | | |
| TP-012 | US15-AC2 | UI: keluar akun, buka About | Tetap bisa dibuka | | |
| TP-013 | N05 | UI: perhatikan semua layar Slice 1 | Bahasa Indonesia, harga `Rp900.000`, area sentuh nyaman | | |

## Slice 2: Pencarian dan filter

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP-020 | US03-AC1 | UI: cari `singaraja`, lalu `Singaraja` | Hasil identik: Melati, Anggrek | | |
| TP-021 | US03-AC1 | UI: cari berdasarkan potongan nama (`mela`) dan potongan alamat | Kos yang cocok tampil | | |
| TP-022 | US03-AC2 | UI: cari `zzzxyz` | "Tidak ada kos yang cocok" dan tombol Reset. Reset mengembalikan daftar penuh | | |
| TP-023 | US03-AC3 | UI: cari `%`, lalu `_`, lalu `a,b)`, lalu hanya spasi | Tidak ada error. `%` dan `_` dicari apa adanya (hasil kosong atau sesuai). Spasi saja sama dengan tanpa kata kunci | | |
| TP-024 | US03-AC3 | Unit: `sanitizeQuery` | Test lulus untuk semua karakter khusus | | |
| TP-025 | US04-AC1 | UI: filter harga maks Rp2.000.000 | Melati (900rb) dan Mawar (2jt, batas tepat) tampil. Anggrek (2,5jt) tidak | | |
| TP-026 | US04-AC2 | UI: isi min Rp2.000.000 dan maks Rp1.000.000, terapkan | Ditolak dengan pesan, hasil tidak berubah | | |
| TP-027 | US04-AC3 | UI: pilih tipe putri dan fasilitas AC + wifi | Hanya Anggrek | | |
| TP-028 | US04-AC3 | UI: pilih fasilitas wifi + AC + parkir (parkir tidak ada di data) | Hasil kosong dengan pesan (semua fasilitas harus terpenuhi) | | |
| TP-029 | US04-AC4 | UI: kata kunci `singaraja` + maks Rp1.000.000, lalu Reset | Hanya Melati. Setelah Reset: daftar penuh | | |
| TP-030 | G1 | UI: dari beranda ke detail kos hasil filter harga | Maksimal 4 ketukan | | |

## Slice 3: Login pemilik

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP-040 | US05-AC1 | UI: daftar dengan data valid (nama, WhatsApp 08..., email, password 8+ karakter) | Akun dibuat, masuk ke Kos Saya. Baris muncul di tabel `profiles` dengan WhatsApp `62...` | | |
| TP-041 | US05-AC2 | UI: daftar dengan email yang sudah terdaftar | Pesan "Email sudah terdaftar", akun tidak dibuat | | |
| TP-042 | US05-AC2 | UI: daftar dengan password 7 karakter | Pesan password minimal 8 karakter | | |
| TP-043 | US05-AC2 | UI: daftar dengan WhatsApp `12345` | Pesan nomor tidak valid | | |
| TP-044 | US05-AC3 | UI: masuk dengan email dan password benar | Halaman Kos Saya | | |
| TP-045 | US05-AC3 | UI: masuk dengan password salah, lalu dengan email tidak terdaftar | Pesan sama: "Email atau password salah" | | |
| TP-046 | US05-AC4 | UI: Keluar | Kembali ke mode pencari, menu pemilik hilang | | |
| TP-047 | US05-AC4 | UI: masuk, tutup paksa aplikasi, buka lagi | Masih login. Setelah Keluar lalu tutup dan buka: tidak login | | |
| TP-048 | US05-AC5 | UI: tanpa login, coba buka Kos Saya | Diarahkan ke Masuk | | |
| TP-049 | US05-AC1 | Unit: validator email, password, nama, WhatsApp | Test lulus | | |

## Slice 4: Kelola kos milik sendiri

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP-060 | US06-AC1 | UI (A): tambah kos lengkap | Tersimpan, tampil di Kos Saya dan beranda publik. `owner_id` = akun A di dashboard | | |
| TP-061 | US06-AC2 | UI (A): kosongkan nama lalu Simpan | Pesan per field, tidak tersimpan | | |
| TP-062 | US06-AC2 | UI (A): harga `0`, lalu `-5`, lalu `abc` | Ditolak, tidak tersimpan | | |
| TP-063 | US06-AC3 | UI (A): isi form, matikan internet, Simpan | Pesan gagal, isian form tetap ada. Nyalakan internet, Simpan ulang: berhasil tanpa data ganda | | |
| TP-064 | US06-AC3 | UI (A): ketuk Simpan dua kali cepat | Tombol nonaktif saat proses, hanya satu kos tersimpan | | |
| TP-065 | US06-AC4 | API: kirim INSERT ke tabel `kos` tanpa token (hanya anon key) | Ditolak (RLS) | | |
| TP-066 | US07-AC1 | UI (A): ubah harga Kos Melati | Tersimpan, terlihat di detail publik | | |
| TP-067 | US07-AC2 | UI (B): masuk sebagai B, buka Kos Saya | Kos Melati dan Anggrek tidak ada di daftar B | | |
| TP-068 | US07-AC2 | API (token B): PATCH kos milik A | Ditolak atau 0 baris berubah. Data A utuh di dashboard | | |
| TP-069 | US07-AC3 | UI (A): ubah harga menjadi kosong | Ditolak | | |
| TP-070 | US07-AC4 | UI (A): matikan "Tampilkan di pencarian" pada Melati | Hilang dari beranda tamu, tetap ada di Kos Saya A | | |
| TP-071 | US07-AC4 | API (token B): PATCH `owner_id` kos milik B menjadi id A, atau kos A menjadi B | Ditolak | | |
| TP-072 | US08-AC1 | UI (A): Hapus kos yang belum punya riwayat, setujui dialog | Hilang dari daftar publik dan Kos Saya | | |
| TP-073 | US08-AC2 | UI (A): Hapus lalu Batal | Kos tetap ada | | |
| TP-074 | US08-AC3 | API (token B): DELETE kos milik A | Ditolak atau 0 baris terhapus | | |
| TP-075 | US08-AC4 | UI (A): hapus kos yang sudah punya tagihan atau pengeluaran (uji setelah Slice 7 atau 8) | Ditolak dengan saran Nonaktifkan, data utuh | | |
| TP-076 | N03 | UI + API: ulangi uji ubah dan hapus dengan akun B melalui UI dan API | Keduanya gagal | | |

## Slice 5: Kamar dan ketersediaan (bonus)

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP-080 | US09-AC1 | UI (A): tambah kamar nomor 4 tanpa harga ke Melati | Tersimpan, harga mengikuti kos | | |
| TP-081 | US09-AC1 | UI (A): tambah kamar dengan harga khusus | Tersimpan dengan harga itu | | |
| TP-082 | US09-AC2 | UI (A): tambah kamar dengan nomor yang sudah ada di Melati | Ditolak, pesan nomor sudah dipakai. Nomor sama di kos lain boleh | | |
| TP-083 | US09-AC3 | UI (A): ubah satu kamar tersedia menjadi perawatan, lihat detail publik | Kamar tersedia berkurang satu | | |
| TP-084 | US09-AC3 | UI (A): jadikan semua kamar Melati perawatan | Detail publik "Penuh" | | |
| TP-085 | US09-AC4 | API (token B): INSERT, PATCH, dan DELETE kamar kos A | Semua ditolak | | |
| TP-086 | US09-AC5 | UI (A): ubah manual status kamar yang sedang dihuni | Ditolak | | |
| TP-087 | US09-AC5 | UI (A): hapus kamar yang punya riwayat penghuni | Ditolak dengan saran Perawatan | | |

## Slice 6: Penghuni (bonus)

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP-090 | US10-AC1 | UI (A): tambah penghuni ke kamar tersedia (nama, HP, tanggal masuk, deposit) | Tersimpan aktif, kamar menjadi terisi, label publik ikut berubah | | |
| TP-091 | US10-AC2 | UI (A): coba tambah penghuni ke kamar terisi atau perawatan | Kamar tidak tersedia di pilihan. Lewat API: ditolak (partial unique) | | |
| TP-092 | US10-AC3 | UI (A): tandai penghuni keluar dengan tanggal keluar | Status keluar, kamar tersedia, tagihan lama tetap terlihat | | |
| TP-093 | US10-AC4 | API tanpa token dan dengan token B: SELECT dari `penghuni` | Kosong atau ditolak | | |
| TP-094 | US10-AC5 | UI (A): nama kosong; HP `abc`; tanggal keluar lebih awal dari masuk; deposit negatif | Setiap kasus ditolak dengan pesan per field | | |

## Slice 7: Tagihan dan pembayaran (bonus)

Gunakan penghuni aktif dengan tagihan Rp1.000.000.

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP-100 | US11-AC1 | UI (A): Buat tagihan bulan ini untuk kos dengan 2 penghuni aktif, jatuh tempo tanggal 10 | 2 tagihan, jumlah sama dengan harga kamar (atau harga kos bila kosong) | | |
| TP-101 | US11-AC2 | UI (A): ulangi Buat tagihan untuk bulan yang sama | Tidak ada duplikat. Pesan: 0 dibuat, 2 sudah ada | | |
| TP-102 | US11-AC3 | UI (A): Buat tagihan di kos tanpa penghuni aktif | "Tidak ada penghuni aktif" | | |
| TP-103 | US11-AC4 | UI (A): periksa 4 kondisi: belum bayar sebelum jatuh tempo, bayar sebagian, lunas, belum bayar setelah jatuh tempo | Status Belum, Sebagian, Lunas, Terlambat | | |
| TP-104 | US11-AC5 | API (token B): SELECT dan INSERT tagihan untuk kos A | Kosong atau ditolak | | |
| TP-105 | US11-AC6 | UI (A): hapus tagihan tanpa pembayaran, lalu tagihan yang sudah dibayar | Yang pertama berhasil, yang kedua ditolak | | |
| TP-106 | US12-AC1 | UI (A): bayar Rp1.000.000 pada tagihan Rp1.000.000 | Sisa Rp0, Lunas | | |
| TP-107 | US12-AC2 | UI (A): bayar Rp400.000, lalu Rp600.000 | Setelah pertama: sisa Rp600.000, Sebagian. Setelah kedua: Lunas | | |
| TP-108 | US12-AC3 | UI (A): jumlah 0, negatif, lalu Rp2.000.000 pada tagihan Rp1.000.000 | Semua ditolak dengan pesan jelas | | |
| TP-109 | US12-AC3 | API (token A): INSERT pembayaran melebihi sisa | Ditolak oleh trigger database | | |
| TP-110 | US12-AC3 | API: dua INSERT hampir bersamaan yang jika dijumlahkan melebihi sisa | Salah satunya ditolak (tidak ada kelebihan bayar) | | |
| TP-111 | US12-AC4 | UI (A): tanggal pembayaran besok (WITA) | Ditolak. Uji juga tanggal hari ini pukul 22.00 WITA: diterima | | |
| TP-112 | US12-AC5 | UI (A): hapus pembayaran dengan konfirmasi | Sisa dan status dihitung ulang | | |
| TP-113 | G2 | UI (A): dari Kos Saya ke pencatatan pembayaran | Maksimal 5 ketukan | | |

## Slice 8: Pengeluaran dan laporan (bonus)

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP-120 | US13-AC1 | UI (A): catat pengeluaran listrik Rp150.000 tanggal hari ini | Tersimpan dan tampil di daftar | | |
| TP-121 | US13-AC2 | UI (A): jumlah 0 atau negatif, lalu kategori kosong | Ditolak | | |
| TP-122 | US13-AC3 | UI (A): ubah lalu hapus pengeluaran milik sendiri | Berhasil | | |
| TP-123 | US13-AC3 | API (token B): PATCH dan DELETE pengeluaran milik A | Ditolak | | |
| TP-124 | US13-AC4 | UI (A): catat pengeluaran di dua bulan dan dua kos, filter bulan dan kos | Daftar hanya yang sesuai | | |
| TP-125 | US14-AC1 | UI (A): buka laporan bulan berisi transaksi, pilih satu kos lalu Semua kos | Pemasukan, pengeluaran, selisih, tunggakan tampil. Semua kos = jumlah seluruh kos A | | |
| TP-126 | US14-AC2 | UI (A): pilih bulan tanpa transaksi | Semua Rp0 dan "Belum ada transaksi" | | |
| TP-127 | US14-AC3 | Hitung manual dari data uji (contoh: bayar 1jt, 400rb di bulan ini, pengeluaran 150rb) lalu bandingkan | Angka sama persis. Selisih negatif tampil sebagai rugi | | |
| TP-128 | US14-AC3 | Uji batas bulan: pembayaran tanggal 1 dan tanggal terakhir bulan | Masuk ke bulan yang benar (WITA) | | |
| TP-129 | US14-AC4 | UI (A dan B bergantian): B punya transaksi sendiri | Laporan A tidak memuat angka B | | |
| TP-130 | US14-AC5 | UI (A): mode pesawat lalu buka laporan | Pesan gagal dan tombol Coba lagi | | |
| TP-131 | G3 | UI (A): buka laporan dengan 100 pembayaran dan 100 pengeluaran | Tampil kurang dari 3 detik | | |

## Uji NFR dan keamanan

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP-140 | N01 | Dashboard Supabase: periksa setiap tabel di `public` | RLS aktif di semua tabel | | |
| TP-141 | N02, G5 | Telusuri repo dan riwayat commit untuk `service_role`, `eyJ`, `.env`, URL proyek asli | Tidak ada temuan | | |
| TP-142 | N02 | Jalankan aplikasi tanpa `--dart-define` | Layar "Konfigurasi belum diisi", tidak crash | | |
| TP-143 | N04 | Matikan internet di tiap layar utama | Tidak ada crash. Pesan dan Coba lagi tampil | | |
| TP-144 | N06 | Buka beranda dengan 100 kos pada 4G | Tampil kurang dari 3 detik | | |
| TP-145 | N07 | Periksa semua layar publik dan respons API tanpa token | Tidak ada data penghuni, tagihan, pembayaran, pengeluaran. Tidak ada KTP atau foto yang tersimpan | | |
| TP-146 | N08 | Periksa tipe kolom uang di Supabase | Semua `bigint`, tidak ada desimal | | |
| TP-147 | N09 | Uji tanggal di sekitar pukul 23.00 sampai 01.00 WITA (atau simulasi) | "Hari ini" mengikuti WITA di aplikasi dan database | | |
| TP-148 | N10, G4 | `flutter analyze` dan `flutter test` | Bersih dan lulus. Nama test memuat ID AC | | |
| TP-149 | N11 | Pasang APK di Android 8.0 atau lebih baru | Berjalan normal | | |

## Smoke test setelah rilis (Tahap 7)

| ID | AC terkait | Langkah | Hasil yang diharapkan | Hasil nyata | Lulus |
| --- | --- | --- | --- | --- | --- |
| TP-150 | Rilis | Unduh APK dari halaman GitHub Releases, pasang di HP | Terpasang dan terbuka | | |
| TP-151 | Rilis | Buka daftar kos pada APK release | Data tampil dari **Supabase produksi** (membuktikan izin INTERNET ada) | | |
| TP-152 | US15-AC1 | Buka About di APK | NIM dan Nama tampil | | |
| TP-153 | Rilis | Jalankan alur: daftar atau masuk, tambah kos, lihat di beranda | Berjalan dari awal sampai akhir | | |
| TP-154 | N02 | Periksa repository | Tidak ada `.env` atau key | | |
| TP-155 | Rilis | Dashboard Supabase | Proyek dalam keadaan aktif (tidak terjeda) | | |

## Catatan temuan agen (Prompt 13)

Isi setelah agen mengaudit kode. Cek sendiri setiap temuan sebelum bertindak.

| Temuan agen | Benar? (cek sendiri) | Tindakan |
| --- | --- | --- |
| | | |
