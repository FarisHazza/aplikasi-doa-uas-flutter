# Kumpulan Doa Harian

**Doa Berdasarkan Situasi & Kategori · UAS Pemrograman Mobile**

Faris Hazza · 250605110193 · Kelas B  
Teknik Informatika, Fakultas Sains dan Teknologi, UIN Maulana Malik Ibrahim Malang

Aplikasi Flutter ini membantu pengguna menemukan dan membaca doa harian. Pengguna yang sudah ingat judul atau terjemahan dapat mencarinya langsung di beranda. Pengguna yang baru tahu situasinya dapat memilih kategori, misalnya perjalanan, kemudian membuka bacaan yang dibutuhkan.

Proyek ini melanjutkan [aplikasi UTS](https://github.com/FarisHazza/aplikasi-doa-uts-flutter). Nama paket Dart tetap `aplikasi_doa_uts` agar impor tetap konsisten. Folder kerja UAS bernama `aplikasi_doa_uas` dan ID instalasi Android memakai `com.example.aplikasi_doa_uas` agar kedua versi dapat dipasang berdampingan.

## Fitur yang dipertahankan dari UTS

- Daftar doa daring dengan nomor, judul, teks Arab rata kanan dan cuplikan arti.
- Pencarian langsung berdasarkan judul atau terjemahan, lengkap dengan tombol hapus.
- Halaman Detail Doa yang dapat digulir untuk membaca teks Arab, transliterasi Latin dan arti.
- Indikator pemuatan, ikon muat ulang, tarik untuk menyegarkan dan tombol **Coba Lagi**.

## Fitur UAS dan alur navigasi

1. Dari **Kumpulan Doa Harian**, ketuk **Jelajahi Kategori**. Pintasan ini tetap tersedia jika permintaan data beranda gagal.
2. Di **Jelajahi Kategori**, ketik *perjalanan*. Daftar menampilkan nama grup dan jumlah bacaan hasil pengelompokan data EQuran.id.
3. Pilih **Doa Perjalanan** untuk membuka **Doa per Kategori**. Cari bacaan berdasarkan judul, arti atau tag di dalam grup tersebut.
4. Buka **Doa Naik Kendaraan** untuk membaca detail. Gulir untuk melihat arti dan keterangan jika tersedia. Bila Latin atau arti kosong, aplikasi memberi keterangan dan tetap menampilkan teks Arab.
5. Tekan panah kembali untuk menelusuri halaman sebelumnya. Kata pencarian tetap tersimpan sepanjang halaman tersebut masih ada dalam tumpukan navigasi.

| Beranda | Jelajahi Kategori | Doa per Kategori | Detail Doa |
| --- | --- | --- | --- |
| <img src="docs/01-beranda.png" width="190" alt="Beranda UAS"> | <img src="docs/02-kategori.png" width="190" alt="Kategori dari EQuran.id"> | <img src="docs/03-bacaan.png" width="190" alt="Daftar Doa Perjalanan"> | <img src="docs/04-detail.png" width="190" alt="Detail bacaan"> |

Pratinjau dihasilkan oleh renderer Flutter saat pengujian widget dengan salinan respons API. Gambar tambahan mencakup [beranda UTS](docs/00-uts.png), [pemuatan](docs/05-memuat.png), [simulasi HTTP 503](docs/06-gagal.png) dan [hasil pencarian](docs/07-pencarian.png).

## Menjalankan di Android Studio pada Windows

Gunakan Flutter dengan Dart yang memenuhi `^3.13.2`, Android Studio, Android SDK, serta emulator Android atau ponsel dengan USB debugging. Versi uji kode adalah Flutter 3.47.2 dan Dart 3.13.2. Internet diperlukan untuk mengambil bacaan.

1. Di File Explorer, ekstrak ZIP ke folder baru, misalnya `D:\FlutterProjects`. Jika mengunduh melalui GitHub, nama folder hasil ekstraksi bisa berakhiran `-main`.
2. Di Android Studio pilih **File > Open**, kemudian pilih **folder yang langsung berisi** `pubspec.yaml`, `lib` dan `android`. Jangan membuka folder `android` saja. Proyek lengkap ini sudah memiliki konfigurasi Flutter.
3. Buka **Terminal** di Android Studio dan jalankan perintah berikut dari folder tersebut.

```powershell
flutter --version
flutter pub get
flutter devices
```

4. Jalankan emulator lewat **Device Manager** atau sambungkan ponsel. Pilih target Android di bagian atas Android Studio, buka `lib/main.dart` dan tekan **Run**. Untuk menjalankan dari Terminal, gunakan `flutter run` dan pilih Android jika muncul beberapa perangkat. Contoh jika ID dari `flutter devices` adalah `emulator-5554`, jalankan `flutter run -d emulator-5554`.
5. Jika Terminal tidak mengenali perintah `flutter` dan SDK berada di `D:\flutter`, gunakan `D:\flutter\bin\flutter.bat pub get` dan `D:\flutter\bin\flutter.bat run`. Untuk memeriksa konfigurasi gunakan `flutter doctor`.

Izin `android.permission.INTERNET` sudah tercantum pada manifest utama. Aplikasi menggunakan HTTPS. Jika muncul pesan koneksi, periksa jaringan dan ulangi dari halaman yang bermasalah.

## Struktur dan tanggung jawab berkas

| Lokasi | Fungsi |
| --- | --- |
| [lib/main.dart](lib/main.dart) dan [lib/tema.dart](lib/tema.dart) | Menjalankan aplikasi, menetapkan tema Material 3 dan mendaftarkan rute `/kategori`. |
| [lib/pages/halaman_daftar_doa.dart](lib/pages/halaman_daftar_doa.dart) | Beranda UTS dan pintasan kategori dengan `Navigator.pushNamed`. |
| [lib/pages/halaman_kategori.dart](lib/pages/halaman_kategori.dart) | Halaman UAS pertama. Menampilkan, menghitung dan memfilter grup dari server. |
| [lib/pages/halaman_isi_kategori.dart](lib/pages/halaman_isi_kategori.dart) | Halaman UAS kedua. Menerima objek `KategoriDoa` dan menyaring bacaan secara lokal. |
| [lib/pages/halaman_detail_doa.dart](lib/pages/halaman_detail_doa.dart) | Detail bersama untuk kedua sumber bacaan. |
| [lib/models/doa.dart](lib/models/doa.dart) | `Doa.fromJson` dan `Doa.dariEQuran` memetakan dua format JSON. `KategoriDoa.kelompokkan` mengelompokkan bacaan berdasarkan `grup`. |
| [lib/services/doa_api.dart](lib/services/doa_api.dart) | Permintaan GET, batas waktu 12 detik, validasi HTTP dan JSON serta pesan galat. |
| [lib/widgets/koleksi_daring.dart](lib/widgets/koleksi_daring.dart) | `FutureBuilder<List<Doa>>`, kolom pencarian dan muat ulang untuk dua halaman daring. |
| [lib/widgets/komponen.dart](lib/widgets/komponen.dart) | Kolom cari, kartu, pesan dan navigasi ke detail. |
| `assets/fonts/` | Font Arab lokal dan lisensi. |
| `test/` dan [tool/cek_api.dart](tool/cek_api.dart) | Tes otomatis terkontrol dan pemeriksaan dua server secara langsung. |

## Teknologi dan dependensi

Seluruh dependensi dari [pubspec.yaml](pubspec.yaml) UTS dipertahankan. Tidak ada paket pihak ketiga baru.

| Komponen | Alasan penggunaan |
| --- | --- |
| Flutter, Dart dan Material 3 | Antarmuka, navigasi, pengelolaan status serta komponen asinkron bawaan. |
| `http: ^1.6.0` | GET asinkron ke dua API. `MockClient` dari paket yang sama menyediakan respons terkontrol untuk pengujian. |
| `dart:convert` dan `dart:async` | Membaca UTF-8 dan JSON serta menangani batas waktu. Keduanya termasuk pustaka Dart. |
| `cupertino_icons: ^1.0.8` | Dependensi bawaan proyek UTS yang dipertahankan. Antarmuka baru memakai ikon Material. |
| `flutter_test` dan `flutter_lints: ^6.0.0` | Menguji model, layanan, widget dan navigasi serta memeriksa kualitas kode. |
| Noto Naskh Arabic | Font lokal untuk teks Arab yang didaftarkan pada blok `flutter`. [Lisensi OFL](assets/fonts/OFL.txt). |

## Pengambilan data

- [Doa Doa API](https://doa-doa-api-ahmadramadhan.fly.dev/api) memasok daftar beranda dengan kolom `id`, `doa`, `ayat`, `latin` dan `artinya`.
- [API Doa EQuran.id](https://equran.id/api/doa) memasok data kategori melalui `data`. Kolom yang digunakan meliputi `id`, `grup`, `nama`, `ar`, `tr`, `idn`, `tentang` dan `tag`. Lihat [dokumentasi](https://equran.id/apidev/doa) dan [ketentuan EQuran.id](https://equran.id/terms).

Layanan memeriksa HTTP 200 dan mendekode UTF-8. Untuk EQuran.id, layanan juga memeriksa `status == 'success'`. Data dikonversi menjadi objek Dart. Pengelompokan mengikuti urutan pertama grup dari server sehingga jumlah kategori tidak dikunci di kode.

Setiap halaman daring memulai permintaan di `initState` dan menyimpan `Future`. Selama menunggu, indikator pemuatan tampil. Jika berhasil, halaman menampilkan daftar atau keterangan bahwa data kosong. Jika gagal, pengguna dapat mencoba lagi. Mencari, membuka detail dan kembali tidak mengirim ulang permintaan. Pengguna dapat memuat ulang data secara manual.

## Pengujian

```powershell
flutter analyze
flutter test
dart run tool/cek_api.dart
```

Dua perintah pertama memeriksa kode dan menjalankan 15 pengujian otomatis setelah dependensi tersedia. Perintah terakhir memeriksa kedua API melalui internet dan menampilkan jumlah bacaan yang diperoleh. Jumlahnya dapat berubah. Lihat [skenario dan hasil pengujian](docs/PENGUJIAN.md) untuk membedakan tes otomatis, pemeriksaan server dan uji perangkat Android.

### Hasil pengujian pada 17 Desember 2026

Analisis Flutter selesai tanpa temuan. Tujuh tes model dan layanan serta delapan tes widget lulus. Pada Infinix X6739 dengan Android 14, kedua halaman detail dapat dibuka dan tombol kembali membawa pengguna ke daftar asal. Setelah koneksi internet dipulihkan, tombol **Coba Lagi** memuat kembali daftar kategori.

Data di beranda dan kategori berasal dari layanan berbeda. Saat diuji, API harian menyediakan 37 doa, sedangkan EQuran.id menyediakan 227 bacaan dalam 44 kategori. Pencarian “per” menghasilkan 3 kategori dengan 16 bacaan. Pencarian “perja” menyisakan 1 kategori dengan 10 bacaan.
