---
name: antislop
description: >-
  Anti-slop engineering & UI craft discipline. Prevents generic AI boilerplate,
  invented colors, placeholder copy, mismatched icons, bloated widgets, and
  unverified claims. Activate on UI/frontend/Flutter/codebase tasks.
---

# Anti-Slop Skill

Enforce high-craft, reference-faithful software engineering with zero generic AI filler.

## 1. Visual & UI Anti-Slop Rules
- **No invented palettes:** Never pick random purple/indigo/neon gradients when a design system, `AGENTS.md`, or reference screenshot is provided. Extract and use the exact hex tokens in `app_theme.dart`.
- **No generic placeholder copy:** Never write `"Lorem ipsum"`, `"Item 1"`, `"Feature A"`, or vague English/Indonesian mixes. Use exact domain copy matching the reference.
- **Icon & component fidelity:** Match icon silhouettes, container shapes (pill vs rounded square vs circle), badge positions, and surface contrast to the reference. Do not substitute lazy defaults when a custom-composed icon badge or multi-tone container is needed.
- **Layout & overflow safety:** Every `Row` with variable text must guard against horizontal overflow (`Expanded`, `Flexible`, `maxLines`, `TextOverflow.ellipsis`, or `FittedBox`).
- **Spacing & hierarchy:** Maintain consistent 4/8/12/16/20/24px rhythm, crisp border contrast (`1px` subtle lines instead of heavy drop shadows), and clear visual hierarchy.

## 2. Code Quality Anti-Slop Rules
- **No duplicated widget trees:** Extract reusable builders/widgets when two or more cards/pills/tiles share the same structure.
- **Small, single-purpose files & methods:** Keep build methods readable; split logical sections (`_header()`, `_perluDicekCard()`, `_serviceGrid()`, `_forYourBusiness()`).
- **No dead code or unused imports:** Remove stale comments, unused variables, and leftover template widgets.
- **Verify after every edit:** Always run `flutter analyze` and `flutter test` after the final edit and report only observed results.
