# LIFELONG

LIFELONG is a cross-platform, multi-role healthcare application built with **Flutter** and **Riverpod**. It connects **Patient** and **Doctor** workflows around ESP32 IoT vital monitoring, structured clinical **SBAR** briefings, family health profiles, prescription tracking, and digital prescription writing.

> **Current Status:** Phase 1 (Frontend UI & in-memory Riverpod state layer) is complete, with demo role switchers removed and cross-portal state sync verified. Simulated telemetry and seeded records are active ahead of **Supabase** backend integration.
>
> **Scope Note:** Built as an academic/prototype application (non-production compliance scope; not HIPAA-certified).

---

## Tech Stack

### Implemented Now
- **App Framework & State:** Flutter (Dart), `flutter_riverpod` (`NotifierProvider`), `intl`
- **Design System:** Custom Material light theme (`AppTheme`, `AppColors`), responsive mobile (`< 820px`) and desktop/web (`>= 820px`) layouts
- **Local Verification:** `flutter analyze`, `flutter run` (Android emulator / mobile / web)

### Planned Full-App Stack
- **Database, Auth & Storage:** **Supabase** — PostgreSQL, Row Level Security (RLS), Supabase Auth, private Storage buckets, and `flutter_secure_storage` on device (`supabase_flutter`)
- **Backend Logic & Scheduling:** **Supabase Edge Functions** (Deno / TypeScript) + `pg_cron` / `pg_net` for recurring post-dose and appointment checks
- **Realtime Sync:** **Supabase Realtime** (`Postgres Changes` & `Broadcast`) for live consultation queues, Rx push, and vitals updates
- **Prescription OCR:** **Gemini** (`gemini-3.5-flash-lite` via Interactions API inside an Edge Function) using strict JSON Schema Structured Outputs (`google_mlkit_text_recognition` optional for offline mobile capture)
- **AI SBAR Briefings:** **Gemini** (`gemini-3.5-flash-lite` for fast generation or `gemini-4-hydrogen` for deeper reasoning) called server-side via Edge Function
- **Digital Rx PDF Export:** Client-side Dart PDF rendering uploaded directly to private Supabase Storage
- **ESP32 Sensor Streaming:** `flutter_blue_plus` (`flutter_blue_plus_winrt` on Windows) for BLE streaming from **ESP32** (`MAX30102` PPG + `MAX30205` temperature), or batched Wi-Fi HTTPS `POST` to an Edge Function
- **Notifications:** `flutter_local_notifications` (offline medication alarms & 60-minute post-dose checks) + `firebase_messaging` (FCM push alerts triggered via Edge Functions)
- **Telehealth Video Visits:** **LiveKit Cloud** WebRTC rooms with access tokens minted securely inside a Supabase Edge Function
- **Testing & Tooling:** `flutter analyze`, `flutter test`, and Supabase CLI for local migrations, RLS checks, and Edge Functions

---

## What Is Done (Phase 1 — Frontend & State Layer)

### Authentication & Provider Verification
- Separate **Patient** and **Doctor** login and registration flows routed through `AuthRoleGate` (`lib/main.dart`).
- Responsive split-layout login screen (`>= 820px`) with role-adaptive highlights panel and mobile card layout (`< 820px`).
- Patient registration collects blood group, known allergies, and emergency contact details, generating a Medical ID (`LL-XXXXX`).
- Doctor login and registration support **Medical Council** selection (`National Medical Commission (NMC)`, `State Medical Council`, and state councils) plus **Registration ID** format validation (default demo fallback `NMC-49201` when blank during development).
- Entered Doctor credentials propagate live into **Practice Settings**, **Second Opinion Sign-off**, and **Digital Rx** signatures.
- All demo role-switching toggles (`switchDemoRole()`, `onSwitchToPatient`, `onSwitchToDoctor`) have been removed across `auth_provider.dart`, `main.dart`, and `patient_profile_screen.dart`.

### Patient Portal
- **Emergency Medical ID & Family Care (`patient_profile_screen.dart`):** Manage isolated family profiles (`Self`, `Mother`, `Father`, plus an **Add Member** bottom sheet) with blood group, allergies, emergency contact, clipboard copy for Medical ID, and per-profile notification toggles (**Medicine Reminders**, **Post-Dose Checks**).
- **ESP32 Vitals Snapshot (`patient_health_screen.dart`):** Per-profile resting heart rate (bpm), SpO₂ (%), body temperature (°C), battery level, and connection badge (`Paired` / `Standby`).
- **Prescriptions & OCR Vault (`prescriptions_ocr_view.dart`):** Stores prescription records with parsed medications, clinic/doctor metadata, and vital cross-check alerts.
- **Medication Reminders & Post-Dose Checks:** Toggle taken state with dynamic 60-minute post-dose IoT check notes.
- **Appointments:** Book and cancel `In-Person` or `Video Visit` consultations with optional **14-day IoT & SBAR sharing**.

### Doctor Portal
- **Responsive Navigation Shell (`doctor_shell.dart`):** Dedicated workspace housing queue, patients registry, second opinions, and practice settings.
- **Consultation Queue & Patient Registry:** Tracks total, completed, and remaining consultations; searchable patient directory (name, Medical ID, or primary condition); consultation status updates (`pending` / `completed`).
- **Patient Case & AI SBAR Brief:** Structured **Situation, Background, Assessment, Recommendation** briefings with source citations alongside 7-day HR (min/avg/max), SpO₂, body temperature, and anomaly counts.
- **Digital Prescription Writer (`prescription_writer_screen.dart`):**
    - Automatic allergy cross-reaction checks (Penicillin, Aspirin, Sulfa drugs).
    - Add, edit, and remove medication drafts (dosage, route, frequency, duration, reminder time, purpose, safety warning, 60-min post-dose IoT pulse check toggle).
    - Follow-up mode (`In-Person` / `Video Visit`), quick duration presets, and custom date picker.
    - Digital signature block (`CustomPainter`) displaying verified provider name, registration ID, and medical council.
    - Split-view **Live Rx Preview** on wide screens (`>= 820px`) and a **Preview Rx** modal bottom sheet on mobile.
- **Second Opinion Inbox & Practice Settings:** Manage consultation days/hours, `Video Visit` and `In-Clinic` availability, consultation fee (INR), and IoT alert thresholds.

### Live Cross-Portal State Sync
- **`doctorPortalProvider`:** Listens to both `patientDashboardProvider` and `authProvider` — mirrors patient vitals/allergy/emergency-contact updates, inserts newly booked appointments into the queue, removes cancelled pending bookings, and pushes issued Digital Rx documents + medication reminders directly into the linked patient's portal.
- **`patientDashboardProvider`:** Uses `ref.read(authProvider)` + `ref.listen<AuthSession>` instead of `ref.watch`, ensuring logging out or switching between accounts updates `profile_self` without resetting appointments, prescriptions, reminders, vitals, or added family members to seed data.

---

## Project Structure

```text
lib/
├── core/
│   └── theme/                  # app_colors.dart, app_theme.dart
├── features/
│   ├── auth/
│   │   └── screens/            # login_screen.dart, register_screen.dart
│   ├── doctor/
│   │   ├── doctor_shell.dart   # Responsive doctor navigation shell
│   │   └── screens/            # Queue, patients, case SBAR,
│   │                           # prescription_writer_screen.dart,
│   │                           # second_opinion_inbox_screen.dart,
│   │                           # doctor_practice_settings_screen.dart
│   └── patient/
│       ├── patient_shell.dart  # Responsive patient navigation shell
│       └── screens/            # patient_health_screen.dart,
│                               # patient_profile_screen.dart,
│                               # prescriptions_ocr_view.dart
├── models/                     # patient_models.dart, doctor_portal_models.dart
├── providers/                  # auth_provider.dart, patient_provider.dart,
│                               # doctor_portal_provider.dart
├── shared/
│   └── widgets/                # lifelong_button.dart, lifelong_card.dart,
│                               # responsive_shell.dart, status_pill.dart
└── main.dart                   # ProviderScope & AuthRoleGate