# PRD: KosFinder

Versi: 0.1 (draf untuk review SE) · Tanggal: 19 Nov 2026 · Sumber: `docs/input/ide.md`

Catatan panjang: worksheet membatasi PRD 2 halaman untuk scope 4 slice. Scope di sini diperluas ke 8 slice sesuai permintaan, jadi dokumen lebih panjang. Slice 1 sampai 4 adalah **inti wajib**. Slice 5 sampai 8 adalah **tambahan bertahap** dan boleh dipotong dari bawah bila waktu atau kuota habis.

## 1. Masalah dan tujuan terukur

**Masalah.** Info kos tersebar dan sulit dibandingkan. Pemilik mencatat penghuni dan uang secara terpisah-pisah, sehingga tunggakan terlupa dan untung rugi tidak diketahui.

**Tujuan (bisa diukur):**

| ID | Tujuan |
| --- | --- |
| G1 | Pencari dari layar utama sampai detail kos hasil filter harga dalam maksimal 4 ketukan. |
| G2 | Pemilik yang sudah login mencatat satu pembayaran dalam maksimal 5 ketukan. |
| G3 | Laporan bulanan tampil dalam kurang dari 3 detik (data uji: 100 pembayaran, 100 pengeluaran). |
| G4 | 100% AC Slice 1 sampai 4 lulus, termasuk uji dua akun (nol kebocoran data antar pemilik). |
| G5 | Nol key atau password di repository dan riwayat commit. |

## 2. Pengguna

| Pengguna | Login | Kebutuhan utama |
| --- | --- | --- |
| Pencari kos | Tidak | Melihat, mencari, menyaring, membuka detail, menghubungi pemilik. |
| Pemilik kos | Ya (email dan password) | Mengelola kos, kamar, penghuni, tagihan, pembayaran, pengeluaran, laporan. Semua akun terdaftar adalah pemilik. Tidak ada peran lain. |

## 3. Scope versi 1

**Masuk:**

| Slice | Isi | Status |
| --- | --- | --- |
| 1 | Daftar kos, detail kos, tombol WhatsApp, halaman About | Wajib |
| 2 | Pencarian dan filter | Wajib |
| 3 | Daftar, login, logout pemilik | Wajib |
| 4 | Tambah, ubah, hapus, dan nonaktifkan kos milik sendiri | Wajib |
| 5 | Kamar dan ketersediaan | Bonus |
| 6 | Penghuni | Bonus |
| 7 | Tagihan bulanan dan pembayaran (termasuk cicilan) | Bonus |
| 8 | Pengeluaran dan laporan keuangan bulanan | Bonus |

**TIDAK masuk:** pembayaran online, chat, ulasan dan rating, rekomendasi AI, verifikasi identitas dan penyimpanan KTP, upload foto, peta, notifikasi atau pengingat otomatis, denda dan bunga, akun penghuni atau staf, ekspor PDF atau Excel, iOS dan web, pindah kamar penghuni (keluar lalu daftarkan ulang), perubahan jumlah tagihan setelah dibuat (hapus lalu buat ulang selama belum ada pembayaran).

## 4. Persyaratan non-fungsional (NFR)

| ID | Kategori | Persyaratan (bisa diuji) |
| --- | --- | --- |
| N01 | Keamanan | Row Level Security aktif di semua tabel schema `public`. Tabel tanpa policy tidak bisa diakses. |
| N02 | Keamanan | Tidak ada key, password, atau file `.env` di repository dan riwayat commit. URL dan anon key dibaca dari `--dart-define`. `service_role` tidak pernah dipakai di aplikasi. |
| N03 | Keamanan | Hak akses **ditegakkan di backend**. Permintaan langsung ke API dengan token pemilik B untuk mengubah, menghapus, atau membaca data privat pemilik A harus ditolak, walaupun tombolnya disembunyikan di UI. |
| N04 | Keandalan | Setiap operasi jaringan menangani gagal: tanpa internet aplikasi tidak crash, menampilkan pesan dan tombol Coba lagi. Tombol simpan nonaktif selama proses agar tidak terkirim ganda. |
| N05 | Kemudahan pakai | Antarmuka berbahasa Indonesia. Uang tampil `Rp2.000.000`. Tanggal tampil `19 Nov 2026`. Pesan validasi muncul per field dan menyebut apa yang salah. Area sentuh minimal 48 dp. |
| N06 | Performa | Daftar dimuat 20 item per halaman. Layar daftar tampil kurang dari 3 detik pada jaringan 4G dengan 100 kos. |
| N07 | Privasi | Data penghuni, tagihan, pembayaran, dan pengeluaran hanya bisa dilihat pemilik kos tersebut. Aplikasi tidak menyimpan KTP atau foto. Nomor WhatsApp pemilik tampil publik pada kos aktif, dengan pemberitahuan di form daftar. |
| N08 | Integritas uang | Semua nominal bertipe bilangan bulat Rupiah, tanpa desimal. Pembayaran tidak boleh melebihi sisa tagihan, dijaga di database, bukan hanya di form. |
| N09 | Waktu | "Hari ini" memakai WITA (Asia/Makassar) di aplikasi dan database. |
| N10 | Kualitas | `flutter analyze` bersih. `flutter test` lulus. Nama test memuat ID AC, misalnya `US03-AC1`. |
| N11 | Kompatibilitas | Berjalan di Android 8.0 ke atas. |

## 5. User story dan acceptance criteria

Format AC: Given / When / Then. Setiap story punya minimal 2 AC, termasuk kasus negatif.

### Slice 1: Daftar dan detail kos (wajib)

**US01.** Sebagai pencari kos, saya ingin melihat daftar kos tanpa login, agar saya bisa membandingkan pilihan dengan cepat.
- **US01-AC1** Given ada kos aktif di database, When pencari membuka aplikasi tanpa login, Then daftar kos tampil (nama, area, tipe, harga per bulan, label ketersediaan) 20 item per halaman dengan opsi muat lagi.
- **US01-AC2** Given belum ada kos aktif, When daftar dibuka, Then tampil pesan "Belum ada kos", bukan layar kosong.
- **US01-AC3** Given koneksi internet mati, When daftar dibuka, Then tampil pesan gagal dimuat dan tombol Coba lagi, aplikasi tidak crash.
- **US01-AC4** Given sebuah kos berstatus nonaktif, When pencari melihat daftar, Then kos itu tidak tampil.

**US02.** Sebagai pencari kos, saya ingin membuka detail kos dan menghubungi pemiliknya lewat WhatsApp, agar saya bisa bertanya atau survei.
- **US02-AC1** Given daftar tampil, When pencari mengetuk sebuah kos, Then detail tampil: nama, alamat, area, tipe, harga, fasilitas, deskripsi, jumlah kamar tersedia, nama pemilik.
- **US02-AC2** Given kos punya kamar dan semuanya tidak tersedia, When detail dibuka, Then label "Penuh" tampil. Given kos belum punya data kamar, Then tampil "Ketersediaan belum diisi" (bukan "Penuh").
- **US02-AC3** Given pencari sedang membuka detail kos yang lalu dihapus pemilik, When pencari menyegarkan atau kembali, Then tampil pesan "Kos tidak ditemukan", tidak crash.
- **US02-AC4** Given detail tampil, When pencari mengetuk Hubungi lewat WhatsApp, Then WhatsApp terbuka ke nomor pemilik dengan pesan awal berisi nama kos.
- **US02-AC5** Given WhatsApp tidak terpasang atau gagal dibuka, When tombol diketuk, Then tampil pesan yang jelas, aplikasi tidak crash.

**US15.** Sebagai dosen penilai, saya ingin melihat identitas mahasiswa di halaman About, agar kepemilikan karya jelas.
- **US15-AC1** Given aplikasi berjalan, When halaman About dibuka dari menu, Then tampil teks `2415051117 - Kadek Nova Krisna Putra` dan versi aplikasi.
- **US15-AC2** Given pengguna belum login, When membuka About, Then halaman tetap bisa dibuka.

### Slice 2: Pencarian dan filter (wajib)

**US03.** Sebagai pencari kos, saya ingin mencari berdasarkan kata kunci, agar menemukan kos di area yang saya mau.
- **US03-AC1** Given ada kos di Singaraja, When pencari mengetik "singaraja" lalu "Singaraja", Then hasil keduanya sama. Pencarian mencocokkan nama, alamat, atau area.
- **US03-AC2** Given tidak ada kos yang cocok, When pencarian dijalankan, Then tampil "Tidak ada kos yang cocok" dan tombol Reset.
- **US03-AC3** Given kata kunci berisi karakter khusus (`%`, `_`, koma, kurung) atau hanya spasi, When pencarian dijalankan, Then karakter diperlakukan apa adanya, tidak ada error, dan spasi saja dianggap tanpa kata kunci.

**US04.** Sebagai pencari kos, saya ingin menyaring berdasarkan harga, tipe, dan fasilitas, agar hasil sesuai anggaran dan kebutuhan.
- **US04-AC1** Given kos Rp900.000, Rp2.000.000, dan Rp2.500.000, When filter harga maksimal Rp2.000.000, Then dua kos pertama tampil dan kos Rp2.500.000 tidak (batas tepat Rp2.000.000 ikut tampil).
- **US04-AC2** Given pencari mengisi harga minimal lebih besar dari harga maksimal, When filter diterapkan, Then ditolak dengan pesan, hasil tidak berubah.
- **US04-AC3** Given pencari memilih tipe dan beberapa fasilitas, When filter diterapkan, Then hanya kos bertipe itu yang memiliki SEMUA fasilitas terpilih yang tampil.
- **US04-AC4** Given kata kunci dan filter aktif bersamaan, When keduanya diterapkan, Then hasil memenuhi keduanya. Tombol Reset mengembalikan ke daftar penuh.

### Slice 3: Login pemilik (wajib)

**US05.** Sebagai pemilik kos, saya ingin daftar, masuk, dan keluar, agar hanya saya yang bisa mengelola kos saya.
- **US05-AC1** Given pengguna mengisi nama, nomor WhatsApp, email, dan password (minimal 8 karakter) yang valid, When menekan Daftar, Then akun dibuat dan pengguna masuk ke halaman Kos Saya.
- **US05-AC2** Given email sudah terdaftar, atau password kurang dari 8 karakter, atau nomor WhatsApp tidak valid, When menekan Daftar, Then tampil pesan spesifik dan akun tidak dibuat.
- **US05-AC3** Given kredensial benar, When Masuk, Then halaman Kos Saya tampil. Given kredensial salah, Then tampil "Email atau password salah" tanpa menyebut mana yang salah.
- **US05-AC4** Given pemilik sudah login, When menekan Keluar, Then kembali ke mode pencari dan menu pemilik tidak bisa diakses. When aplikasi dibuka ulang tanpa Keluar, Then sesi tetap login.
- **US05-AC5** Given pengguna belum login, When mencoba membuka Kos Saya, Then diarahkan ke halaman Masuk.

### Slice 4: Kelola kos milik sendiri (wajib)

**US06.** Sebagai pemilik, saya ingin menambah kos, agar kos saya bisa ditemukan pencari.
- **US06-AC1** Given pemilik login, When mengisi nama, alamat, area, tipe, harga, fasilitas lalu Simpan, Then kos tersimpan atas nama akun itu dan tampil di Kos Saya serta daftar publik.
- **US06-AC2** Given field wajib kosong, atau harga bukan angka, atau harga nol atau negatif, When Simpan, Then validasi menolak dan data tidak tersimpan.
- **US06-AC3** Given koneksi gagal saat Simpan, When proses selesai, Then tampil pesan gagal dan isian form tidak hilang.
- **US06-AC4** Given permintaan tambah kos dikirim ke API tanpa login, When diproses, Then ditolak oleh backend (N03).

**US07.** Sebagai pemilik, saya ingin mengubah kos milik saya, agar informasinya tetap benar.
- **US07-AC1** Given pemilik login, When mengubah data kos miliknya, Then perubahan tersimpan dan terlihat di detail publik.
- **US07-AC2** Given pemilik B login, When mencoba mengubah kos milik A (lewat UI atau API langsung), Then ditolak backend dan data tidak berubah.
- **US07-AC3** Given data tidak valid, When Simpan, Then ditolak seperti US06-AC2.
- **US07-AC4** Given pemilik mengubah status Tampilkan di pencarian menjadi nonaktif, When pencari membuka daftar, Then kos itu tidak tampil, tetapi tetap tampil di Kos Saya milik pemiliknya. Given pemilik mencoba mengubah pemilik kos ke akun lain lewat API, Then ditolak.

**US08.** Sebagai pemilik, saya ingin menghapus kos milik saya, agar kos yang sudah tidak ada tidak tampil lagi.
- **US08-AC1** Given pemilik membuka kosnya, When menekan Hapus dan menyetujui dialog konfirmasi, Then kos hilang dari daftar publik dan Kos Saya.
- **US08-AC2** Given dialog konfirmasi tampil, When pemilik menekan Batal, Then kos tidak terhapus.
- **US08-AC3** Given pemilik B, When mencoba menghapus kos milik A (UI atau API), Then ditolak backend.
- **US08-AC4** Given kos punya riwayat keuangan (tagihan atau pengeluaran), When pemilik menghapus, Then ditolak dengan pesan yang menyarankan Nonaktifkan, dan data tetap utuh.

### Slice 5: Kamar dan ketersediaan (bonus)

**US09.** Sebagai pemilik, saya ingin mendata kamar dan statusnya, agar pencari tahu kamar yang masih kosong.
- **US09-AC1** Given pemilik membuka kosnya, When menambah kamar (nomor, harga opsional, status), Then kamar tersimpan. Harga kosong berarti memakai harga kos.
- **US09-AC2** Given nomor kamar sudah ada di kos yang sama, When Simpan, Then ditolak dengan pesan nomor sudah dipakai.
- **US09-AC3** Given kos punya 3 kamar dengan 2 tersedia, When pemilik mengubah satu kamar menjadi perawatan, Then detail publik menampilkan 1 tersedia. Given semua kamar tidak tersedia, Then tampil "Penuh".
- **US09-AC4** Given pemilik B, When mencoba menambah, mengubah, atau menghapus kamar milik kos A, Then ditolak backend.
- **US09-AC5** Given kamar sedang dihuni penghuni aktif, When pemilik mengubah statusnya secara manual atau menghapusnya, Then ditolak. Given kamar punya riwayat penghuni lama, When dihapus, Then ditolak dengan saran ubah ke Perawatan.

### Slice 6: Penghuni (bonus)

**US10.** Sebagai pemilik, saya ingin mendata penghuni dan kamarnya, agar saya tahu siapa menempati apa.
- **US10-AC1** Given ada kamar berstatus tersedia, When pemilik menambah penghuni (nama, nomor HP opsional, tanggal masuk, deposit) ke kamar itu, Then penghuni tersimpan berstatus aktif dan kamar otomatis menjadi terisi.
- **US10-AC2** Given kamar sudah terisi atau perawatan, When penghuni baru ditambahkan ke kamar itu, Then ditolak. Satu kamar hanya punya satu penghuni aktif.
- **US10-AC3** Given penghuni aktif, When pemilik menandainya keluar dengan tanggal keluar, Then status menjadi keluar, kamar kembali tersedia, dan riwayat tagihan tetap ada.
- **US10-AC4** Given pencari atau pemilik lain, When mencoba membaca data penghuni lewat UI atau API, Then tidak ada data yang dikembalikan (N07).
- **US10-AC5** Given nama kosong, atau nomor HP tidak valid, atau tanggal keluar lebih awal dari tanggal masuk, atau deposit negatif, When Simpan, Then ditolak dengan pesan per field.

### Slice 7: Tagihan dan pembayaran (bonus)

**US11.** Sebagai pemilik, saya ingin membuat tagihan sewa bulanan sekaligus, agar tidak mengetik satu per satu.
- **US11-AC1** Given kos punya penghuni aktif, When pemilik memilih bulan dan tanggal jatuh tempo lalu Buat tagihan, Then satu tagihan dibuat per penghuni aktif dengan jumlah = harga kamar (atau harga kos bila kosong).
- **US11-AC2** Given tagihan bulan itu sudah pernah dibuat, When dijalankan lagi, Then tidak ada duplikat dan tampil berapa tagihan dibuat dan berapa yang sudah ada.
- **US11-AC3** Given kos tidak punya penghuni aktif, When Buat tagihan, Then tampil "Tidak ada penghuni aktif".
- **US11-AC4** Given tagihan ada, When pemilik membuka daftar tagihan, Then tiap tagihan menampilkan status: Lunas (sisa nol), Terlambat (sisa lebih dari nol dan lewat jatuh tempo), Sebagian (sudah dibayar sebagian), atau Belum.
- **US11-AC5** Given pemilik B, When mencoba melihat atau membuat tagihan untuk kos A, Then ditolak atau kosong.
- **US11-AC6** Given tagihan belum punya pembayaran, When dihapus, Then berhasil. Given sudah punya pembayaran, Then ditolak.

**US12.** Sebagai pemilik, saya ingin mencatat pembayaran sewa termasuk cicilan, agar sisa tagihan selalu jelas.
- **US12-AC1** Given tagihan Rp1.000.000, When pemilik mencatat pembayaran Rp1.000.000, Then sisa Rp0 dan status Lunas.
- **US12-AC2** Given tagihan Rp1.000.000, When mencatat Rp400.000, Then sisa Rp600.000 dan status Sebagian (atau Terlambat bila lewat jatuh tempo). When mencatat Rp600.000 berikutnya, Then Lunas.
- **US12-AC3** Given jumlah nol, negatif, atau melebihi sisa tagihan, When Simpan, Then ditolak oleh backend dengan pesan jelas (N08).
- **US12-AC4** Given tanggal pembayaran di masa depan menurut WITA, When Simpan, Then ditolak.
- **US12-AC5** Given pembayaran salah input, When pemilik menghapusnya dengan konfirmasi, Then sisa dan status dihitung ulang.

### Slice 8: Pengeluaran dan laporan (bonus)

**US13.** Sebagai pemilik, saya ingin mencatat pengeluaran kos, agar biaya operasional terpantau.
- **US13-AC1** Given pemilik login, When mencatat pengeluaran (kos, tanggal, kategori, jumlah, keterangan), Then tersimpan dan tampil di daftar.
- **US13-AC2** Given jumlah nol atau negatif, atau kategori kosong, When Simpan, Then ditolak.
- **US13-AC3** Given pengeluaran milik sendiri, When diubah atau dihapus, Then berhasil. Given milik pemilik lain, Then ditolak backend.
- **US13-AC4** Given pengeluaran di beberapa bulan dan kos, When pemilik memilih bulan dan kos, Then daftar hanya menampilkan yang sesuai.

**US14.** Sebagai pemilik, saya ingin laporan keuangan bulanan, agar tahu untung rugi dan tunggakan.
- **US14-AC1** Given ada transaksi, When pemilik memilih bulan dan kos (atau Semua kos), Then tampil total pemasukan (pembayaran yang diterima pada bulan itu), total pengeluaran, selisih, dan total tunggakan.
- **US14-AC2** Given bulan tanpa transaksi, When laporan dibuka, Then semua angka Rp0 dan tampil "Belum ada transaksi".
- **US14-AC3** Given data uji yang dihitung manual, When laporan dibuka, Then angkanya sama persis. Selisih negatif tampil jelas sebagai rugi.
- **US14-AC4** Given pemilik B memiliki transaksi sendiri, When pemilik A membuka laporan, Then data B tidak ikut terhitung.
- **US14-AC5** Given koneksi gagal, When laporan dibuka, Then tampil pesan gagal dan tombol Coba lagi.

## 6. Keputusan dan asumsi yang perlu dikonfirmasi SE

Nilai di kolom Default dipakai sampai SE menjawab lain.

| No | Pertanyaan | Default |
| --- | --- | --- |
| Q1 | Perlu konfirmasi email saat daftar? | Tidak (dimatikan di Supabase) agar demo lancar. |
| Q2 | Pemasukan dihitung kapan? | Saat uang diterima (tanggal pembayaran), bukan saat tagihan dibuat. |
| Q3 | Tunggakan dihitung per kapan? | Per hari ini: jumlah sisa tagihan yang sudah lewat jatuh tempo. |
| Q4 | Harga kamar boleh berbeda dari harga kos? | Boleh. Kosong berarti ikut harga kos. |
| Q5 | Boleh menghapus pembayaran tanpa jejak audit? | Boleh dengan konfirmasi. Jejak audit di luar scope v1. |
| Q6 | Satu pemilik boleh punya banyak kos? | Ya. |
| Q7 | Periode tagihan selain bulanan? | Tidak. Hanya bulanan. |
| Q8 | Nomor WhatsApp pemilik wajib diisi? | Wajib, format Indonesia (08 atau 62). |
