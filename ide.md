# Ide: KosFinder

KosFinder adalah aplikasi Android untuk dua hal: membantu orang menemukan kos, dan membantu pemilik kos mengelola kosnya (kamar, penghuni, tagihan, uang masuk dan keluar) dalam satu aplikasi.

## Pengguna

- **Pencari kos**: mahasiswa atau masyarakat yang mencari kos di sekitar kampus. Tidak perlu login untuk melihat dan mencari.
- **Pemilik kos**: orang yang punya satu atau beberapa kos. Perlu daftar dan login. Satu akun boleh punya banyak kos.

## Masalah

- Informasi kos tersebar di media sosial, grup WhatsApp, dan dari mulut ke mulut. Pencari sulit membandingkan harga, fasilitas, dan tahu kamar masih ada atau tidak.
- Pemilik mencatat penghuni dan uang di buku, chat WhatsApp, atau Excel yang berserakan. Akibatnya: tunggakan terlupa, cicilan sulit dilacak, ketersediaan kamar tidak pernah diperbarui, dan pemilik tidak tahu untung atau rugi tiap bulan.

## Yang diharapkan bisa dilakukan

**Pencari**
- Melihat daftar kos dan membuka detailnya (harga, fasilitas, alamat, kamar tersedia).
- Mencari berdasarkan nama, alamat, atau area, tanpa peduli huruf besar atau kecil.
- Menyaring berdasarkan harga maksimal, tipe (putra, putri, campur), dan fasilitas.
- Menghubungi pemilik lewat WhatsApp dari halaman detail.

**Pemilik**
- Daftar, masuk, dan keluar.
- Menambah, mengubah, dan menghapus kos MILIKNYA SENDIRI. Boleh menyembunyikan kos dari pencarian publik tanpa menghapusnya.
- Mendata kamar di tiap kos (nomor, harga, status tersedia, terisi, atau perawatan).
- Mendata penghuni: siapa menempati kamar mana, tanggal masuk, deposit, dan tanggal keluar.
- Membuat tagihan sewa bulanan untuk semua penghuni aktif sekaligus.
- Mencatat pembayaran sewa, termasuk cicilan. Melihat tagihan mana yang lunas, sebagian, belum, atau terlambat.
- Mencatat pengeluaran kos (listrik, air, internet, kebersihan, perbaikan, gaji, dan lainnya).
- Melihat laporan bulanan: total uang masuk, total pengeluaran, selisih (untung atau rugi), dan total tunggakan.

## Aturan bisnis awal (dari sudut pandang pemilik)

- Semua uang dalam Rupiah bulat, tanpa sen.
- Tagihan dibuat per bulan, satu tagihan per penghuni per bulan.
- Pembayaran boleh dicicil, tetapi total pembayaran tidak boleh melebihi tagihan.
- Satu kamar hanya boleh dihuni satu penghuni aktif pada satu waktu.
- Data penghuni dan keuangan bersifat rahasia: hanya pemilik kos itu yang boleh melihat.
- Kos yang sudah punya riwayat keuangan tidak boleh hilang begitu saja. Cukup disembunyikan.
- "Hari ini" dihitung menurut waktu Bali (WITA).

## Batasan

- Aplikasi Android, dibuat dengan Flutter. Backend Supabase (database, login, aturan akses RLS).
- Seluruh tampilan berbahasa Indonesia.
- Waktu pengerjaan terbatas. Yang paling penting: daftar dan detail kos, pencarian dan filter, login pemilik, serta kelola kos milik sendiri. Fitur kamar, penghuni, tagihan, pembayaran, pengeluaran, dan laporan dikerjakan setelahnya, secara bertahap.

## Yang TIDAK dibuat di versi pertama

- Pembayaran online atau payment gateway (pembayaran hanya dicatat manual oleh pemilik).
- Chat di dalam aplikasi (kontak lewat WhatsApp saja).
- Ulasan dan rating.
- Rekomendasi AI.
- Verifikasi identitas pemilik atau penghuni, termasuk menyimpan KTP.
- Upload foto.
- Peta.
- Notifikasi atau pengingat tagihan otomatis.
- Denda keterlambatan dan bunga.
- Akun untuk penghuni (portal penghuni) dan akun staf atau penjaga kos.
- Ekspor laporan ke PDF atau Excel.
- Aplikasi iOS dan web.
