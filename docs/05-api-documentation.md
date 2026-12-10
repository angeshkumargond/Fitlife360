# FITLIFE 360 — API & Edge Function Documentation

## 1. Admin Dashboard REST API (`/api/*`)

All Admin API routes require a signed HTTP-only session cookie (`fitlife_admin_session`) and enforce RBAC permissions via `requirePermission(permissionKey)`. Every mutating request writes an immutable entry to `audit_logs`.

| Endpoint | Methods | Permission | Description |
|---|---|---|---|
| `/api/auth/login` | `POST` | Public | Verify admin email/password, issue signed session cookie, log login. |
| `/api/auth/logout` | `POST` | Authenticated | Clear admin session cookie. |
| `/api/auth/me` | `GET` | Authenticated | Return active admin profile, role, and permission keys. |
| `/api/analytics` | `GET` | `analytics.read` | User totals, DAU/MAU estimates, workout completions, popular exercises, revenue. |
| `/api/users` | `GET`, `PATCH` | `users.read` / `users.write` | Search/filter users; update `account_status` or `subscription_tier`. |
| `/api/exercises` | `GET`, `POST`, `PATCH`, `DELETE` | `exercises.read` / `exercises.write` | Full exercise CRUD, filters, muscle/equipment mapping, alternatives. |
| `/api/animations` | `GET`, `POST`, `PATCH`, `DELETE` | `media.write` | Manage MP4/WebM/GLB media records, male/female character views, muscle highlights, enable/disable toggle. |
| `/api/programs` | `GET`, `POST`, `PATCH`, `DELETE` | `programs.read` / `programs.write` | Workout program builder, daily plans, publish/unpublish. |
| `/api/foods` | `GET`, `POST`, `PATCH`, `DELETE` | `nutrition.write` | Indian food database & macro/fiber CRUD. |
| `/api/challenges` | `GET`, `POST`, `PATCH`, `DELETE` | `programs.write` | 7/30/90-day challenges, badge rewards, publish toggle. |
| `/api/cms` | `GET`, `POST`, `PATCH`, `DELETE` | `cms.write` | Banners, tips, quotes, articles, FAQs, policies. |
| `/api/notifications` | `GET`, `POST` | `notifications.write` | Create/schedule push notifications & view delivery log. |
| `/api/subscriptions` | `GET`, `POST`, `PATCH` | `billing.write` | Manage subscription plans, dynamic pricing, feature toggles, coupons. |
| `/api/ai-settings` | `GET`, `PATCH` | `ai.write` | Update AI provider/model, system/safety prompts, daily limits, feature flags. |
| `/api/settings` | `GET`, `PATCH` | `settings.write` | App name, colors, languages, maintenance mode, policies. |
| `/api/admin-roles` | `GET`, `POST` | `admin.manage` | List admin users, roles, audit logs; create admin accounts (Super Admin). |

## 2. Supabase Edge Functions (`supabase/functions/*`)

### `POST /functions/v1/ai-coach`
- **Auth:** Bearer Supabase User JWT.
- **Request:** `{ "conversationId": "uuid?", "message": "string", "includeUserContext": true }`
- **Behavior:** Checks `user_health_consents` (`ai_personalization`), enforces `ai_settings` daily usage limits per tier (`free` vs `premium`), injects safety instructions (no medical diagnosis, no crash diets, respects injuries), calls configured LLM API (or safe rule-based fallback if key absent), logs to `ai_messages` & `ai_usage_logs`.

### `POST /functions/v1/ai-food-estimate`
- **Auth:** Bearer Supabase User JWT.
- **Request:** `{ "imageBase64": "string", "mealType": "lunch" }`
- **Response:** `{ "is_estimated": true, "disclaimer": "Nutritional values are AI estimates. Review and edit before saving.", "items": [...] }`

### `POST /functions/v1/account-delete-export`
- **Auth:** Bearer Supabase User JWT.
- **Request:** `{ "action": "export" | "delete" }`
- **Behavior:** Exports all user-owned fitness/nutrition/measurement JSON records (`export`), or anonymizes/cascades user data and revokes auth user (`delete`).
