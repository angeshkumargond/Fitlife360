# FITLIFE 360 — Technical Architecture & Requirements Analysis

> **Tagline:** "Your Personal Fitness Coach – Anytime, Anywhere."  
> **Core Philosophy:** One Application. Every Fitness Goal.

---

## 1. Complete Requirements Analysis

FITLIFE 360 unifies 10+ fragmented fitness categories (home workouts, gym strength training, AI coaching, Indian diet/nutrition tracking, step/activity tracking, 3D/video exercise guidance, challenges, and progress analytics) into a single modular ecosystem powered by a shared PostgreSQL/Supabase backend and managed via a comprehensive Admin Dashboard.

### Target User Segments
- **Experience levels:** Beginner (never visited a gym), Intermediate, Advanced.
- **Training environments:** Home (no equipment / minimal gear), Gym (machines, barbells, cables), Both Home & Gym, Outdoor.
- **Goals:** Weight management, Muscle building, Strength development, General fitness, Stamina, Flexibility & mobility, Cardiovascular fitness, Healthy lifestyle maintenance.
- **Localization priority:** India-first (English, Hindi, Hinglish at launch; extensible to Bengali, Marathi, Tamil, Telugu, Gujarati, Punjabi) + Indian Food Database.

### Core Non-Functional Mandates
1. **Safety & Medical Integrity:** No medical diagnoses, no medicine/supplement prescriptions, no crash diets, no unsafe auto-weight jumps, explicit injury/health consent + medical clearance prompts, and an **Emergency Stop** button during active workouts for pain/dizziness.
2. **Asset Honesty:** Never fabricate biomechanics with generic AI images or incorrect 3D animations. Unassigned 3D/video assets show a professionally designed placeholder clearly labeled **"Approved demonstration pending"** until uploaded by Admin.
3. **Zero Hardcoded Content or Secrets:** Exercises, programs, categories, animations, nutrition entries, subscription plans/prices, AI system prompts, and translations are all Admin-managed. Secrets live strictly in server-side environment variables.
4. **Offline-Aware & Low-End Device Friendly:** Lazy loading, paginated queries, CDN-delivered compressed MP4/WebM/GLB assets, no bulk video downloads by default, and offline caching only for selected workouts.

---

## 2. Detailed Technical Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           CLIENT LAYER                                  │
├───────────────────────────────────┬─────────────────────────────────────┤
│  Mobile App (Flutter / Dart)      │  Admin Dashboard (Next.js / TS)     │
│  - Android-first, iOS-ready       │  - React 19, Tailwind CSS, RBAC     │
│  - Riverpod state management      │  - Server Route Handlers / Actions  │
│  - GoRouter navigation            │  - Responsive (Desktop/Tablet/Mob)  │
│  - Health Connect / HealthKit     │  - Media Uploader & Previewer       │
│  - Bilingual/Multilingual (l10n)  │  - Audit Logging & Analytics        │
└─────────────────┬─────────────────┴──────────────────┬──────────────────┘
                  │ HTTPS (TLS 1.3)                    │ HTTPS + Service Role
                  ▼                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                      BACKEND & API LAYER (Supabase)                     │
│  - Supabase Auth (Email/Pass, Google OAuth, Phone OTP, JWT + Refresh)   │
│  - PostgREST Auto-API with strict PostgreSQL Row-Level Security (RLS)   │
│  - Supabase Edge Functions (Deno/TS):                                   │
│      * /ai-coach          (LLM proxy, safety filter, consent check)     │
│      * /ai-food-estimate  (Vision LLM meal estimation w/ disclaimer)    │
│      * /account-delete-export (GDPR/DPDP data export & cascade delete)  │
│  - Supabase Storage + CDN (public/signed buckets for video, GLB, img)   │
└───────────────────────────────────┬─────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATABASE LAYER (PostgreSQL 15+)                      │
│  Normalized schema across 8 domains:                                    │
│  1. Users & Assessments    2. Exercises & Media    3. Workouts & Logs   │
│  4. Nutrition & Water      5. Activity & Body      6. Challenges/Badges │
│  7. AI Coach & Usage       8. Billing, CMS & Admin RBAC/Audit           │
└─────────────────────────────────────────────────────────────────────────┘
```

### Architectural Separation (Mobile & Admin)
- **Mobile (`mobile_flutter/`):** Clean feature-first modular layout separating:
  - `core/` (theme, router, localization, network/supabase client, error handling, env config)
  - `data/` (DTOs, repositories with Supabase + offline/demo fallback)
  - `domain/` (entities, safety/progression rules, adaptive plan engine)
  - `presentation/` (screens, reusable widgets, Riverpod providers)
- **Admin (`admin-dashboard/`):** Next.js App Router separating:
  - `src/lib/auth/` (RBAC permissions matrix, session verification, audit logger)
  - `src/lib/data/` (repository abstraction supporting Supabase PostgreSQL in production and a persistent local JSON store in `.local-data/` when Supabase env vars are unconfigured)
  - `src/app/api/` (validated REST API route handlers for every admin module)
  - `src/app/(dashboard)/` & `src/components/` (modular UI views & shared design primitives)

---

## 3. External Services & API Requirements

| Service / Capability | Recommended Provider | Purpose | Fallback / Dev Mode |
|---|---|---|---|
| **Primary Auth, DB & Storage** | Supabase (PostgreSQL, GoTrue, Storage) | Auth, RLS database, media buckets, Edge Functions | Local JSON store in Admin + Demo Repository in Flutter |
| **Media CDN & Transcoding** | Cloudflare CDN / Bunny Stream (optional over Supabase Storage) | Adaptive MP4/WebM & GLB delivery for low-bandwidth regions | Direct Supabase public/signed storage URLs |
| **AI Fitness Coach & Food Photo** | OpenAI API / Google Gemini API (via Edge Function) | Personalized Q&A, workout adaptation, meal photo macro estimation | Structured rule-based fitness fallback + explicit "AI API not configured" notice |
| **3D / Mocap Pipeline (Offline Prod)** | Rokoko / DeepMotion + Blender | Trainer mocap -> rigged male/female GLB & MP4/WebM renders | Admin upload + "Demonstration pending" placeholder |
| **Mobile Health Integrations** | Android Health Connect (`health` pkg), Apple HealthKit | Step count, walking distance, active calories sync | Manual step/activity logging + estimated pace/calories |
| **Payments & Billing** | Google Play Billing (Android), StoreKit / Apple IAP (iOS), Razorpay/Stripe (Web) | Monthly/Annual subscriptions & special programs | Admin-managed plan catalog + server receipt verification hook |
| **Push Notifications** | Firebase Cloud Messaging (FCM) + APNs | Workout reminders, challenge nudges, announcements | Admin notification queue & template log |

---

## 4. Technical Limitations & Dependencies

1. **Local Build Environment Constraints (Current Machine):**
   - **Node.js (v26.13.1), npm (v11.20.0), Python (3.12.10), and Git** are installed and operational — meaning the Next.js Admin Dashboard, backend APIs, TypeScript checks, and database/API automated tests can be built and verified directly here.
   - **Flutter SDK, Dart SDK, Java JDK, Android SDK, Docker, and Supabase CLI are NOT installed** on this workstation. Consequently, `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk` cannot be executed locally until the Flutter & Android toolchains are installed. All Flutter code will be written to strict Flutter 3.x / Dart 3.x standards and statically verified via script, with exact setup commands documented.
2. **External API Keys:** No live Supabase project, LLM API key, or Google/Apple store credentials are provisioned in this workspace. All external integrations implement clean environment-variable interfaces (`process.env` / `--dart-define`) and honest development fallbacks without pretending external calls succeeded.
3. **3D Assets & Real Trainer Videos:** Actual `.mp4`, `.webm`, and `.glb` exercise biomechanics files require external studio/Blender production. The platform implements the full asset schema, upload/assignment workflow, player tabs, and honest "Unavailable / Pending Approval" states.
4. **Health Connect & Play Billing Testing:** Android Health Connect and Google Play Billing require physical Android devices (or Play Console internal test tracks) with Google Play Services; unit-testable service interfaces are provided.
