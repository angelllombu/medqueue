# Panduan: MedQueue final (SQLite + tampilan sesuai PPT)

Sesuai PPT: Flutter + Dart + SQLite (sqflite), data lokal, tanpa internet.
**Tidak perlu lagi:** XAMPP, phpMyAdmin, Postman, `deploy_backend.bat`, alamat IP.
Folder `backend` dan `database` TIDAK dipakai aplikasi (biarkan saja atau hapus belakangan).

Terminal = terminal VS Code. Kerjakan berurutan.

## Yang baru di versi ini (sesuai PPT slide 5 dan 8)
- Warna persis dari PPT: Navy #123C69, Blue #2878A8, Teal #55B9B0, Pale #EAF5F8.
- Alur booking 3 layar seperti PPT: **Appointment Calendar** (tombol View Schedule), **Select a Doctor** (tombol Select Schedule), **Tiket Antrean** (bar Status: Waiting).
- Kalender: huruf hari M S S R K J S, tanggal terpilih lingkaran teal, tanggal tersedia hijau muda, penuh kuning, tidak ada jadwal abu-abu.
- Kartu dokter: lingkaran "+", nama, spesialisasi, jam teal. Tiket: nomor besar, GENERAL PRACTICE, jam WIB.
- Kalau kamu sudah mengedit tampilan sendiri di folder lib, salin dulu: `Copy-Item C:\Projects\medqueue\app\lib C:\Projects\lib_backup -Recurse`. Zip ini menimpa seluruh folder lib.

## Langkah 1. Hentikan aplikasi yang sedang jalan
Di Android Studio klik **Stop (kotak merah)**, atau di terminal VS Code tekan `q`.

## Langkah 2. Ganti package
```
cd C:\Projects\medqueue\app
flutter pub add sqflite path crypto
flutter pub remove http
```
Berhasil kalau muncul "Changed ... dependencies!" tanpa tulisan merah.

## Langkah 3. Masukkan kode baru
Download `medqueue_final.zip` dari chat, simpan di Downloads, lalu:
```
cd C:\Projects\medqueue
Expand-Archive -Path "$env:USERPROFILE\Downloads\medqueue_final.zip" -DestinationPath C:\Projects\medqueue -Force
Remove-Item app\lib\services\api_service.dart, app\lib\core\constants.dart
```
Dua file terakhir adalah sisa versi server dan harus dihapus. Kalau muncul "Cannot find path", berarti sudah tidak ada, abaikan.

## Langkah 4. Cek kode
```
cd app
flutter analyze
```
Berhasil kalau tidak ada baris `error`. Baris `info` boleh diabaikan. Kalau ada `error`, salin teksnya ke Claude.

## Langkah 5. Jalankan di emulator
Aplikasi ini **hanya bisa di Android** (emulator atau HP). Jangan pilih Chrome atau Windows.

1. Android Studio > Device Manager > tombol ▶ pada emulator.
2. Di bar atas Android Studio pilih emulator itu, pastikan sebelahnya **main.dart**, klik **Run ▶**.
   Atau di terminal: `flutter run`.
3. Run pertama bisa 5 sampai 15 menit.

Akun bawaan: `pasien1` / `pasien123` dan `admin` / `admin123`.

## Langkah 6. Uji alur demo

| No | Lakukan | Hasil benar |
|---|---|---|
| 1 | Login pasien1, tab Booking, pilih tanggal hijau, Pilih dokter, Konfirmasi | Muncul nomor A001 |
| 2 | Lihat Beranda | Kunjungan berikutnya muncul |
| 3 | Booking jadwal yang sama lagi | Ditolak "sudah booking" |
| 4 | Profil > Keluar, login admin, tab Antrean (hanya hari ini), Panggil | Status Dipanggil |
| 5 | Tekan Selesai | Status Selesai |
| 6 | Tab Statistik | Angka sesuai |
| 7 | Data > Kelola Dokter > tambah | Muncul |
| 8 | Hapus dokter yang punya jadwal | Ditolak dengan pesan |
| 9 | Data > Kelola Jadwal > tambah | Muncul di kalender pasien |
| 10 | Data > Data Pasien > tambah walk-in, cari | Ketemu |
| 11 | Login pasien, buka tiket, Batalkan | Status Dibatalkan, kuota kembali |

Jadwal contoh dibuat otomatis untuk 7 hari ke depan. Kalau semua jadwal sudah lewat, saat aplikasi dibuka jadwal contoh dibuat lagi. Hari ke-4 kuotanya 1, supaya mudah mencoba status "penuh" (merah).

## Reset data ke awal
Data tersimpan di HP/emulator. Untuk mengosongkan: tekan lama ikon aplikasi di emulator > App info > Storage > **Clear storage**, atau uninstall lalu Run lagi.

## Langkah 7. Simpan ke GitHub
```
cd C:\Projects\medqueue
git add .
git commit -m "feat: aplikasi MedQueue dengan SQLite sesuai proposal"
git push -u origin feature/lengkapi-semua
```
Buka GitHub > Compare & pull request > base: **dev** > Create pull request > Merge. Lalu `git checkout dev` dan `git pull`.

## Untuk teman
```
git clone https://github.com/angelllombu/medqueue.git     (atau git pull kalau sudah)
cd medqueue
git checkout dev
cd app
flutter pub get
flutter run
```
Masing-masing punya database sendiri di emulatornya, jadi tidak perlu IP atau server. Data tidak tersinkron antar perangkat. Itu memang sesuai catatan di PPT (prototipe satu perangkat).

## Beda kecil dengan PPT
- Tabel `patients` punya satu kolom tambahan `user_id`, supaya aplikasi tahu pasien mana yang sedang login. Kolom lain sama persis dengan PPT.
- Kartu dokter menampilkan satu jam mulai, bukan rentang (08.00 - 11.00). Rentang butuh kolom jam selesai di tabel `schedules`.
