# FITLIFE 360

**"Your Personal Fitness Coach – Anytime, Anywhere."**

A complete, modular fitness ecosystem combining **Home Workouts**, **Gym Workouts**, **3D/Video Exercise Guidance**, an **AI Personal Fitness Coach**, **Indian Diet & Nutrition Tracking**, **Step & Activity Tracking**, **Progress Analytics**, **Challenges**, and a full **Admin Dashboard**.

## Repository Structure

- [`docs/`](docs/01-architecture.md) — Architecture, Sitemap & UI/UX Plan, Database Schema, Roadmap, API Docs
- [`supabase/`](supabase/) — PostgreSQL migrations (`0001`–`0006`), realistic seed data (`01`–`03`), and Deno Edge Functions
- [`admin-dashboard/`](admin-dashboard/) — Next.js + TypeScript + Tailwind CSS Admin Dashboard with RBAC, Audit Logs, and local dev store fallback
- [`mobile_flutter/`](mobile_flutter/) — Modular Flutter + Dart mobile application (Android-first, iOS-ready, EN/HI/Hinglish l10n, Light/Dark theme)
- [`tests/`](tests/) — Schema & static consistency validators

## Quick Start (Admin Dashboard)

```powershell
cd admin-dashboard
npm.cmd install
npm.cmd run dev
```

Default seeded local demo Admin login (development fallback mode only — change in production):
- **Email:** `superadmin@fitlife360.app`
- **Password:** `FitLifeAdmin!2026`

See [`docs/04-roadmap-and-testing.md`](docs/04-roadmap-and-testing.md) for full Supabase, Flutter, and production deployment instructions.
