# Rancangan Penyimpanan Data QuizLearn

Versi ini menyimpan data di penyimpanan lokal HP (shared_preferences, format JSON),
sehingga aplikasi langsung bisa dipakai tanpa server.

## Kunci `users` (peta: id huruf kecil -> data akun)
| Field    | Tipe   | Keterangan                       |
|----------|--------|----------------------------------|
| nama     | String | Nama lengkap siswa               |
| id       | String | Email atau username              |
| password | String | Kata sandi                       |

Akun admin bawaan: id `admin`, password `admin123`, field tambahan `peran` = `admin`
(akun siswa memakai `peran` = `siswa`).

## Kunci `user_aktif`
Berisi id akun yang sedang login (dihapus saat Logout).

## Kunci `hasil_kuis` (daftar hasil)
| Field    | Tipe   | Keterangan                          |
|----------|--------|-------------------------------------|
| userId   | String | id akun (huruf kecil)               |
| nama     | String | Nama siswa                          |
| kategori | String | Nama kategori kuis                  |
| skor     | int    | Nilai 0-100                         |
| benar    | int    | Jumlah jawaban benar                |
| total    | int    | Jumlah soal                         |
| tanggal  | String | Waktu pengerjaan (ISO 8601)         |

## Kunci `bank_soal` (daftar kategori beserta soalnya)
| Field    | Tipe   | Keterangan                                   |
|----------|--------|----------------------------------------------|
| id       | String | Kode kategori                                |
| nama     | String | Nama kategori                                |
| ikonKey  | String | Kunci ikon kategori                          |
| soal     | List   | Daftar soal pada kategori tersebut           |

Setiap item `soal`: `pertanyaan` (String), `opsi` (4 String), `jawabanBenar` (int 0-3),
`pembahasan` (String). Isi awal diambil dari `lib/data/bank_soal.dart`, selanjutnya
dikelola admin lewat menu Kelola Soal (`services/soal_service.dart`: tambah, ubah, hapus).

## Rencana pengembangan: Firebase
Jika nanti ingin memakai Firebase (sesuai rencana LKPD), koleksi yang disarankan:
`users/{uid}`, `kategori/{id}/soal/{id}`, dan `hasil/{id}`. Cukup ganti isi
`services/auth_service.dart` dan `services/quiz_service.dart`; halaman tidak perlu diubah.
