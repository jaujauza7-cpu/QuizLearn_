# QuizLearn - Aplikasi Quiz Siswa SMK Informatika CBI (Flutter, Android + Web)

## Cara mendapatkan APK TANPA install Flutter (pakai GitHub Actions)
1. Buat akun GitHub (gratis) lalu buat repository baru, misalnya `quizlearn`.
2. Upload SEMUA isi folder ini (termasuk folder `.github`) ke repository tersebut.
   Di halaman repo: Add file > Upload files, tarik semua isi folder, lalu Commit.
   (Pastikan folder tersembunyi `.github/workflows/build-apk.yml` ikut terupload.)
3. Buka tab **Actions**. Workflow **Build APK** berjalan otomatis (sekitar 5-10 menit).
   Jika tidak jalan: pilih Build APK > Run workflow.
4. Setelah centang hijau, klik run tersebut, lalu di bagian **Artifacts** unduh `QuizLearn-APK`.
5. Ekstrak zip-nya, kirim `app-release.apk` ke HP, buka, izinkan "Instal dari sumber tidak dikenal", instal.

## Tampil di browser (GitHub Pages)
1. Di repo GitHub: **Settings > Pages > Build and deployment > Source: GitHub Actions** (cukup sekali).
2. Jalankan ulang workflow (Actions > Build APK dan Web > Run workflow).
3. Setelah selesai, alamat web muncul di job **deploy-web**, biasanya
   `https://<username>.github.io/<nama-repo>/`. Buka lewat Chrome di HP atau laptop.

## Akun
- Admin (kelola soal): username `admin`, password `admin123`
- Siswa: daftar sendiri lewat tombol Register

## Fitur admin: Kelola Soal
Login sebagai admin, lalu buka tab **Kelola Soal** di navigasi bawah:
- Tambah / edit / hapus **kategori** kuis
- Tambah / edit / hapus **soal** (pertanyaan, 4 pilihan, jawaban benar, pembahasan)
- Tombol restore di pojok kanan atas: kembalikan ke soal bawaan
Perubahan langsung terlihat di menu Kuis Sekolah milik siswa.

## Jika Flutter sudah terpasang
```
flutter create --platforms=android,web .
flutter pub get
flutter run            # atau: flutter run -d chrome  (tampil di browser)
                       # atau: flutter build apk --release
```

## Struktur
- `lib/main.dart`, `lib/theme.dart`
- `lib/pages/` splash, login, home, beranda, kategori, quiz, hasil, pembahasan, profil, riwayat, tentang sekolah, kelola soal, daftar soal, form soal
- `lib/components/` kartu kategori, opsi jawaban, timer, tombol, header, kartu nilai
- `lib/models/` user, kategori, soal, hasil
- `lib/services/` auth_service, quiz_service, soal_service (CRUD soal)
- `lib/data/bank_soal.dart` bank soal bawaan (data awal)
- `database/` rancangan penyimpanan data
