# SiSKA — Sistem Informasi SKAPAT

Aplikasi administrasi sekolah SMKN 4 Soppeng berbasis Flutter dan Supabase.

## Menjalankan di Windows / Antigravity IDE

1. Pasang Flutter stable, Android Studio/Android SDK, dan Java 17.
2. Clone repository dan buka foldernya di Antigravity IDE.
3. Karena platform Android belum digenerate di repository ini, jalankan sekali: flutter create --platforms=android .
4. Jalankan flutter pub get.
5. Salin `.env.example` menjadi `.env` di folder utama proyek.
6. Isi `SUPABASE_URL` dengan URL proyek Supabase dan `SUPABASE_ANON_KEY` dengan Publishable Key proyek. File `.env` sudah diabaikan Git dan tidak akan dikirim ke repository.
7. Jalankan aplikasi dengan PowerShell:

   `./run_siska.ps1`

   Skrip tersebut otomatis menyertakan parameter `--dart-define` saat menjalankan `flutter run`, sehingga Anda tidak perlu mengetik parameter konfigurasi setiap kali.

8. Untuk membuat APK release, jalankan:

   `flutter build apk --release --dart-define=SUPABASE_URL=https://PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=PUBLISHABLE_KEY`

Gunakan Publishable Key dari Supabase. Jangan pernah memasukkan `service_role` key atau Secret Key ke aplikasi mobile atau repository.

## Menyiapkan database

Migrasi SQL di supabase/migrations harus ditinjau dan dijalankan berurutan setelah backup database:
- 202612260000_base_schema.sql (baseline idempotent)
- 202612260001_auth_pengguna_mapping.sql
- 202612260002_rls_and_indexes.sql
- 202612260003_scope_access_policies.sql

Skema dasar berasal dari supabase/skema.sql pada repository sumber. Migrasi baru bersifat tambahan dan tidak menghapus tabel/data lama.

## Menyiapkan akun pengguna

Registrasi publik sengaja tidak disediakan. Operator membuat akun di Supabase Auth, menyiapkan baris public.pengguna, lalu menghubungkan keduanya ke public.auth_pengguna. Contoh SQL oleh admin tepercaya:

    insert into public.auth_pengguna(auth_user_id, pengguna_id)
    values ('UUID_AUTH_USER', 'UUID_PENGGUNA');

Untuk akun siswa, isi public.siswa.pengguna_id dengan ID public.pengguna terkait. Pastikan email Auth terverifikasi dan pengguna.aktif bernilai true.

## Fitur fondasi saat ini

- Login email/password dengan pemetaan Auth ke profil sekolah.
- Dashboard menu berdasarkan peran.
- Scan QR melalui kamera aplikasi (tanpa galeri).
- Validasi QR, GPS radius 50 meter, penolakan mock location dan akurasi GPS buruk.
- Pencatatan presensi ke tabel awal.
- Migrasi RLS tambahan, indeks, dan relasi akun siswa.

## Batasan sebelum produksi

Validasi geofence di perangkat bukan kontrol anti-kecurangan yang kuat karena perangkat klien dapat dimodifikasi. Untuk produksi, pindahkan pemeriksaan lokasi/QR dan pencatatan presensi ke Supabase Edge Function tepercaya, gunakan QR dinamis bertanda tangan dan berumur pendek, serta audit semua perubahan. Edge Function kirim-presensi-ortu harus dibuat dan diuji terpisah. Modul jurnal, B/A/S/I/H, rapor, BK, ekspor, dan notifikasi belum selesai.
