# Rencana frontend Saku

Prototipe terdiri dari empat halaman utama. Navigasi bawah menampilkan **Beranda · Keuangan · QRIS · Dompet · Profil** dalam urutan tetap, dengan QRIS sebagai tombol aksi dan Beranda sebagai tab awal. Ikon dan label menandai tab yang sedang aktif. Semua nominal dan informasi akun memakai data contoh lokal.

| Halaman | Tujuan | Isi dan interaksi |
| --- | --- | --- |
| Beranda | Mengecek saldo dan mengakses aksi harian | Header biru berisi saldo, poin, dan ringkasan pengeluaran. Panel layanan dua baris berisi Transfer, Pulsa, Paket data, Listrik, Isi e-wallet, Tagihan, Patungan, dan Lihat semua. Di bawahnya terdapat kontak, promo, dan aktivitas terbaru. Aksi QRIS tersedia di navigasi bawah. |
| Keuangan | Melihat ke mana uang masuk dan keluar | Tampilkan periode, total pemasukan, total pengeluaran, dan daftar transaksi untuk periode tersebut. Filter Semua, Masuk, dan Keluar mengubah daftar. Ketuk transaksi untuk melihat nominal, tanggal, dan status. |
| Dompet | Melihat saldo dan sumber dana | Menampilkan saldo GoPay, aksi Isi saldo dan Tarik saldo, metode pembayaran, batas transaksi, serta akses riwayat dompet. |
| Profil | Melihat informasi akun merchant | Menampilkan identitas toko, data usaha, keamanan akun, toggle notifikasi, bantuan, syarat layanan, dan aksi keluar. |

## Urutan pengerjaan

1. Bangun beranda berdasarkan screenshot promosi yang diberikan klien. Screenshot dipakai untuk hierarki dan komposisi, dengan palet serta aset proyek dari [DESIGN.md](DESIGN.md).
2. Gunakan satu sumber data contoh untuk saldo, transaksi, dan profil. Ambil aktivitas terbaru di Beranda dan hitung ringkasan Keuangan dari daftar transaksi yang sama.
3. Dompet dan Profil sudah dibuat memakai warna serta kartu bersama dari [DESIGN.md](DESIGN.md). Detail item masih menggunakan panel lokal sampai alur produk atau backend ditentukan.
4. Periksa alur Beranda → Lihat semua layanan, kesesuaian total dengan transaksi contoh saat Keuangan dibangun, serta perubahan visibilitas saldo lintas tab. Pastikan navigasi dan label tetap terbaca di layar kecil.

## Status layout

Navigasi empat tab dengan QRIS di tengah, header saldo, panel layanan, kontak, promo, dan aktivitas terbaru sudah disusun. Beranda dan Keuangan sudah memiliki layar tersendiri. Dompet dan Profil juga memiliki layar tersendiri dengan kartu dan interaksi dasar. Detail backend dan alur transaksi masih di luar lingkup prototipe UI.
