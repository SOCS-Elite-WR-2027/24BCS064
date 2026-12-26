# Implementation Plan — Automobile (BuyRight Auto)

## 1. Goal & Scope

- **Application Name:** Automobile
- **Brand / Domain:** BuyRight Auto
- **Statement:** Mobile application that guides used vehicle buyers step-by-step through structured inspections, document checks, and risk evaluation before purchasing.
- **Outcome:** Help buyers identify hidden damage, mechanical problems, accident/flood history indicators, mileage inconsistencies, and fraudulent or incomplete vehicle details before buying.
- **Working Folder:** `Source-Code/` (Flutter + Dart, targeting Android and Web preview).
- **Guiding Constraint:** Every button and screen must perform real work (no dead/placeholder actions). Where external services (cloud Auth/OTP, Google Sign-In, cloud DB, OCR cloud API, AI vision/LLM, FCM push) are not yet configured, the app uses honest local/on-device implementations behind clean repository interfaces and clearly labels when official verification or cloud AI is unavailable.

---

## 2. Target Architecture

```text
Flutter UI (Material 3, Light + Dark)
  └── State / Controllers (ChangeNotifier / Riverpod-free or lightweight Provider)
        ├── Domain Engines (pure Dart, unit-tested)
        │     ├── HealthScoreEngine (0–100 weighted, missing != passed)
        │     ├── OdometerAnalyzer (inconsistent reading & pattern flags)
        │     ├── RepairCostEstimator (min–max estimate + disclaimer)
        │     ├── BuyingRecommendationEngine (Recommended / Buy After Repairs / Avoid)
        │     └── InspectionAssistant (on-device Q&A + contextual vehicle guidance)
        ├── Service Interfaces (swappable for backend later)
        │     ├── AuthService (local salted-hash accounts + session; adapter ready for Firebase/API)
        │     ├── OcrService (on-device ML Kit adapter interface; manual entry fallback)
        │     ├── DamageAnalysisService (explicitly separates AI observations vs confirmed findings)
        │     ├── NotificationService (in-app alerts + local reminder scheduling adapter)
        │     └── PdfReportService (real PDF bytes via `pdf` / `printing` packages)
        └── Local Persistence (offline-first)
              ├── SQLite (`sqflite` / `drift` or JSON-backed local store for web compatibility)
              ├── App-private image/document storage (no unencrypted public export)
              └── Secure session/preferences (`flutter_secure_storage` / `shared_preferences`)
```

> **Cross-platform note:** `sqflite` does not run on Chrome Web out of the box. For Web preview + Android offline-first support, persistence is wrapped behind `LocalDatabaseRepository` with an Android SQLite implementation and an IndexedDB/`shared_preferences` fallback (or `drift` with WASM/SQLite). We will lock this choice before Step 3.

---

## 3. Screens & Bottom Navigation

### Bottom Navigation (5 items)
1. **Home** — Dashboard with quick actions, recent summary, and inspection progress.
2. **Inspections** — My Inspections list, filters, resume/delete, and history.
3. **Inspect** — Active/New Inspection hub (vehicle form + all 8 checklist & detection modules).
4. **Assistant** — AI Inspection Assistant (practical Q&A, contextual tips based on current inspection).
5. **Profile** — Account, settings, theme toggle, notifications/alerts, Help & Support.

### All Screens (one line each)
- **Splash & Onboarding** — Multi-slide intro explaining inspections, hidden damage checks, and safer buying (Prompt 5).
- **Login / Register / Forgot Password / OTP** — Account sign-in, registration (name, email, mobile, password), OTP verification flow, password reset, and Google Sign-In adapter (Prompt 3).
- **Home Dashboard** — Cards for Start New Inspection, My Inspections, Vehicle History Check, Damage Detection, Inspection Reports, Buying Recommendations, and Help & Support (Prompt 4).
- **Vehicle Information Form** — Brand, model, year, registration no., VIN/chassis no., fuel, transmission, odometer, seller details, asking price (Prompt 6).
- **Inspection Hub** — Category cards with completion percentage and live status badges (Prompt 2, 7–15).
- **Exterior Inspection** — Bumpers, bonnet/boot, doors/windows, lights, paint, scratches/dents, rust, panel alignment marked Good / Needs Attention / Damaged + notes & photos (Prompt 7).
- **Interior Inspection** — Seats, dashboard, steering, seat belts, airbag indicators, infotainment, AC, power windows, carpets, water damage (Prompt 8).
- **Engine Inspection** — Oil, coolant, leaks, battery, belts, hoses, sounds, exhaust smoke, warning lights (Prompt 9).
- **Mechanical Inspection** — Brakes, suspension, tyres, steering, clutch, gearbox, wheel alignment, transmission (Prompt 10).
- **Accident Damage Detection** — Photo upload + checklist for repainting, replaced panels, dents, welding marks, structural damage; separates AI observations from confirmed results (Prompt 11).
- **Flood Damage Detection** — Watermarks, rust, moisture, electrical damage, interior odours, mud deposits, corrosion (Prompt 12).
- **Odometer Tampering Detection** — Odometer reading + chronological service history entries, flags inconsistencies cautiously without claiming proof (Prompt 13).
- **Vehicle Document Verification** — RC, Insurance, PUC, Service Records, VIN, Ownership upload + OCR extraction interface + sensitive-data notice and "official verification unavailable" banner (Prompt 14).
- **Tyre Inspection** — Tread depth, uneven wear, cracks, tyre age (DOT), spare tyre, tyre pressure + actionable recommendations (Prompt 15).
- **AI Image Damage Detection** — Photo capture/upload, analysis result list (dent/scratch/rust/paint/broken part) with confidence scores and hidden-damage disclaimer (Prompt 16).
- **AI Inspection Assistant** — Chat Q&A for buying advice, accident/engine checks, and price fairness using current vehicle inspection context (Prompt 17).
- **Health Score & Cost Estimate** — 0–100 overall score, category scores (missing items excluded from "passed"), critical issues, risk level, min–max repair cost estimator with workshop disclaimer (Prompts 18–19).
- **Buying Recommendation & Summary** — Result badge (Recommended / Buy Only After Repairs / Avoid Buying), reasoning breakdown, safety-critical blockers (Prompt 20).
- **Vehicle History Check** — Structured history checklist (service log consistency, RC/ownership notes, accident/flood indicators) with honest status when external VAHAN/registry API is unavailable (Prompt 4, 14).
- **PDF Inspection Report Preview** — Generated PDF report with BuyRight Auto logo, date, vehicle info, photos, checklist, damages, health score, repair estimate, risk level, recommendation; save/share/delete (Prompt 21, 23).
- **Notifications & Reminders** — Inspection reminders, report-ready alerts, unread count, dismiss/clear (Prompt 23).
- **Profile & Help/Support** — User profile edit, theme mode (Light/Dark/System), privacy/security notice, FAQ & support guidance, sign out (Prompts 3, 4, 24).

---

## 4. Data Model & Offline-First Persistence

| Entity | Key Fields | Relations |
|---|---|---|
| `UserAccount` | `id`, `name`, `email`, `mobile`, `passwordHash`, `salt`, `createdAt`, `isVerified` | 1 -> N `InspectionRecord` |
| `VehicleInfo` | `id`, `brand`, `model`, `year`, `regNumber`, `vin`, `fuelType`, `transmission`, `odometerKm`, `sellerName`, `sellerPhone`, `askingPrice` | 1 -> 1 `InspectionRecord` |
| `InspectionRecord` | `id`, `userId`, `vehicle`, `status` (draft/complete), `createdAt`, `updatedAt`, `categoryItems`, `accidentFindings`, `floodFindings`, `odometerEntries`, `tyreReport`, `documents`, `photos`, `healthScore`, `repairEstimate`, `recommendation` | Belongs to `UserAccount` |
| `ChecklistItem` | `id`, `category`, `label`, `rating` (`uninspected` / `good` / `needsAttention` / `damaged`), `notes`, `isCritical`, `photoPaths` | Belongs to `InspectionRecord` |
| `DamageObservation` | `id`, `source` (`aiObservation` / `confirmedInspection`), `label`, `confidence` (0–1, nullable for manual), `severity`, `photoPath`, `notes` | Belongs to `InspectionRecord` |
| `OdometerEntry` | `id`, `recordedDate`, `odometerKm`, `source` (`dashboard` / `serviceRecord` / `puc`), `notes` | Belongs to `InspectionRecord` |
| `DocumentRecord` | `id`, `type` (`rc`/`insurance`/`puc`/`service`/`vin`/`ownership`), `extractedFields`, `filePath`, `officialStatus` (`unverified`/`manualChecked`/`unavailable`), `expiryDate` | Belongs to `InspectionRecord` |
| `TyreMeasurement` | `position` (`FL`/`FR`/`RL`/`RR`/`Spare`), `treadMm`, `pressurePsi`, `dotCode`, `unevenWear`, `cracks` | Belongs to `InspectionRecord` |
| `GeneratedReport` | `id`, `inspectionId`, `generatedAt`, `pdfPath`, `summaryScore`, `recommendation` | Belongs to `InspectionRecord` |
| `AppNotification` | `id`, `title`, `body`, `createdAt`, `isRead`, `type` (`reminder`/`report`/`alert`), `inspectionId` | Belongs to `UserAccount` |

**Security & Privacy Notes:**
- Passwords hashed with per-user random salt (never stored in plaintext).
- Sensitive documents (RC, insurance, ownership) kept inside app-private storage, never logged, excluded from repo/backups if flagged.
- Missing (`uninspected`) items never count as `good` / passed in `HealthScoreEngine`.
- `android/local.properties`, keystores, and secrets stay gitignored.

---

## 5. Theme & Design System (Material 3)

- **Brand Palette:**
  - Primary (Dark Navy): `#0F1E36` (dark mode surface tint / accents: `#1B3156`)
  - Secondary / Accent (Safety Orange): `#F97316` (pressed: `#EA580C`)
  - Background Light: `#F8FAFC` / Surface: `#FFFFFF`
  - Background Dark: `#0A111D` / Surface: `#132033`
  - Semantic Status Colors: Good `#16A34A`, Needs Attention `#D97706`, Damaged / Avoid `#DC2626`, Uninspected `#64748B`
- **Components:** Rounded cards (16dp radius), linear/circular inspection progress indicators, status filter chips, high-contrast orange CTAs, consistent automotive iconography (`Icons.directions_car`, `build_circle`, `fact_check`, `verified_user`, etc.).
- **Typography:** Material 3 scale with clear visual hierarchy, tabular numerals for prices, odometer readings, and scores.

---

## 6. Folder-by-Folder Structure (`Source-Code/lib/`)

```text
Source-Code/lib/
  main.dart                         # App entry, dependency wiring, theme bootstrap
  app.dart                          # MaterialApp, routes, ThemeMode state
  core/
    theme/
      app_colors.dart               # BuyRight Auto navy/white/orange + status tokens
      app_theme.dart                # Material 3 light & dark ThemeData
    constants/
      app_constants.dart            # Brand text, disclaimers, inspection catalogs
    utils/
      validators.dart               # Email, phone, VIN, year, odometer validators
      formatters.dart               # Currency, km, IST date formatting
    widgets/
      status_badge.dart             # Good / Needs Attention / Damaged / Uninspected
      progress_card.dart            # Dashboard & section progress indicator cards
      disclaimer_banner.dart        # Clear AI / OCR / registry verification disclaimers
      brand_logo.dart               # BuyRight Auto vector/painter logo widget
  models/
    user_account.dart
    vehicle_info.dart
    inspection_record.dart
    checklist_item.dart
    damage_observation.dart
    odometer_entry.dart
    document_record.dart
    tyre_measurement.dart
    health_score.dart
    repair_estimate.dart
    buying_recommendation.dart
    generated_report.dart
    app_notification.dart
  services/
    storage/
      local_db_repository.dart      # Abstract offline-first CRUD repository
      in_memory_db_repository.dart  # Test & preview double
      local_json_db_repository.dart # Cross-platform persistent store (Android + Web)
    auth/
      auth_service.dart             # Interface + local salted-hash auth/OTP/reset flow
    engines/
      health_score_engine.dart      # Weighted 0–100 scoring (missing != passed)
      odometer_analyzer.dart        # Chronological mileage consistency analyzer
      repair_cost_estimator.dart    # Min–max repair estimator by category/make/city
      buying_recommendation_engine.dart
      inspection_assistant_engine.dart
    ai/
      damage_analysis_service.dart  # Interface + honest local analysis / adapter
      ocr_service.dart              # Interface + extraction adapter / manual fallback
    reports/
      pdf_report_service.dart       # PDF generation with BuyRight Auto branding
    notifications/
      notification_service.dart     # Reminders & report alerts
  state/
    app_state.dart                  # Central ChangeNotifier orchestrating auth, data, theme
  features/
    onboarding/
      onboarding_screen.dart
    auth/
      login_screen.dart
      register_screen.dart
      otp_verification_screen.dart
      forgot_password_screen.dart
    home/
      home_shell.dart               # Bottom navigation shell (5 tabs)
      dashboard_screen.dart         # Prompt 4 dashboard cards
    inspections/
      my_inspections_screen.dart    # List, filter, search, delete
      vehicle_form_screen.dart      # Prompt 6
      inspection_hub_screen.dart    # Category progress & navigation
      checklist_module_screen.dart  # Reusable screen for Exterior/Interior/Engine/Mechanical/Flood
      accident_detection_screen.dart# Prompt 11
      odometer_check_screen.dart    # Prompt 13
      document_verification_screen.dart # Prompt 14
      tyre_inspection_screen.dart   # Prompt 15
      vehicle_history_screen.dart   # History check & disclaimer
    smart/
      ai_damage_screen.dart         # Prompt 16
      ai_assistant_screen.dart      # Prompt 17
      health_score_screen.dart      # Prompts 18 & 19
      recommendation_screen.dart    # Prompt 20
    reports/
      report_preview_screen.dart    # Prompt 21 & 23
      reports_list_screen.dart
    profile/
      profile_screen.dart
      notifications_screen.dart
      help_support_screen.dart
```

---

## 7. Milestones (M1 – M6) & Screenshot Plan

Each milestone is a working, analyzable, testable, commit-ready increment (2 commits per checkpoint via `commit-progression-changelog-builder`). Larger milestones may be split into smaller checkpoints so no commit is bloated and the repo naturally builds a clean progression history.

| Milestone | Prompts Covered | What It Delivers | Verification | Screenshot |
|---|---|---|---|---|
| **M1 — Foundation, Theme & Onboarding** | Prompts 1, 2, 5 | Flutter project skeleton in `Source-Code/`, BuyRight Auto Material 3 light/dark theme (navy/white/orange), logo widget, Onboarding flow, bottom-nav shell | `flutter analyze` (0 errors), `flutter test` (widget tests for onboarding & theme) | `assets/screenshots/01-onboarding.png` |
| **M2 — Auth, Profile & Home Dashboard** | Prompts 3, 4 | Local auth (register, login, OTP step, forgot password, Google Sign-In adapter with honest status), Profile edit, Home Dashboard with all 7 quick-action cards | `flutter analyze`, `flutter test` (auth validator & controller unit tests + dashboard widget test) | `assets/screenshots/02-dashboard.png` |
| **M3 — Vehicle Form & Core Checklists** | Prompts 6, 7, 8, 9, 10 | Vehicle Information Form, persistent draft saving, Exterior, Interior, Engine, and Mechanical checklists with Good / Needs Attention / Damaged ratings, notes, and photo attachments | `flutter analyze`, `flutter test` (form validation, checklist persistence, completion %) | `assets/screenshots/03-inspection-checklists.png` |
| **M4 — Specialized Detection & Documents** | Prompts 11, 12, 13, 14, 15 | Accident Damage (AI vs confirmed separation), Flood Damage, Odometer Tampering analyzer, Document Verification (RC/Insurance/PUC/Service/VIN/Ownership + OCR adapter & disclaimers), Tyre Inspection with recommendations | `flutter analyze`, `flutter test` (odometer anomaly & tyre rules unit tests) | `assets/screenshots/04-detection-documents.png` |
| **M5 — Smart Scoring, AI & Recommendations** | Prompts 16, 17, 18, 19, 20 | Health Score Engine (0–100, missing != passed), Repair Cost Estimator (min–max + disclaimer), Buying Recommendation Engine, AI Image Damage UI with confidence scores & disclaimer, AI Inspection Assistant | `flutter analyze`, `flutter test` (scoring edge cases, missing-data penalty, recommendation rules) | `assets/screenshots/05-health-score-recommendation.png` |
| **M6 — PDF Reports, History, Notifications & QA** | Prompts 21, 22, 23, 24, 25 | PDF Report Generator with BuyRight Auto logo & full breakdown, save/share/delete reports, Notifications & reminders, complete Inspection History, security/responsive QA, Android permissions/icon config, release APK/AAB build (when Flutter & signing keys are ready) | `flutter analyze`, `flutter test`, `flutter build apk --release`, `flutter build appbundle --release` | `assets/screenshots/06-report-preview.png` |

---

## 8. Risks & Open Questions

1. **Missing Local Tools (Hard Blocker for M1–M6 execution):**
   - `flutter` is not installed or not on `PATH` on this machine.
   - `python` is not installed (Windows Store alias only; `CHANGELOG.md` can still be updated manually per `SKILL.md`).
   - `adb` is present at `C:\Users\vikky\AppData\Local\Android\Sdk\platform-tools\adb.exe` (not on `PATH`), with **0 connected devices**.
   - Building/testing Flutter and generating a real signed APK requires installing Flutter SDK, confirming Android SDK licenses, and configuring a release keystore (never committed).
2. **Backend, Auth, AI, OCR & Push Services (No Credentials Configured Yet):**
   - Firebase Auth (OTP, Google Sign-In), Cloud Firestore/PostgreSQL/Supabase, FCM push notifications, VAHAN/official RC verification, cloud AI image damage detection, and an LLM API all require external accounts, API keys, and costs.
   - Without them, the app **cannot** honestly perform real official RC verification, cloud AI damage inference, or real SMS OTP delivery. It will use local persistence, clear UI disclaimers, and pluggable service interfaces until you supply credentials.
3. **Android Signing & Real Device Testing (Prompt 25):**
   - Prompt 25 asks for a **signed release APK** tested on a **real Android device**. We will need either a user-provided keystore (kept out of Git) or confirmation to generate a local upload keystore outside the repo, plus a physical device connected via `adb`.
4. **Local Database Engine Choice:**
   - Recommendation: use `drift` or a repository interface with SQLite on Android and `shared_preferences`/JSON on Web so `flutter run -d chrome` works seamlessly alongside Android.
5. **Keylogger Status:**
   - `setup/keylogger/Windows/logs/2026-12-25__13-21-32.log` is currently 0 bytes and `klog_main.exe` was not running during the last commit. Run `setup/keylogger/Windows/run.ps1` if you want active session logging.
6. **App Branding Assets:**
   - No custom BuyRight Auto logo PNG/SVG exists yet in `assets/`. We can create a clean vector/CustomPainter logo in code and launcher icons for Android once approved.
7. **Target `PROMPT.md` cleanup:**
   - `PROMPT.md` still contains `<...>` placeholders for `Statement` and `Template`. We can keep using the full requirements you just sent as the authoritative spec.

---

## 9. Approval Gate

Do **not** write app code until this plan is approved. Before proceeding to Step 3, please confirm:
1. Are you okay with an **offline-first Flutter app** with local persistence + deterministic on-device engines and swappable interfaces for Firebase/AI/OCR/Push?
2. Do you have existing **Firebase / backend / AI API keys**, or should we keep those behind local adapters with clear disclaimers?
3. Should we proceed to **Step 3** once Flutter is installed on this machine?
