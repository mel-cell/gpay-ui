---
name: antislop
description: >-
  Anti-slop engineering & UI craft discipline. Prevents generic AI boilerplate,
  invented colors, placeholder copy, mismatched icons, bloated widgets, and
  unverified claims. Activate on UI/frontend/Flutter/codebase tasks.
---

# Anti-Slop Engineering & UI Craft Skill

Use this skill whenever building, editing, or reviewing UI (Flutter, Web, React, HTML/CSS) or application code. Its purpose is to eliminate **AI slop**—generic gradients, invented colors, placeholder copy, lazy icon swaps, bloated build methods, and unverified "it works" claims.

---

## 1. Visual & Design Fidelity Rules

### A. Color & Surface Discipline (Zero Invented Palettes)
- **Never** invent random purple/indigo/neon gradients, generic Material seed defaults, or arbitrary hex codes when a design system, `AGENTS.md`, `AppColors`, or reference screenshot exists.
- **Extract exact tokens:** Map every surface, gradient stop, border, badge, and text color into named tokens in `lib/theme/app_theme.dart` (or CSS variables) and reference those tokens everywhere.
- **Contrast & hierarchy:**
  - Prefer crisp `1px` borders (`AppColors.line`) and subtle tonal separation (`#F5F7F9` canvas vs `#FFFFFF` card) over muddy drop shadows.
  - Glass/translucent elements over dark gradients must use calibrated white-alpha fills (`0x14FFFFFF`–`0x29FFFFFF`) with a subtle `0x33FFFFFF`–`0x66FFFFFF` border.

### B. Icon, Badge & Component Craft
- **Match the silhouette, not just the category:** If the reference shows a two-tone badge, a yellow square with a red bolt, a QR icon with a red `!` alert dot, or a pill with a green percentage tag, compose that exact visual structure—never drop in a flat monochrome `Icons.star` or `Icons.info` placeholder.
- **Consistent container geometry:**
  - Service tiles: uniform `56x56` rounded square (`BorderRadius.circular(16)`) with centered `28–34px` icon composition.
  - Pills & CTAs: `BorderRadius.circular(20)` with balanced horizontal/vertical padding.
  - Active nav indicator: soft tinted pill (`AppColors.softBlue`) behind the active icon, not an arbitrary underline or glow.

### C. Copy & Domain Authenticity
- **Banned AI slop copy:** Never ship `"Lorem ipsum"`, `"Item 1"`, `"Card Title"`, `"Feature A"`, `"Coming soon"`, `"Welcome back, User!"`, or mixed English-Indonesian fragments like `"Lihat all"`.
- **Match exact domain language:** Use authentic, concise Indonesian (or the target app's language) that matches the reference screen (`Saldo tersedia`, `Cairkan`, `Perlu dicek`, `Untuk usaha Anda`).
- **Realistic numbers & states:** Never invent fake balances or inflated metrics when the reference or spec calls for a specific empty/zero/alert state (`Rp 0`, `Belum ada transaksi hari ini`, `QRIS toko ini dinonaktifkan`).

### D. Layout, Responsiveness & Overflow Safety
- Every `Row` containing variable-length text **must** wrap text in `Expanded` or `Flexible` with `maxLines` and `overflow: TextOverflow.ellipsis` (or `FittedBox` for large numeric readouts).
- Horizontal pill/card lists must use `SingleChildScrollView(scrollDirection: Axis.horizontal)` or `Expanded` children so narrow viewports (`360px`–`390px`) never throw `RenderFlex overflow`.
- Respect `SafeArea` at the top and bottom edges, and keep a consistent `4 / 8 / 12 / 14 / 16 / 18 / 24px` spacing rhythm.

---

## 2. Flutter & Code Architecture Anti-Slop

### A. Componentization & Zero Duplication
- **Rule of 2+:** If two or more cards, pills, or tiles share layout/styling, extract a parameterized helper or dedicated widget (`ServiceTile`, `_headerPill`, `_promoBusinessCard`, `AppCard`).
- **Readable `build()` methods:** Keep `build()` under ~30–40 lines by decomposing into clear private section methods (`_header()`, `_perluDicekCard()`, `_serviceGridCard()`, `_forYourBusinessSection()`).
- **No dead code:** Remove unused imports, commented-out old widgets, unused parameters, and leftover template classes.

### B. Real Interactivity (No Dead Buttons)
- Every visible interactive element (top bar icons, security pill, `Cairkan`, `Cek`, `Lihat semua`, service grid tiles, promo cards, and bottom nav tabs) **must** trigger a real handler (navigation, modal/bottom sheet detail, expand/collapse state, or action). Never leave `onTap: () {}` as a silent no-op.

### C. IDE & Preview Hygiene
- Keep `@Preview(...)` annotations intact in entry/screen files (`lib/main.dart`, `lib/screens/home_screen.dart`) so Flutter Widget Preview stays functional.
- Keep `AGENTS.md` and `lib/theme/app_theme.dart` synchronized whenever colors, typography, or component rules change.

---

## 3. Pre-Ship Verification Gate (Mandatory)

Before claiming any UI or code task is complete:
1. **Static analysis:** Run `flutter analyze` and confirm **`No issues found!`**.
2. **Automated tests:** Run `flutter test` and confirm **all widget/unit tests pass** with assertions matching the current UI (never relax or skip failing tests).
3. **Visual diff check:** Re-check the target screen against the reference screenshot/spec item-by-item:
   - Header gradient, top bar, balance, CTA button, summary box, quick pills
   - Alert/status cards, badges, and button styles
   - Grid icons, labels, and promo cards
   - Bottom navigation bar tabs, active state, and center action button
4. **Honest reporting:** Report only exact file paths, symbol names, and command outputs actually observed after the final edit.
