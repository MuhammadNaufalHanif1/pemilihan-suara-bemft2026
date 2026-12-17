# Hitung Suara BEM FT UMK 2027

Web penghitung suara dengan login panitia, data tersimpan di Supabase, dan export PDF/Excel.
Frontend statis (HTML + JS), cocok untuk GitHub Pages.

## Setup Supabase
1. Buat project baru di https://supabase.com.
2. Buka **SQL Editor**, tempel isi `schema.sql`, lalu **Run**.
3. **Authentication → Sign In / Providers → Email**: matikan **Allow new users to sign up** supaya hanya akun buatan Anda yang bisa masuk.
4. **Authentication → Users → Add user**: buat akun panitia (centang auto-confirm).
5. Jadikan satu akun sebagai admin (SQL Editor):
   `insert into public.admins (user_id) select id from auth.users where email = 'EMAIL_ADMIN@contoh.com';`
6. **Project Settings → API**: salin *Project URL* dan *anon public key* ke `config.js`.

## Deploy ke GitHub Pages
1. Buat repository baru, unggah `index.html`, `config.js`, `schema.sql`, `README.md`.
2. **Settings → Pages → Deploy from a branch → main / (root)**.
3. Buka URL `https://USERNAME.github.io/NAMA-REPO/`.
4. Di Supabase, **Authentication → URL Configuration**, isi *Site URL* dengan URL tersebut.

## Cara pakai
- **Input**: isi nama TPS, tekan +1 pada paslon. Tombol −1 untuk koreksi. Beberapa operator bisa input bersamaan.
- **Dashboard**: total, persentase, rekap per TPS, riwayat, DPT/partisipasi, export PDF dan Excel.
- **Reset** (khusus admin): menghapus seluruh suara. Gunakan hanya sebelum pemilihan dimulai.

## Keamanan
- Anon key boleh publik; yang melindungi data adalah RLS di `schema.sql`.
- Jangan pernah menaruh `service_role` key di repository.
- Suara hanya bisa ditambah (ledger). Koreksi dicatat sebagai −1, bukan menimpa data.
