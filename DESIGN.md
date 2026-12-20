---
version: alpha
name: Dompet Mobile
description: Fondasi antarmuka dompet digital yang terinspirasi GoPay.
colors:
  primary: "#007D91"
  primary-dark: "#005B6B"
  primary-soft: "#DDF5F7"
  navy: "#102A3A"
  background: "#F5F7F8"
  surface: "#FFFFFF"
  text: "#172B35"
  text-muted: "#526671"
  border: "#DCE4E7"
  success: "#087A55"
  warning: "#805600"
  error: "#B3261E"
typography:
  display:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: 700
    lineHeight: 1.2
  heading:
    fontFamily: Inter
    fontSize: 20px
    fontWeight: 700
    lineHeight: 1.3
  body:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: 400
    lineHeight: 1.5
  label:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: 600
    lineHeight: 1.4
rounded:
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  pill: 999px
spacing:
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
components:
  button-primary:
    backgroundColor: "{colors.primary-dark}"
    textColor: "{colors.surface}"
    rounded: "{rounded.pill}"
    height: 48px
    padding: 16px
  card:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text}"
    rounded: "{rounded.lg}"
    padding: 16px
  balance-card:
    backgroundColor: "{colors.navy}"
    textColor: "{colors.surface}"
    rounded: "{rounded.xl}"
    padding: 20px
---

## Overview

Aplikasi dompet digital mobile yang terasa ramah, cepat, dan mudah dipahami. Arah visual mengambil inspirasi dari hierarki GoPay: saldo yang menonjol, aksi transaksi yang mudah dijangkau, ikon layanan, dan kartu promosi. Ini adalah spesifikasi awal proyek, bukan dokumentasi resmi atau pengukuran pixel-perfect GoPay. Versi aplikasi dapat berubah; cocokkan dengan screenshot versi target sebelum implementasi presisi.

## Colors

| Token | Hex | Penggunaan |
| --- | --- | --- |
| primary | #007D91 | Ikon, aksen, indikator aktif |
| primary-dark | #005B6B | Tombol utama dengan teks putih |
| primary-soft | #DDF5F7 | Latar ikon dan highlight lembut |
| navy | #102A3A | Kartu saldo dan area penekanan |
| background | #F5F7F8 | Latar layar |
| surface | #FFFFFF | Kartu, navigasi, dan permukaan |
| text | #172B35 | Teks utama |
| text-muted | #526671 | Keterangan sekunder |
| border | #DCE4E7 | Garis pemisah dan input |
| success / warning / error | #087A55 / #805600 / #B3261E | Status transaksi |

Nilai ini adalah palet kerja yang diusulkan, bukan warna resmi GoPay. Jangan gunakan warna sebagai satu-satunya penanda status. Pastikan kontras teks normal minimal 4.5:1 dan target interaksi minimal 48 × 48 logical pixels.

## Typography

Gunakan Inter jika tersedia dan berlisensi; fallback ke font sistem. Saldo 28/34 bold, judul halaman 20/26 bold, judul bagian 16/22 semibold, isi 14/21 regular, label 12/17 semibold. Format rupiah menggunakan pemisah ribuan Indonesia, misalnya Rp1.250.000. Gunakan angka tabular bila tersedia.

## Layout

Rancang pada lebar acuan 375–393 logical pixels dan adaptasikan ke lebar perangkat; jangan menetapkan tinggi layar. Hormati safe area dan inset keyboard. Gunakan margin horizontal 16, jarak antarbagian 24, jarak dalam kartu 16–20, dan grid dasar 4. Konten utama menggulir vertikal; navigasi bawah tetap terlihat pada layar utama dan menyediakan ruang untuk safe area.

Urutan beranda mengikuti screenshot acuan: header saldo biru dengan kontrol tampil/sembunyi; panel layanan empat kolom dan dua baris; kontak; kartu penawaran; aktivitas terbaru; navigasi bawah. Grid menyesuaikan lebar tanpa memotong label. QRIS berada di tengah navigasi sebagai aksi utama.

## Elevation & Depth

Gunakan permukaan putih di atas latar abu muda, border halus, dan bayangan ringan hanya bila diperlukan untuk pemisahan. Hindari bayangan pekat dan tumpukan kartu berlebihan.

## Shapes

Kartu memakai radius 16–24; input dan kartu kecil 12; tombol utama berbentuk pill. Ikon dalam wadah bulat atau rounded dengan ukuran visual konsisten. Gunakan satu keluarga ikon dan ketebalan stroke yang sama.

## Components

- **Saldo:** label, nilai, tombol sembunyikan, dan akses riwayat yang jelas. Sediakan state tersembunyi dan loading tanpa menampilkan data sensitif.
- **Aksi cepat:** ikon 24 di dalam area sentuh minimal 48, label singkat di bawah; distribusi merata.
- **Grid layanan:** empat kolom pada lebar acuan, ikon dan label rata tengah; label maksimal dua baris.
- **Tombol:** tinggi minimal 48, satu aksi utama per konteks; sediakan pressed, disabled, loading, dan focus.
- **Input:** label di atas, tinggi minimal 48, bantuan dan pesan error di bawah; jangan mengandalkan placeholder sebagai label.
- **Navigasi bawah:** ikon dan label jelas, state aktif menggunakan warna dan indikator tambahan; area aman untuk gesture sistem.
- **Struktur navigasi:** empat tab Beranda, Keuangan, Dompet, Profil dan satu aksi QRIS di tengah. Tab menjaga posisi gulir ketika pengguna berpindah. QRIS membuka aksi pembayaran dari tab mana pun.
- **Transaksi:** ikon, nama, waktu, nominal dan status; sediakan state kosong, loading, error, dan sukses.
- **Promo:** gambar dan teks tetap terbaca, radius konsisten, jangan menghalangi aksi transaksi.

## Do's and Don'ts

- Gunakan token yang sama di seluruh layar dan bahasa Indonesia yang singkat dan konsisten.
- Uji ukuran teks besar, pembaca layar, kontras, layar kecil, serta konten panjang.
- Jangan menyatakan warna atau ukuran di dokumen ini sebagai spesifikasi resmi GoPay.
- Gunakan logo, ilustrasi, dan aset merek hanya jika memiliki izin yang sesuai.

Referensi pengamatan: screenshot promosi App Store yang diberikan klien, [contoh layar GoPay 2024](https://kc.umn.ac.id/id/eprint/34049/2/BAB_I.pdf#page=7), dan [panduan aset resmi](https://gopay.co.id/media-kit).

## Lingkup prototipe Saku

Beranda versi dasar menggunakan header saldo, delapan layanan, kontak, promo, aktivitas terbaru, dan tombol QRIS. Ketukan membuka lembar detail lokal. Header memakai identitas sementara Saku dan ikon Material yang dibundel aplikasi. Desain ini bisa dipresentasikan tanpa unduhan gambar, akun, atau koneksi bank.

GoPay juga mencantumkan profil dan keamanan, promo, bantuan, serta tagihan. Fitur tersebut menjadi referensi untuk perluasan setelah review beranda. [Daftar fitur GoPay](https://gopay.co.id/bantuan/tentang-gopay/fitur-apa-saja-yang-tersedia-di-gopay)

Untuk brief yang meminta kesamaan persis, sepakati layar dan versi acuan bersama klien. Jika klien memiliki izin reproduksi, minta berkas logo, ikon, ilustrasi, dan ketentuan pemakaiannya dari pemilik desain. Gunakan media kit sebagai rujukan aset dan periksa lingkup izin masing-masing.

## Acuan visual beranda

Screenshot promosi App Store yang diberikan klien menjadi acuan susunan beranda. Pada layar aplikasi, area atas berwarna biru menampung identitas, saldo, ringkasan pengeluaran, dan informasi singkat. Panel layanan putih bertumpuk pada tepi bawah area biru. Delapan layanan tersusun dalam dua baris berisi empat item, diikuti kontak, kartu penawaran, aktivitas terbaru, dan navigasi bawah. QRIS berada di tengah navigasi sebagai aksi utama.

Implementasi Saku menggunakan struktur tersebut dengan palet proyek pada token di atas. Ukuran acuan pada lebar 393 logical pixel memakai margin konten 16, jarak antarkartu 16–24, radius panel layanan 24, ikon layanan dalam bidang 54, dan label maksimal dua baris. Header memakai gradasi primary-dark ke primary. Semua elemen menggulir secara vertikal kecuali navigasi bawah.

Gambar promosi memuat tulisan promosi dan bingkai perangkat di luar layar aplikasi. Pengukuran layout dilakukan terhadap isi layar aplikasi saja. Aset layanan memakai ikon Material sementara sampai tersedia aset proyek yang disetujui klien.

Implementasi komponen bersama berada di `lib/widgets/` untuk navigasi bawah, kartu, dan ubin layanan. Nilai warna pusat berada di `lib/theme/app_theme.dart`. Beranda memakai komponen tersebut agar bentuk, jarak, dan state interaksi konsisten saat halaman lain dibangun.
