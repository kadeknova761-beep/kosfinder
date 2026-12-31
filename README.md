# KosFinder

Aplikasi Android (Flutter + Supabase) untuk mencari kos dan mengelola kos milik sendiri.

## Cara Menjalankan

Gunakan `--dart-define` untuk mengisi URL dan anon key Supabase (contoh di bawah memakai **nilai palsu**):

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://contoh-proyek.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=contoh-anon-key-palsu
```

Jika dijalankan tanpa `--dart-define`, aplikasi akan menampilkan layar **Konfigurasi belum diisi**.

## Cara Build APK Rilis

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://contoh-proyek.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=contoh-anon-key-palsu
```
