# AGENTS.md — `gpay-ui` Engineering & Design Rules

Panduan wajib untuk seluruh agen/kontributor yang mengedit proyek Flutter `gpay-ui` (GoPay Merchant UI).

---

## 1. Color Palette (Strict Tokens — Dilarang Mengarang Warna)

Seluruh warna **wajib** diambil dari `AppColors` di `lib/theme/app_theme.dart`:

| Token | Hex | Kegunaan |
| :--- | :--- | :--- |
| `headerDark` | `#0B5670` | Gradasi atas header merchant |
| `headerMid` | `#0E7190` | Gradasi tengah header merchant |
| `headerLight` | `#1689A8` | Gradasi bawah header merchant |
| `primaryBlue` | `#0284C7` | Aksen aktif navigasi (`Beranda`), ikon Transfer/QRIS |
| `qrisBlueTop` | `#38BDF8` | Gradasi atas tombol tengah QRIS |
| `qrisBlueBottom` | `#0284C7` | Gradasi bawah tombol tengah QRIS |
| `actionGreen` | `#16A34A` | Tombol CTA utama (`Cek`), panah `Lihat semua` |
| `actionGreenDark` | `#0E8F3C` | Gradasi bawah tombol `Cek` |
| `securityLime` | `#76C82A` | Badge persentase keamanan (`75%`) |
| `alertRed` | `#D92D20` | Badge angka `Perlu dicek (1)` & judul alert QRIS |
| `alertCream` | `#FFFBEB` | Latar banner peringatan QRIS nonaktif |
| `keuanganGreen` | `#0A8A20` | Pill aktif `Pendapatan`/`Pencairan` & tombol panah tanggal |
| `keuanganGreenLight` | `#28A738` | Gradasi atas panah tanggal & border chip filter aktif (`Semua`) |
| `bukaPillTop` / `bukaPillBottom` | `#63BA4B` / `#3E9B2D` | Gradasi pill CTA `Buka ->` pada banner Kilas Balik Keuangan |
| `segmentTrack` | `#E6EAEE` | Track segmented control `Pendapatan` / `Pencairan` |
| `letterPeachTop` / `letterPeachBottom` | `#FBE9D5` / `#F5DEC4` | Gradasi latar banner surat Kilas Balik Keuangan |
| `grossHalo` / `deductionHalo` | `#DCFCE7` / `#FEE2E2` | Lingkaran halo badge `Pendapatan kotor` & `Potongan` |
| `canvas` | `#F5F7F9` | Latar utama halaman di bawah header |
| `surface` | `#FFFFFF` | Latar kartu putih & bottom navigation bar |
| `tileBg` | `#F4F7F9` | Latar kotak ikon layanan (`56x56`, radius `16`) |
| `ink` | `#172B35` | Teks judul & isi utama |
| `muted` | `#526671` | Teks sekunder, subjudul, label non-aktif |
| `line` | `#E4E9ED` | Garis pemisah tipis (`1px`) & border kartu |

**Aturan Warna:**
- Dilarang memakai warna hard-coded di luar `AppColors` kecuali varian alpha dari putih (`Color(0x26FFFFFF)`, `Color(0x38FFFFFF)`) untuk elemen kaca (*glass*) di atas header teal.
- Teks di atas header teal memakai `#FFFFFF` atau `#D8EFF5`.

---

## 2. Typography & Spacing Rules
- **Font scale:**
  - Nominal saldo utama: `30px` (`FontWeight.w700`), prefix `Rp` `15px` (`FontWeight.w600`).
  - Section title (`Perlu dicek`, `Untuk usaha Anda`): `15px` (`FontWeight.w700`, `AppColors.ink`).
  - Card title / alert title: `13.5px` (`FontWeight.w700`).
  - Body / subtitle: `12px` (`AppColors.muted`, `height: 1.35`).
  - Service tile label & bottom nav label: `11.5px` (`FontWeight.w500`, aktif `w700`).
- **Radius:**
  - Sheet utama: `BorderRadius.vertical(top: Radius.circular(24))`
  - Card besar (`Perlu dicek`, Grid Layanan): `18px`
  - Card promo (`Untuk usaha Anda`) & Banner warning: `14px`
  - Kotak ikon layanan: `16px`
  - Pill buttons (`Tingkatkan keamanan`, `Lihat semua`, `Cek`, quick pills): `20px`–`24px`

---

## 3. Coding & Anti-Slop Rules
1. **Material UI & Widget Hygiene:**
   - Gunakan token `AppColors` dan komponen reusable (`AppCard`, `ServiceTile`).
   - Setiap `Row` dengan teks dinamis/panjang wajib memakai `Expanded` / `Flexible` dan `overflow: TextOverflow.ellipsis` untuk mencegah *RenderFlex overflow*.
   - Pertahankan `@Preview` di `lib/main.dart` dan `lib/screens/home_screen.dart` agar Flutter Widget Preview di IDE tetap berfungsi.
2. **State & Interaksi:**
   - Semua tombol interaktif (`Cairkan`, `Tingkatkan keamanan`, `Bantuan`, `Cek`, `Lihat semua`, 8 ikon layanan, 2 kartu promo, 5 tab bottom nav) wajib memiliki aksi yang responsif (buka bottom sheet detail atau pindah tab), tidak boleh `onTap: () {}` kosong.
3. **Verifikasi Wajib:**
   - Setiap perubahan kode **wajib** lulus `flutter analyze` (0 issues) dan `flutter test` (semua test pass).
