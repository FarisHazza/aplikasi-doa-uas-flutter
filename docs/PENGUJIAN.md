# 2.4 Pengujian aplikasi

Pemeriksaan pada 17 Desember 2026 menggunakan Flutter 3.47.2 dan Dart 3.13.2 di Linux. Analisis statis selesai tanpa temuan. Sebanyak 15 tes otomatis lulus. Kompilasi aset dan kode Flutter untuk target Android ARM64 melalui `flutter build bundle --target-platform android-arm64` berhasil. Aplikasi juga dijalankan pada Infinix X6739 dengan Android 14 (API 34). Pengamatan dan konfirmasi penguji tercantum di bawah.

## Model dan layanan

Jalankan `flutter test test/doa_api_test.dart`. Ketujuh tes ini menggunakan respons terkontrol. A06 mempersingkat batas waktu uji. Batas waktu aplikasi tetap 12 detik.

| ID | Langkah | Hasil yang diamati | Status |
| --- | --- | --- | --- |
| A01 | Ambil daftar UTS dengan GET. | URL, ID, teks Arab, Latin dan pencarian sesuai data uji. | Lulus |
| A02 | Baca respons EQuran.id. | Tiga entri menjadi dua grup. Urutan, tag dan teks opsional sesuai. | Lulus |
| A03 | Kirim HTTP 503 ke dua layanan. | Keduanya memberi pesan HTTP 503 sebelum membaca JSON. | Lulus |
| A04 | Kirim JSON rusak, status gagal, bentuk salah dan kolom wajib kosong. | Layanan menolak respons tidak valid dan memberi pesan format data. | Lulus |
| A05 | Putuskan koneksi melalui klien uji. | Pesan meminta pengguna memeriksa koneksi internet. | Lulus |
| A06 | Tahan respons melewati batas waktu uji 15 milidetik. | Permintaan berhenti menunggu. Pesan batas waktu muncul. | Lulus |
| A07 | Kirim daftar kosong yang valid. | Layanan mengembalikan daftar kosong tanpa galat. | Lulus |

## Widget dan navigasi

Jalankan `flutter test test/widget_test.dart`. Kode widget aplikasi dijalankan dengan `MockClient`, sehingga kondisi gangguan server dapat diulang tanpa mengganggu layanan publik.

| ID | Langkah | Hasil yang diamati | Status |
| --- | --- | --- | --- |
| W01 | Tunggu beranda, cari melalui arti, buka detail lalu kembali. | Indikator tampil, detail sesuai, teks Arab berarah RTL dan kueri tetap ada hingga dihapus. | Lulus |
| W02 | Cari judul dan kata tanpa hasil. Atur ulang, tekan ikon lalu tarik daftar. | Hasil kosong dapat direset. Kedua cara muat ulang bekerja dan pencarian tetap aktif. | Lulus |
| W03 | Buka kategori, cari grup dan tag, buka detail, lalu kembali tiga kali. | Jumlah cocok dengan filter. Riwayat halaman dan kueri terjaga. Hanya dua GET selama alur. | Lulus |
| W04 | Simulasikan HTTP 503 di kategori lalu tekan Coba Lagi. | Pesan 503 tampil. Percobaan berikutnya memuat daftar grup. | Lulus |
| W05 | Gagalkan koneksi beranda, buka kategori, kembali dan ulangi. | Kategori tetap dapat diakses. Beranda berhasil dimuat ulang. | Lulus |
| W06 | Kirim data kosong, JSON rusak, lalu data valid. | Pesan kosong dan galat berbeda. Tombol pemulihan berfungsi. | Lulus |
| W07 | Gunakan lebar 320 piksel logis. Cari kata tanpa hasil dan buka entri tanpa Latin atau arti. | Filter dapat dibersihkan. Arab tetap tampil dengan keterangan data yang belum tersedia. | Lulus |
| W08 | Ketuk ikon muat ulang tiga kali ketika permintaan pertama masih aktif. | Klien hanya menerima satu permintaan sampai data tampil. | Lulus |

## Pemeriksaan langsung API

Jalankan `dart run tool/cek_api.dart` dari folder utama dengan koneksi internet. Pengujian di lingkungan Linux menggunakan sertifikat CA tepercaya yang disediakan oleh lingkungan tersebut. Verifikasi HTTPS tetap aktif.

| Sumber | HTTP | Data yang berhasil dibaca oleh Dart |
| --- | --- | --- |
| [Doa Doa API](https://doa-doa-api-ahmadramadhan.fly.dev/api) | 200 | 37 doa harian |
| [EQuran.id](https://equran.id/api/doa) | 200 | 227 bacaan dalam 44 kategori |

Angka di atas menunjukkan satu pemeriksaan. Jumlah bacaan dari API bisa berubah dan tidak menjadi syarat kelulusan tes otomatis.

## Pengujian langsung pada Android

Pada 17 Desember 2026, penguji mendokumentasikan sepuluh tampilan aplikasi pada ponsel Infinix X6739. Nomor gambar mengacu pada subbab 2.2 dan 2.3 laporan UAS. Jumlah bacaan pada tabel sesuai data yang tersedia ketika diuji.

| Gambar | Skenario | Hasil yang diharapkan | Hasil aktual |
| --- | --- | --- | --- |
| 2.2 | Buka beranda. | Daftar doa dan akses kategori tersedia. | Kartu doa dan pintasan Jelajahi Kategori tampil. |
| 2.3 | Cari “tidur”. | Daftar tersaring. | Dua hasil tampil, yaitu doa sebelum tidur dan bangun tidur. |
| 2.4 | Buka Doa sebelum tidur. | Detail sesuai kartu. | Teks Arab, Latin, arti dan sumber Doa Doa API terlihat. |
| 2.5 | Buka daftar kategori. | Jumlah grup dan bacaan tampil. | Tercatat 44 kategori dengan 227 bacaan dari EQuran.id. |
| 2.6 | Cari “per”. | Nama grup dan total sesuai. | Tiga grup memuat 3, 3 dan 10 bacaan. Totalnya 16. |
| 2.7 | Cari “perja”. | Pilihan lebih spesifik. | Tersisa Doa Perjalanan dengan 10 bacaan. |
| 2.8 | Buka grup perjalanan. | Jumlah tetap sesuai. | Judul Doa Perjalanan dan jumlah 10 bacaan tampil. |
| 2.9 | Muat ulang daftar. | Ada indikator tunggu. | Indikator dan pesan “Memuat bacaan...” muncul. |
| 2.10 | Amati kegagalan koneksi. | Ada petunjuk pemulihan. | Pesan gangguan dan tombol Coba Lagi tampil. |
| 2.11 | Buka Doa Naik Kendaraan. | Detail sesuai pilihan. | Nama grup, judul, teks Arab dan awal Latin terlihat. |

### Konfirmasi interaksi pada ponsel

| Tindakan | Hasil aktual | Status |
| --- | --- | --- |
| Tekan Kembali dari Doa sebelum tidur. | Aplikasi kembali ke daftar doa harian. | Lulus |
| Tekan Kembali dari Doa Naik Kendaraan. | Aplikasi kembali ke isi grup Doa Perjalanan. | Lulus |
| Aktifkan internet kembali, lalu tekan Coba Lagi. | Daftar kategori muncul kembali setelah tombol ditekan. | Lulus |

Pencarian “per” menampilkan Doa Perlindungan (3), Doa Pernikahan (3) dan Doa Perjalanan (10). Pencarian “perja” menyisakan Doa Perjalanan (10). Hasil pemulihan koneksi dan navigasi kembali berasal dari interaksi yang dikonfirmasi penguji.

### Pengujian lanjutan yang disarankan

- Uji pemasangan berdampingan dengan versi UTS pada ponsel yang sama.
- Periksa bacaan panjang dalam orientasi lanskap dan pada skala huruf besar.
- Ulangi pencarian melalui terjemahan atau tag serta tarik untuk menyegarkan di perangkat. Perilaku tersebut sudah diperiksa melalui tes widget.
