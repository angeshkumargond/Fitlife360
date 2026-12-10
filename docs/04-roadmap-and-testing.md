# FITLIFE 360 — Development Roadmap, Testing & Deployment Guide

## 1. Phased Implementation Roadmap

### Phase 1 — Core MVP (Implemented in Initial Build)
- [x] Normalized PostgreSQL / Supabase migrations (all 3 phases schema-ready) + realistic seed data.
- [x] Mobile Auth & Onboarding (Email/Password, Google Sign-In & Phone OTP hooks, Forgot Password, Logout, Account Deletion flow).
- [x] Guided 6-Step Fitness Assessment + Health Consent & Medical Clearance Guardrail.
- [x] Home Dashboard with Home/Gym Toggle, Today's Workout, Daily Summary, Step/Calorie/Water cards.
- [x] Home Workout & Gym Workout Modules + Exercise Library with search and multi-axis filters.
- [x] Exercise Detail with 3 Demonstration Styles (Real Video, 3D Character, Muscle Highlight + honest Pending Placeholder).
- [x] Immersive Active Workout Player (Timers, Weight/Rep Logging, Rest Timer, Previous Sets, Emergency Stop Safety Modal, Summary).
- [x] Basic Progress Dashboard (Weight log, Workout History, Streaks, PRs, Charts) & Multilingual Profile Settings (EN, HI, Hinglish + Light/Dark Theme).
- [x] Complete Next.js Admin Dashboard (Overview Analytics, Users, Exercises, Animation Media Manager, Programs, Nutrition DB, AI Coach Config, Challenges, CMS, Notifications, Subscriptions, General Settings, RBAC & Audit Logs).

### Phase 2 — Advanced Features (Architecture & UI Implemented, External Keys Configurable)
- [x] AI Personal Fitness Coach UI + Supabase Edge Function (`/ai-coach`) with medical/diet safety guardrails & local rule-based fallback.
- [x] Adaptive Workout Planner logic (missed day rescheduling, high-fatigue lighter recovery suggestion, home/gym swap).
- [x] Indian Food Database (Roti, Dal, Paneer, Poha, Upma, Idli, Dosa, Chicken, Eggs, Curd, Sprouts, etc.) + Meal Tracker + AI Food Photo Estimator endpoint (`/ai-food-estimate`).
- [x] Step Tracker + Health Connect / HealthKit service abstraction + tracked vs estimated labeling.
- [x] Fitness Challenges (7/30/90-day) & Subscription Plan Access Control.

### Phase 3 — Premium Experience (Schema & Integration Hooks Ready)
- [ ] Studio production of male/female rigged Blender `.glb` + `.mp4`/`.webm` assets via Rokoko/DeepMotion mocap & trainer validation.
- [ ] On-device offline video bundle downloader (selective per-program download).
- [ ] Wearable BLE / smartwatch sync & live Trainer Consultation booking.

---

## 2. Testing Strategy

| Layer | Coverage | How to Run |
|---|---|---|
| **Database SQL & Seed Verification** | Schema structure, foreign key integrity, seed completeness | `python tests/validate_sql_schema.py` |
| **Admin Dashboard Unit & API Tests** | RBAC permissions, Exercise/Program/Food/Settings CRUD, Audit Logging, Auth guardrails | `cd admin-dashboard; npm.cmd test` |
| **Admin Typecheck & Production Build** | TypeScript strict compilation, Next.js App Router build | `cd admin-dashboard; npm.cmd run build` |
| **Flutter Static & Widget/Unit Tests** | Theme tokens, Assessment safety rules, Workout timer/state logic, Repository fallbacks | `cd mobile_flutter; flutter test` *(requires Flutter SDK)* |

---

## 3. Installation & Deployment Guide

### A. Supabase Backend
1. Create a Supabase project at supabase.com.
2. Apply migrations in `supabase/migrations/` in numeric order (`0001` through `0006`) via Supabase CLI (`supabase db push`) or SQL Editor.
3. Run seeds in `supabase/seed/` (`01` through `03`).
4. Create Storage buckets: `exercise-media` (public CDN), `food-images` (public), `progress-photos` (private, RLS-protected per user).
5. Deploy Edge Functions (`supabase/functions/*`) and configure secrets (`LLM_API_KEY`, `LLM_PROVIDER`).

### B. Admin Dashboard (`admin-dashboard`)
1. Copy `.env.example` to `.env.local`.
2. Leave Supabase vars empty to test immediately with the built-in persistent local JSON dev store (`.local-data/`), OR fill `NEXT_PUBLIC_SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` for production PostgreSQL.
3. Run `npm.cmd install`, `npm.cmd run dev` (dev) or `npm.cmd run build && npm.cmd start` (production).
4. Deploy to Vercel, Cloudflare, or any Node.js container.

### C. Flutter Mobile App (`mobile_flutter`)
1. **Local Build (requires Flutter SDK 3.29+ and Android Studio):**
   - Run `flutter create --platforms=android .` (preserve `pubspec.yaml` & `lib/main.dart`), then `flutter pub get`.
   - Launch with `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...` (or omit for local demo mode).
   - Build release APK: `flutter build apk --release` or App Bundle: `flutter build appbundle --release`.
2. **Cloud APK Build via GitHub Actions (No Local Android Studio Required):**
   - Push this repository to GitHub (`main` or `master`).
   - Optionally add `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `MEDIA_CDN_URL` under **Settings → Secrets and variables → Actions**.
   - Open the **Actions** tab → **Build FITLIFE 360 Android APK** → **Run workflow** (or trigger on push) and download the `fitlife360-android-apk` artifact.
