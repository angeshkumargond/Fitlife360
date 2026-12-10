# FITLIFE 360 — Complete Application Sitemap & Screen-by-Screen UI/UX Plan

---

## 1. Visual Design System

| Token | Hex | Usage |
|---|---|---|
| Primary Background | `#071B36` | Dark mode scaffold, splash, active workout backdrop |
| Secondary Background | `#102A43` | Elevated cards, bottom sheets, dark nav bars |
| Primary Accent | `#16A58A` | Primary CTAs, completed states, active progress rings |
| Secondary Accent | `#0878E8` | Links, secondary actions, gym mode indicator, info pills |
| Highlight | `#FFD600` | Streaks, badges, PR markers, Pro/Premium tags |
| Primary Text | `#FFFFFF` | Headings & primary copy (dark mode) |
| Secondary Text | `#B8C7D9` | Subtitles, metadata, labels (dark mode) |
| Light Background | `#F5F8FC` | Light mode scaffold (paired with `#FFFFFF` cards & `#071B36` text) |

- **Typography:** `Poppins` (headings/metrics) + `Inter` (body/UI) + `Roboto` fallback via `google_fonts`.
- **Accessibility & Beginner Clarity:** Minimum 48dp touch targets, clear headings, inline contextual help tooltips, empty/loading/error states on every data screen, and an Emergency Stop button in Active Workouts.

---

## 2. Mobile Application Sitemap

```
/splash
├── /onboarding (3-slide value intro + language selector)
├── /auth
│   ├── /auth/login (Email/Pass, Google Sign-In, Phone OTP)
│   ├── /auth/register
│   └── /auth/forgot-password
├── /assessment (6-step guided wizard + health consent)
└── /(tabs) [5-Tab Persistent Bottom Navigation]
    ├── 1. /home (Home Dashboard)
    │   ├── /home/todays-workout
    │   └── /home/water-quick-log
    ├── 2. /workouts (Workouts & Exercise Library)
    │   ├── /workouts/programs/:id (Program Detail & Daily Schedule)
    │   ├── /workouts/exercises/:id (Exercise Detail + 3-Style Media Viewer)
    │   └── /workouts/active/:sessionId (Immersive Active Workout Player + Emergency Stop)
    │       └── /workouts/summary/:sessionId
    ├── 3. /coach (AI Personal Fitness Coach)
    │   └── /coach/history
    ├── 4. /progress (Progress, Nutrition & Activity Hub)
    │   ├── /progress/nutrition (Indian Food DB, Meal Logs, AI Photo Estimate)
    │   ├── /progress/steps (Step Tracker & Health Connect Sync)
    │   ├── /progress/measurements (Weight, Body Measurements, Private Photos)
    │   ├── /progress/challenges (7/30/90-Day Challenges & Badges)
    │   └── /progress/weekly-report
    └── 5. /profile (Profile & Settings)
        ├── /profile/edit-assessment
        ├── /profile/language (EN, HI, Hinglish + future Indian languages)
        ├── /profile/notifications
        ├── /profile/subscription (Free vs Premium Plans)
        └── /profile/privacy-and-data (Consent, Data Export, Account Deletion)
```

---

## 3. Screen-by-Screen UI/UX Plan (Mobile)

### Phase 1 Screens (Core MVP)
1. **Splash & Welcome (`/splash`, `/onboarding`)**: Brand logo, tagline, language quick-pick (EN/HI/Hinglish), 3 crisp slides (Home+Gym, 3D Form Guidance, AI Coach & Nutrition), Skip / Get Started.
2. **Auth Screens (`/auth/*`)**: Clean dark `#071B36` card layout, Email/Password fields with validation, Google Sign-In & Phone OTP triggers, Forgot Password flow.
3. **Fitness Assessment Wizard (`/assessment`)**: Progress bar across 6 steps:
   - Step 1: Name, Age, Gender (with explanation why BMR/calorie estimates use it), Height, Weight, Optional Target Weight.
   - Step 2: Fitness Level & Experience.
   - Step 3: Primary Goal(s) (8 selectable chips).
   - Step 4: Location (Home / Gym / Both / Outdoor) & Available Equipment multi-select.
   - Step 5: Weekly Availability (minutes/session + preferred days).
   - Step 6: Injury/Health Limitations, Explicit Health Data Consent Checkbox, and Medical Clearance Notice (blocks high-intensity auto-plans if risk indicated until acknowledged).
4. **Home Dashboard (`/home`)**:
   - Header: Personalized greeting ("Good Evening, Aarav"), avatar, **Home / Gym Instant Mode Toggle** (`#16A58A` vs `#0878E8`), streak pill (`#FFD600`).
   - Hero Card: **Today's Workout** (title, duration, difficulty, target muscles, **"Start Workout"** CTA).
   - Daily Rings Row: Steps (vs user's custom goal), Calories (est.), Water intake (`+250ml` quick button).
   - Recommended Workout & Active Challenge cards.
   - Weekly consistency strip & Diet summary snapshot.
5. **Workouts & Exercise Library (`/workouts`)**:
   - Top search bar + Home / Gym / Programs / All Exercises segmented control.
   - Horizontal filter chips: Muscle Group, Difficulty, Equipment, Duration (`5m`, `10m`, `15m`, `20m`, `30m+`).
   - Program carousel (7-Day Beginner, 30-Day Home, 30-Day Gym, 90-Day Transformation) + Exercise grid/list cards with difficulty badge, equipment tag, and thumbnail/animation availability badge.
6. **Exercise Detail Screen (`/workouts/exercises/:id`)**:
   - Top Media Stage with **3 Demonstration Mode Tabs**:
     1. *Real Trainer Video* (Front / Side toggle)
     2. *3D Animated Character* (Male / Female toggle + Slow-Mo `0.5x`/`1x` + Repeat + 360° badge)
     3. *Muscle & Skeleton Highlight* (Primary vs Secondary muscles highlighted; shows honest "Approved demonstration pending" card when asset not yet uploaded)
   - Quick stats: Target/Secondary muscles, Equipment, Sets x Reps, Rest Duration.
   - Expandable Accordions: Step-by-step Instructions, Correct Form & Breathing, Common Mistakes, Cautions/Contraindications, Alternative Exercises (tappable), Favorite button, **"Start Single Exercise"** CTA.
7. **Active Workout Player (`/workouts/active/:sessionId`)**:
   - Top Bar: Progress segments, Pause/Resume, **Emergency Stop / Feeling Pain or Dizziness** button (always reachable in 1 tap).
   - Center: Exercise demonstration viewer + Live Countdown or Rep Counter + Current Set (`Set 2 of 4`) + Previous workout weight/reps reference.
   - Interactive Logger: Weight (kg/lbs), Reps completed, "Complete Set" -> triggers automated **Rest Timer** with `+15s` / `Skip Rest`.
   - Up Next preview bar + Skip Exercise.
   - **Emergency Stop Dialog**: Asks if user feels pain, dizziness, or discomfort -> immediately pauses/ends safely, logs partial session, suggests rest & medical advice if needed.
   - **Workout Summary**: Duration, completed sets, total volume, personal records earned (`#FFD600`), perceived fatigue check (feeds adaptive planner).
8. **Progress Screen (`/progress`)**:
   - Summary KPIs: Current vs Target Weight, Streak, Completed Workouts, Active Minutes.
   - Weight Progress Chart & Weekly Workout Bar Chart (`fl_chart`).
   - Recent Workout History list + PR Trophy cabinet + Quick links to Nutrition, Steps, Body Measurements, Challenges.
9. **Profile & Settings (`/profile`)**:
   - Account summary, Subscription badge (Free / Premium), Language selector (EN / HI / Hinglish), Dark/Light Theme switch, Re-take Fitness Assessment, Notification Preferences, Privacy Policy / Terms / Data Export / Delete Account.

### Phase 2 & 3 Integrated Screens
10. **AI Personal Fitness Coach (`/coach`)**: Chat interface, quick prompt chips ("What should I do today?", "Chest alternatives?", "Post-workout Indian meal?"), structured Workout/Exercise/Nutrition recommendation cards, Safety disclaimer banner, Conversation History drawer, Voice Input trigger.
11. **Diet & Nutrition (`/progress/nutrition`)**: Daily Calorie & Macro bars (Protein, Carbs, Fat, Fiber) + Water log, 4 meal slots (Breakfast, Lunch, Evening Snacks, Dinner), Indian Food Search (Roti, Dal, Paneer, Poha, Idli, etc. with serving multipliers), Custom Food creation, Favorite Meals, AI Food Photo Analysis modal (clearly marked "Estimated values — verify & edit").
12. **Step Tracker (`/progress/steps`)**: Daily ring vs custom goal (3k/5k/8k/10k+), distance, estimated calories, pace, Health Connect / HealthKit permission card, Tracked vs Estimated badge, Weekly/Monthly bar chart.

---

## 4. Admin Dashboard Sitemap (Next.js)

```
/login (Role-based Admin Sign-In)
/dashboard (KPI Overview: Users, DAU/MAU, Workouts, Subscriptions, Retention)
/users (User Search, Filters, Profile/History, Status/Restrictions)
/exercises (Full Exercise CRUD, Categories, Muscles, Equipment, Alternatives)
/animations (Video/GLB/Thumbnail Uploader, Male/Female/View/Muscle Asset Mapping)
/programs (Workout Programs, Daily Splits, Rest Days, Publish Toggle)
/nutrition (Indian Food Database CRUD, Serving Sizes, Diet Plans)
/ai-coach (Provider Config, System/Safety Prompts, Usage Limits, Cost Controls)
/challenges (Challenge Builder, Tasks, Badges, Rewards)
/cms (Banners, Tips, Quotes, Articles, FAQs, Announcements)
/notifications (Push Templates, Audience Targeting, Schedule & History)
/subscriptions (Plans, Dynamic Pricing, Coupons, Feature Access Matrix)
/settings (App Name/Branding, Colors, Policies, Languages, Maintenance Mode)
/admin-roles (RBAC Roles, Admin Users, Activity Audit Logs)
```
