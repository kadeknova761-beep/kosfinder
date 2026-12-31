# AGENTS.md: Aturan Kerja Agen untuk KosFinder

Dokumen ini dibaca agen AI di setiap sesi. Jika ada konflik antara dokumen, urutan yang menang: `docs/PRD.md`, lalu `docs/ARCHITECTURE.md`, lalu `docs/TASKS.md`, lalu file ini. Jika konflik tidak bisa diselesaikan, **berhenti dan tanya SE**. Jangan menebak.

## 1. Konteks proyek

KosFinder: aplikasi Android (Flutter) untuk pencari kos (tanpa login) dan pemilik kos (login). Pemilik mengelola kos, kamar, penghuni, tagihan, pembayaran, pengeluaran, dan laporan. Backend: Supabase (Postgres, Auth, RLS).

Dokumen acuan:
- `docs/input/ide.md`: ide awal dari SE.
- `docs/PRD.md`: story (USxx), acceptance criteria (USxx-ACy), NFR (Nxx).
- `docs/ARCHITECTURE.md`: komponen, database, konfigurasi, rilis.
- `docs/TASKS.md`: daftar task (Txx) dan status.
- `docs/test-plan.md`: skenario uji dari AC.

Peran: SE memutuskan **apa** dan menyetujui. Agen mengerjakan **bagaimana** sesuai dokumen.

## 2. Cara kerja

1. **Satu task per permintaan.** Kerjakan hanya task yang disebut SE (contoh: "Kerjakan T07").
2. **Jangan mengubah file di luar daftar "file boleh diubah" pada task.** Jika perlu file lain, berhenti dan minta izin.
3. **Rencanakan dulu untuk perubahan besar** (lebih dari 3 file, atau menyentuh database). Tulis rencana singkat, tunggu persetujuan.
4. **Pilih solusi paling sederhana** yang memenuhi AC. Tidak ada abstraksi, pola, atau fitur "untuk jaga-jaga".
5. **Jangan menambah package** di `pubspec.yaml` tanpa persetujuan SE. Package yang diizinkan hanya yang tercantum di ARCHITECTURE.md.
6. **Jangan menambah fitur** yang tidak ada di PRD. Jika menemukan hal ambigu atau kasus yang terlewat, **kembali ke PRD** (tanya SE), jangan memperbaiki diam-diam di kode.
7. **Jangan menjalankan SQL ke Supabase.** Agen hanya menulis file di `supabase/migrations/`. SE yang menjalankannya di SQL Editor.
8. **Jangan mengubah migrasi yang sudah dijalankan.** Perubahan skema = file migrasi baru (`00N_nama.sql`).
9. **Jangan mengubah sistem komputer** (PATH, install SDK, hapus file di luar folder project) tanpa persetujuan SE. Jelaskan perintahnya dulu.
10. Jika error yang sama muncul dua kali berturut-turut, **berhenti**, jelaskan penyebab dengan bahasa sederhana, tunggu arahan. Jangan berputar-putar.

## 3. Teknologi dan konvensi

- Flutter (Dart, null safety), state management **Provider**, backend **supabase_flutter**. Navigasi dengan `Navigator` bawaan.
- Pola: **Screen -> Provider -> Repository -> Supabase**. Screen tidak boleh memanggil Supabase langsung. Provider tidak membuat query.
- Repository didefinisikan sebagai `abstract class`, implementasi Supabase terpisah, agar Provider bisa diuji dengan fake manual.
- Struktur folder dan nama file ikut ARCHITECTURE.md. File `snake_case.dart`, kelas `PascalCase`.
- **Uang** selalu `int` (Rupiah bulat). Dilarang `double` untuk uang. Format tampilan lewat `lib/core/utils/format.dart`.
- **Tanggal**: gunakan zona WITA lewat util di `format.dart`. Jangan memakai `DateTime.now()` mentah untuk logika "hari ini".
- Teks UI berbahasa Indonesia. Pesan error spesifik dan ramah, tanpa kode teknis mentah.
- Setiap operasi jaringan harus punya state loading, kosong, dan gagal (dengan tombol Coba lagi). Tombol simpan nonaktif saat proses.
- Tanpa `dynamic` yang tidak perlu, tanpa `print` di kode akhir.
- Test diberi nama dengan ID AC, contoh: `test('US03-AC1: pencarian tidak peka huruf besar kecil', ...)`.

## 4. Keamanan (tidak boleh dilanggar)

- **Tidak ada key, password, atau token** di kode, README, test, komentar, chat, atau riwayat commit.
- `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dibaca dari `--dart-define` (lewat `lib/core/config/env.dart`). Contoh di README memakai **nilai palsu**.
- Kunci `service_role` **tidak pernah** dipakai di aplikasi.
- Hak akses ditegakkan dengan **Row Level Security** dan constraint di database. Menyembunyikan tombol di UI bukan keamanan.
- Jangan membuat file `.env` yang masuk git. `.gitignore` harus memuat `.env` dan `.env.json`.
- Jika agen melihat key tertulis di tempat yang salah, **laporkan ke SE saat itu juga**.

## 5. Git

- **Satu task atau satu dokumen, satu commit.** Commit hanya **setelah SE menyatakan setuju**.
- Pesan commit memuat ID. Contoh: `T07: filter harga (US04-AC1)`, `docs: tambah PRD`, `db: migrasi 002 penghuni`.
- Branch `main`. Push setelah commit.
- Dilarang memasukkan APK, `build/`, atau file rahasia ke repository.

## 6. Definition of Done (task dianggap selesai bila semua benar)

1. Perilaku sesuai AC yang disebut di task.
2. `flutter analyze` bersih (nol masalah).
3. `flutter test` lulus, termasuk test baru untuk logika yang dibuat.
4. Aplikasi dijalankan di device atau emulator dan jalur utama task dicoba.
5. Tidak ada file di luar daftar task yang berubah.
6. Tidak ada key atau data rahasia di perubahan.
7. Laporan akhir agen ditulis singkat berisi: apa yang dibuat, hasil analyze dan test, dan **apa yang belum diuji**.
8. SE sudah mencoba sendiri sesuai AC dan menyatakan setuju. Baru setelah itu commit.

## 7. Format laporan agen

Jawab ringkas. Tampilkan hanya yang berubah. Gunakan urutan:
1. Ringkasan (maksimal 3 kalimat).
2. File yang berubah (nama dan fungsi satu baris).
3. Hasil `flutter analyze` dan `flutter test`.
4. Cara SE mencobanya di aplikasi.
5. Belum diuji, risiko, atau pertanyaan.

## 8. Hemat kuota

- Baca hanya file yang disebut di task. Jangan memindai seluruh repository.
- Jangan mencetak ulang file utuh bila hanya beberapa baris berubah.
- Mulai percakapan baru di setiap tahap. Dokumen di `docs/` adalah ingatan, bukan riwayat chat.

## 9. Identitas (wajib tampil di aplikasi)

Halaman About menampilkan: `2415051117 - Kadek Nova Krisna Putra` (US15).
