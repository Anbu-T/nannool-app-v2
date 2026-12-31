# Nannool Learning App (MVP — Flutter)

Offline Tamil grammar (**நன்னூல்**) mobile app built from `Nannool learning app specification and MVP build plan.docx`.

## What's included

- **Flutter app (`lib/`)**
  - **Browse (`browse_screen.dart`)**: 4-level tree (`அதிகாரம் → இயல் → தலைப்பு → நூற்பா`) covering all **462 sutras** plus `சிறப்புப்பாயிரம்` front matter, breadcrumbs, and one-step **1–462 jump number pad** (`jump_dialog.dart`).
  - **Reader (`reader_screen.dart`)**: Sutra header with **காண்டிகை / எளிய தமிழ் / எடுத்துக்காட்டு** tabs, tablet/landscape side-by-side split layout, persisted printed vs. **பதம் பிரித்தது** toggle, tap-a-phrase interactive gloss highlight, `விரைவில்` placeholder for unreviewed sutras, **பிழை தெரிவிக்க** (`mailto:` prefilled with sutra number & content version), and star + personal note dialog.
  - **Search (`search_screen.dart`)**: Offline SQLite **FTS5 trigram** Tamil search across sutra, word-split, gloss, and commentary with **NFC normalization**, **ZWJ stripping**, **space-stripped index**, **pulli trimming**, short-query (`< 3` code points) `LIKE` fallback, iyal filter chips, and exact-number-first ranking.
  - **Practice & Revision**:
    - Chapter quiz (`quiz_screen.dart`): explanations, sutra links, auto-adds missed questions to Leitner box 1.
    - Punarchi practice (`punarchi_screen.dart`): multi-answer support (e.g., `சேயடி` / `சேவடி`), change type picker (`இயல்பு`, `தோன்றல்`, `திரிதல்`, `கெடுதல்`), governing sutra link.
    - 5-box Leitner spaced revision (`revision_screen.dart`): 1, 3, 7, 16, and 35-day intervals with `review_log`.
  - **Favorites (`favorites_screen.dart`)**, **Settings (`settings_screen.dart`)** (text size slider up to 200%, Light/Dark/System themes, persisted word-split default), and **ஆதாரங்கள் (`credits_screen.dart`)** (draft TVA credit line, font licences, privacy policy).
- **Split SQLite architecture**
  - `assets/db/content.db` (**pre-built & validated**): read-only corpus DB replaced on content releases.
  - `user.db` (created on device): never overwritten on app/content updates.
- **Content pipeline (`tool/`)**
  - `tool/build_content_db.py`: builds & validates `assets/db/content.db` (checks 462 range, NFC, gloss spans, FTS5 trigram queries).
  - `tool/sample_corpus.json`: exact corpus map (all 3 adhikarams, 11 iyals, front matter) plus grounded starter seed items from sutras **128** and **162**.

## Quick start

1. Ensure Flutter (`>= 3.24`) is installed, then inside this directory run:
   ```bash
   flutter create . --platforms=android,ios
   flutter pub get
   ```
2. *(Optional)* Download **Noto Sans Tamil** and **Noto Serif Tamil** `.ttf` files into `assets/fonts/` (see `assets/fonts/README.txt`) and uncomment the `fonts:` section in `pubspec.yaml`.
3. Run tests and launch:
   ```bash
   flutter test
   flutter run
   ```
4. **Before publishing**:
   - Obtain written permission from **Tamil Virtual Academy (`tva@tn.gov.in`)** before ingesting the full canonical text and Arumuga Navalar's kandikai.
   - Replace `feedback@example.com` in `lib/screens/reader_screen.dart` with your real support email.
   - Rebuild `assets/db/content.db` whenever you update your corpus JSON:
     ```bash
     python3 tool/build_content_db.py path/to/full_corpus.json assets/db/content.db
     ```
   - For Google Play (API 36 target): `flutter build appbundle --release`.
