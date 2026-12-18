# Panduan Lanjutan MedQueue (Angel)

Kerjakan berurutan. Terminal = terminal VS Code (PowerShell), folder `C:\Projects\medqueue`.

## Posisimu sebelum ini

| Bagian | Status di GitHub (`dev`) |
|---|---|
| Database, helper, login, register | sudah |
| Update profil, ganti password | sudah |
| CRUD dokter | sudah |
| Jadwal, booking, antrean, pasien, statistik | belum, ADA di zip |
| Aplikasi Flutter | belum, ADA di zip |

## Langkah 1. Cek Flutter

```
flutter doctor
```

Kalau muncul "not recognized", pasang dulu:
1. Flutter SDK: https://docs.flutter.dev/get-started/install (pilih Windows). Pakai versi stable terbaru.
2. Android Studio: https://developer.android.com/studio
3. Android Studio > More Actions > SDK Manager > tab SDK Tools > centang **Android SDK Command-line Tools** > Apply.
4. Android Studio > Device Manager > Create Device > pilih Pixel > download system image > Finish.
5. Tutup dan buka lagi VS Code, lalu:

```
flutter doctor --android-licenses
flutter doctor
```

Jawab `y` untuk semua lisensi. Tanda berhasil: **Flutter** dan **Android toolchain** centang hijau.

Aktifkan juga Developer Mode Windows (dibutuhkan plugin Flutter):

```
start ms-settings:developers
```

## Langkah 2. Siapkan branch

```
cd C:\Projects\medqueue
git status
```

Kalau ada file yang belum di-commit (misalnya `schedules/create.php` buatanmu), simpan dulu supaya tidak hilang:

```
git stash -u
```

Lalu:

```
git checkout dev
git pull
git checkout -b feature/lengkapi-semua
```

## Langkah 3. Buat proyek Flutter

Lakukan ini SEBELUM mengekstrak zip.

```
cd C:\Projects\medqueue\app
flutter create --project-name medqueue --platforms android,web .
flutter pub add http provider table_calendar intl shared_preferences
cd ..
```

Tanda berhasil: di `app` muncul folder `android`, `lib`, `web`, dan file `pubspec.yaml`.

## Langkah 4. Masukkan semua kode

Download `medqueue_lanjutan.zip` (biasanya masuk folder Downloads), lalu:

```
Expand-Archive -Path "$env:USERPROFILE\Downloads\medqueue_lanjutan.zip" -DestinationPath C:\Projects\medqueue -Force
```

`-Force` menimpa file lama. Itu memang disengaja.

### Letak file

| Folder | Isi |
|---|---|
| `backend/schedules/` | read, create, update, delete, validate |
| `backend/appointments/` | create (booking), cancel, read |
| `backend/queues/` | read (tiket), update_status |
| `backend/patients/` | read, create, update |
| `backend/dashboard/` | stats |
| `backend/helpers/response.php` | diperbarui: zona waktu WIB, header token untuk Chrome, error jadi JSON |
| `database/medqueue.sql` | jadwal contoh mulai HARI INI |
| `app/lib/main.dart` | pintu masuk aplikasi |
| `app/lib/core/` | warna, alamat server, format tanggal |
| `app/lib/models/` | bentuk data |
| `app/lib/services/` | pemanggil API |
| `app/lib/providers/` | penghubung layar dan service |
| `app/lib/widgets/` | kalender, kartu dokter, tiket, form |
| `app/lib/screens/auth/` | login, register |
| `app/lib/screens/patient/` | beranda, booking, konfirmasi, hasil, tiket, riwayat |
| `app/lib/screens/admin/` | statistik, antrean, booking, dokter, jadwal, pasien |
| `app/lib/screens/profile_screen.dart` | edit profil, password, keluar |
| `app/android/app/src/debug/AndroidManifest.xml` | izin internet dan http |

## Langkah 5. Server dan database

1. Buka `C:\xamppp\xampp-control.exe`, Start **Apache** dan **MySQL**.
2. Buka http://localhost/phpmyadmin > **Import** > pilih `C:\Projects\medqueue\database\medqueue.sql` > **Go**.

**Perhatian:** import ulang menghapus semua data di database `medqueue` dan menggantinya dengan data contoh. Ini perlu karena jadwal contoh yang lama sudah lewat tanggalnya. Kalau ada data yang mau disimpan, Export dulu.

3. Klik dua kali `scripts\deploy_backend.bat`.
4. Buka http://localhost/medqueue_api/ping.php. Harus muncul `"db":"connected"`.

## Langkah 6. Jalankan aplikasi

Nyalakan emulator (Android Studio > Device Manager > tombol play), lalu:

```
cd C:\Projects\medqueue\app
flutter analyze
flutter run
```

Run pertama bisa lama (5 sampai 15 menit). Kalau ada baris `error` dari `flutter analyze`, salin teksnya dan kirim ke Claude. Baris `info` boleh diabaikan.

**Kalau emulator terlalu berat**, pakai Chrome:

```
flutter run -d chrome
```

**Atau HP asli lewat kabel USB** (tidak perlu WiFi). Aktifkan USB debugging di HP, lalu:

```
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:8080 tcp:80
flutter run --dart-define=BASE_URL=http://localhost:8080/medqueue_api
```

## Langkah 7. Uji alur demo

Akun: `pasien1` / `pasien123` dan `admin` / `admin123`.

| No | Lakukan | Hasil yang benar |
|---|---|---|
| 1 | Login pasien, tab Booking, pilih hari ini, pilih dokter, Konfirmasi | Muncul nomor A001 |
| 2 | Booking jadwal yang sama lagi | Ditolak "sudah booking" |
| 3 | Keluar, login admin, tab Antrean, tekan Panggil | Status "Dipanggil" |
| 4 | Tekan Selesai | Status "Selesai" |
| 5 | Tab Statistik | Selesai = 1 |
| 6 | Data > Kelola Dokter, tambah dokter | Muncul di daftar |
| 7 | Hapus dokter yang punya jadwal | Ditolak dengan pesan |
| 8 | Data > Kelola Jadwal, tambah jadwal | Muncul di kalender pasien |
| 9 | Data > Data Pasien, tambah walk-in, cari namanya | Ketemu |
| 10 | Login pasien, booking, buka tiket, Batalkan | Status "Dibatalkan", kuota kembali |
| 11 | Profil > ubah nama dan password | Tersimpan |

Antrean admin hanya menampilkan booking **hari ini**.

## Langkah 8. Simpan ke GitHub

```
cd C:\Projects\medqueue
git add .
git commit -m "feat: lengkapi backend dan aplikasi Flutter"
git push -u origin feature/lengkapi-semua
```

Buka GitHub > **Compare & pull request** > pastikan **base: dev** > **Create pull request** > **Merge**. Lalu:

```
git checkout dev
git pull
```

Setelah semua uji lolos dan mau dipakai demo, buat Pull Request lagi dari `dev` ke `main`.

## Langkah 9. Kirim ke grup

```
Guys, MedQueue di branch dev sudah lengkap, tinggal dicoba.
Jangan lanjut kerjakan bagian lama dulu supaya tidak bentrok.
Kalau sudah ada kode di laptop, kabari aku sebelum pull.

1. git clone https://github.com/angelllombu/medqueue.git   (kalau belum punya)
   cd medqueue
   git checkout dev
   git pull
2. XAMPP: Start Apache dan MySQL
3. phpMyAdmin > Import > database/medqueue.sql > Go
4. Dari folder medqueue:
   robocopy backend C:\xampp\htdocs\medqueue_api /MIR /XD postman
5. Tes http://localhost/medqueue_api/ping.php
6. cd app
   flutter pub get
   flutter run        (atau: flutter run -d chrome)

Akun: pasien1 / pasien123 dan admin / admin123
Ada error: kirim screenshot ke grup.
```

## Tambahan: tes endpoint baru di Postman (opsional)

Login dulu supaya token terisi.

| Request | Body |
|---|---|
| GET `{{baseUrl}}/schedules/read.php` | - |
| POST `{{baseUrl}}/schedules/create.php` (admin) | `{"doctor_id":1,"date":"2026-12-20","time":"09:00","quota":5}` |
| POST `{{baseUrl}}/schedules/update.php` (admin) | `{"id":1,"doctor_id":1,"date":"2026-12-20","time":"09:00","quota":8}` |
| POST `{{baseUrl}}/schedules/delete.php` (admin) | `{"id":1}` |
| POST `{{baseUrl}}/appointments/create.php` (pasien) | `{"schedule_id":1}` |
| GET `{{baseUrl}}/appointments/read.php` | - |
| POST `{{baseUrl}}/appointments/cancel.php` | `{"appointment_id":1}` |
| GET `{{baseUrl}}/queues/read.php?appointment_id=1` | - |
| POST `{{baseUrl}}/queues/update_status.php` (admin) | `{"appointment_id":1,"status":"called"}` |
| GET `{{baseUrl}}/patients/read.php?search=` (admin) | - |
| POST `{{baseUrl}}/patients/create.php` (admin) | `{"name":"Walk In","phone":"081234567899"}` |
| GET `{{baseUrl}}/dashboard/stats.php` (admin) | - |

## Kalau error

| Gejala | Solusi |
|---|---|
| "Tidak bisa menghubungi server" | Apache hijau? `ping.php` jalan? Sudah `deploy_backend.bat`? |
| Kalender kosong | Import ulang `medqueue.sql` |
| "Building with plugins requires symlink support" | Aktifkan Developer Mode (Langkah 1), run lagi |
| `flutter devices` tidak menampilkan emulator | Nyalakan emulator dulu dari Device Manager |
| Build aneh setelah ganti file | `flutter clean`, `flutter pub get`, `flutter run` |
| Apache tidak mau Start | Port 80 dipakai program lain, klik Netstat di XAMPP |
