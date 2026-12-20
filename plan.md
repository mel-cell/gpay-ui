# Rencana frontend Saku

Prototipe terdiri dari empat halaman utama. Navigasi bawah menampilkan **Beranda · Keuangan · QRIS · Dompet · Profil** dalam urutan tetap, dengan QRIS sebagai tombol aksi dan Beranda sebagai tab awal. Ikon dan label menandai tab yang sedang aktif. Semua nominal dan informasi akun memakai data contoh lokal.

| Halaman | Tujuan | Isi dan interaksi |
| --- | --- | --- |
| Beranda | Mengecek saldo dan mengakses aksi harian | Header biru berisi saldo, poin, dan ringkasan pengeluaran. Panel layanan dua baris berisi Transfer, Pulsa, Paket data, Listrik, Isi e-wallet, Tagihan, Patungan, dan Lihat semua. Di bawahnya terdapat kontak, promo, dan aktivitas terbaru. Aksi QRIS tersedia di navigasi bawah. |
| Keuangan | Melihat ke mana uang masuk dan keluar | Tampilkan periode, total pemasukan, total pengeluaran, dan daftar transaksi untuk periode tersebut. Filter Semua, Masuk, dan Keluar mengubah daftar. Ketuk transaksi untuk melihat nominal, tanggal, dan status. |
| Dompet | Melihat saldo dan sumber dana | Tampilkan saldo yang sama dengan Beranda, sumber dana utama, dan pintasan Isi saldo. Gunakan panel Isi saldo yang sama dari kedua tab. |
| Profil | Melihat identitas akun dan mengatur privasi saldo | Tampilkan avatar inisial, nama, nomor ponsel tersamarkan, dan pengaturan “Sembunyikan saldo”. Perubahan langsung berlaku di Beranda dan Dompet. |

## Urutan pengerjaan

1. Bangun beranda berdasarkan screenshot promosi yang diberikan klien. Screenshot dipakai untuk hierarki dan komposisi, dengan palet serta aset proyek dari [DESIGN.md](DESIGN.md).
2. Gunakan satu sumber data contoh untuk saldo, transaksi, dan profil. Ambil aktivitas terbaru di Beranda dan hitung ringkasan Keuangan dari daftar transaksi yang sama.
3. Bangun Keuangan, Dompet, dan Profil memakai warna, tipografi, dan komponen dari [DESIGN.md](DESIGN.md). Pakai panel bawah untuk detail agar lingkup tetap empat halaman.
4. Periksa alur Beranda → Lihat semua layanan, kesesuaian total dengan transaksi contoh saat Keuangan dibangun, serta perubahan visibilitas saldo lintas tab. Pastikan navigasi dan label tetap terbaca di layar kecil.

## Status layout

Navigasi empat tab dengan QRIS di tengah, header saldo, panel layanan, kontak, promo, dan aktivitas terbaru sudah disusun. Komponen kartu, layanan, dan navigasi berada di `lib/widgets/`. Keuangan, Dompet, dan Profil saat ini menampilkan kerangka halaman yang bisa dipilih dari navigasi. Rincian tiap halaman tersebut mengikuti tahap pengerjaan berikutnya.
