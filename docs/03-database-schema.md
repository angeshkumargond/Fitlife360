# FITLIFE 360 — Database Architecture (PostgreSQL / Supabase)

All tables use `UUID` primary keys (`gen_random_uuid()`), `created_at` / `updated_at` UTC timestamps, strict foreign keys, check constraints, performance indexes, and PostgreSQL Row-Level Security (RLS).

## Entity Relationship Overview

### 1. Users & Fitness Assessment (`202612100001_core_users_and_assessment.sql`)
- `user_profiles`: `id (PK -> auth.users.id)`, `full_name`, `avatar_url`, `preferred_language`, `theme_mode`, `account_status` (`active|restricted|deactivated`), `subscription_tier` (`free|premium`), `is_deleted`, `deleted_at`.
- `user_fitness_assessments`: `id`, `user_id (FK)`, `age`, `gender`, `height_cm`, `current_weight_kg`, `target_weight_kg`, `fitness_level` (`beginner|intermediate|advanced`), `primary_goal`, `secondary_goals[]`, `experience_level`, `preferred_location` (`home|gym|both|outdoor`), `available_equipment[]`, `workout_duration_min`, `preferred_days[]`, `injury_limitations`, `health_conditions`, `requires_medical_clearance`, `medical_clearance_acknowledged`, `is_current`.
- `user_preferences`: `user_id (PK/FK)`, `step_goal`, `daily_calorie_target`, `water_target_ml`, `unit_system` (`metric|imperial`), `workout_reminders_enabled`, `motivational_notifications_enabled`, `reminder_time`.
- `user_health_consents`: `id`, `user_id (FK)`, `consent_type` (`health_assessment|health_connect|healthkit|progress_photos|ai_personalization`), `granted`, `consent_version`, `granted_at`, `revoked_at`.

### 2. Exercise Library & 3D/Video Media (`202612100002_exercises_and_media.sql`)
- `exercise_categories`: `id`, `slug`, `name`, `name_hi`, `environment` (`home|gym|both`), `sort_order`, `is_active`.
- `muscle_groups`: `id`, `slug`, `name`, `name_hi`, `body_region`.
- `equipment`: `id`, `slug`, `name`, `name_hi`, `icon_url`, `image_url`, `is_home_friendly`.
- `exercises`: `id`, `slug`, `name`, `name_hi`, `description`, `category_id (FK)`, `environment` (`home|gym|both`), `difficulty` (`beginner|intermediate|advanced`), `primary_muscle_id (FK)`, `secondary_muscle_ids[]`, `equipment_ids[]`, `default_sets`, `default_reps`, `default_duration_sec`, `rest_duration_sec`, `is_premium`, `is_published`, `contraindications`, `beginner_variation`, `advanced_variation`, `thumbnail_url`.
- `exercise_instructions`: `id`, `exercise_id (FK)`, `language_code`, `starting_position`, `movement_steps (jsonb)`, `breathing_technique`, `correct_form_cues (jsonb)`, `common_mistakes (jsonb)`.
- `exercise_media`: `id`, `exercise_id (FK)`, `media_style` (`real_human|3d_character|muscle_highlight`), `character_gender` (`male|female|neutral`), `camera_angle` (`front|side|360`), `asset_type` (`mp4|webm|glb|image`), `quality_tier` (`sd|hd|uhd`), `url`, `duration_sec`, `is_verified_biomechanics`, `is_enabled`.
- `exercise_alternatives`: `id`, `exercise_id (FK)`, `alternative_exercise_id (FK)`, `reason` (`no_equipment|home_swap|joint_friendly|progression`).

### 3. Workouts, Programs & Logging (`202612100003_workouts_and_logging.sql`)
- `workout_programs`: `id`, `slug`, `title`, `title_hi`, `description`, `goal`, `environment` (`home|gym|both`), `difficulty`, `duration_days`, `days_per_week`, `session_minutes`, `is_premium`, `is_published`, `cover_image_url`.
- `workout_days`: `id`, `program_id (FK)`, `day_number`, `title`, `focus_area`, `is_rest_day`, `notes`.
- `workout_exercises`: `id`, `workout_day_id (FK)`, `exercise_id (FK)`, `sort_order`, `sets`, `reps_target`, `duration_sec`, `rest_sec`, `notes`.
- `user_program_enrollments`: `id`, `user_id (FK)`, `program_id (FK)`, `current_day`, `status` (`active|paused|completed`), `custom_schedule (jsonb)`.
- `workout_sessions`: `id`, `user_id (FK)`, `program_id (FK nullable)`, `workout_day_id (FK nullable)`, `title`, `environment`, `status` (`in_progress|completed|stopped_early|abandoned`), `stop_reason`, `perceived_fatigue` (1-5), `started_at`, `completed_at`, `total_duration_sec`, `estimated_calories_burned`.
- `workout_sets`: `id`, `session_id (FK)`, `exercise_id (FK)`, `set_number`, `reps_completed`, `weight_kg`, `duration_sec`, `rest_taken_sec`, `completed`.
- `personal_records`: `id`, `user_id (FK)`, `exercise_id (FK)`, `record_type` (`max_weight|max_reps|longest_hold`), `value`, `achieved_at`, `session_id (FK)`.
- `user_favorite_exercises`: `(user_id, exercise_id) PK`.

### 4. Diet, Indian Nutrition & Activity Tracking (`202612100004_nutrition_and_tracking.sql`)
- `food_categories`: `id`, `slug`, `name`, `name_hi`.
- `foods`: `id`, `name`, `name_hi`, `category_id (FK)`, `is_indian_staple`, `diet_tags[]` (`vegetarian|non_veg|vegan|high_protein`), `default_serving_label`, `default_serving_grams`, `is_verified`, `created_by_user_id (FK nullable)`.
- `nutrition_values`: `food_id (PK/FK)`, `calories_kcal`, `protein_g`, `carbs_g`, `fat_g`, `fiber_g`, `source_reference`.
- `diet_plans`: `id`, `slug`, `title`, `goal`, `diet_type`, `target_calories`, `macro_split (jsonb)`, `sample_meals (jsonb)`, `is_published`.
- `meals`: `id`, `user_id (FK)`, `meal_date`, `meal_type` (`breakfast|lunch|evening_snack|dinner`), `notes`, `is_photo_estimated`, `photo_url`.
- `meal_items`: `id`, `meal_id (FK)`, `food_id (FK nullable)`, `custom_food_name`, `servings`, `serving_grams`, `calories_kcal`, `protein_g`, `carbs_g`, `fat_g`, `fiber_g`, `is_estimated`, `user_confirmed`.
- `water_logs`: `id`, `user_id (FK)`, `logged_date`, `amount_ml`, `logged_at`.
- `weight_logs`: `id`, `user_id (FK)`, `weight_kg`, `logged_date`, `notes`.
- `body_measurements`: `id`, `user_id (FK)`, `measured_date`, `chest_cm`, `waist_cm`, `hips_cm`, `arms_cm`, `thighs_cm`, `private_photo_path`.
- `step_logs`: `id`, `user_id (FK)`, `log_date`, `steps`, `distance_m`, `duration_min`, `estimated_calories`, `data_source` (`manual|health_connect|healthkit|pedometer`), `is_estimated`.
- `activity_logs`: `id`, `user_id (FK)`, `activity_type`, `duration_min`, `distance_m`, `estimated_calories`, `data_source`, `logged_at`.
- `health_integrations`: `id`, `user_id (FK)`, `provider` (`health_connect|healthkit`), `is_connected`, `permissions_granted[]`, `last_synced_at`.

### 5. Challenges, AI Coach & Subscriptions (`202612100005_challenges_ai_and_subscriptions.sql`)
- `challenges`: `id`, `slug`, `title`, `title_hi`, `description`, `duration_days` (7/30/90), `category`, `is_premium`, `is_published`, `badge_name`, `badge_icon_url`.
- `challenge_tasks`: `id`, `challenge_id (FK)`, `day_number`, `title`, `task_type` (`workout|steps|water|mobility`), `target_value`, `exercise_id (FK nullable)`.
- `user_challenges`: `id`, `user_id (FK)`, `challenge_id (FK)`, `started_at`, `status`, `current_streak`, `completed_at`.
- `challenge_progress`: `id`, `user_challenge_id (FK)`, `task_id (FK)`, `completed_at`.
- `achievement_badges`: `id`, `slug`, `title`, `description`, `icon_url`, `rule_key`.
- `user_badges`: `(user_id, badge_id) PK`, `earned_at`.
- `ai_settings`: `id`, `provider`, `model_name`, `system_instructions`, `safety_instructions`, `daily_free_limit`, `daily_premium_limit`, `is_coach_enabled`, `is_food_photo_enabled`.
- `ai_conversations`: `id`, `user_id (FK)`, `title`, `created_at`, `updated_at`.
- `ai_messages`: `id`, `conversation_id (FK)`, `role` (`user|assistant|system`), `content`, `recommendation_cards (jsonb)`, `tokens_used`, `created_at`.
- `ai_usage_logs`: `id`, `user_id (FK)`, `feature` (`coach_chat|food_photo`), `tokens_used`, `estimated_cost_usd`, `created_at`.
- `subscription_plans`: `id`, `code`, `name`, `billing_period` (`free|monthly|annual|one_time`), `price_amount`, `currency`, `play_store_product_id`, `app_store_product_id`, `features (jsonb)`, `is_active`.
- `subscriptions`: `id`, `user_id (FK)`, `plan_id (FK)`, `status` (`active|trialing|cancelled|expired`), `provider` (`google_play|apple_iap|web|admin`), `external_subscription_id`, `current_period_start`, `current_period_end`.
- `payments`: `id`, `user_id (FK)`, `subscription_id (FK)`, `amount`, `currency`, `status`, `provider_tx_id`, `paid_at`.
- `coupons`: `id`, `code`, `discount_percent`, `max_redemptions`, `redeemed_count`, `valid_until`, `is_active`.

### 6. Admin RBAC, CMS, Notifications & Audit Logs (`202612100006_admin_rbac_cms_and_rls.sql`)
- `admin_roles`: `id`, `slug` (`super_admin|admin|content_manager|fitness_trainer|support_manager|analyst`), `name`, `description`.
- `admin_permissions`: `id`, `permission_key`, `description`.
- `admin_role_permissions`: `(role_id, permission_id) PK`.
- `admin_users`: `id`, `auth_user_id (FK nullable)`, `email`, `full_name`, `role_id (FK)`, `is_active`, `last_login_at`.
- `audit_logs`: `id`, `admin_user_id (FK)`, `action`, `entity_type`, `entity_id`, `details (jsonb)`, `ip_address`, `created_at`.
- `app_settings`: `key (PK)`, `value (jsonb)`, `updated_by`, `updated_at`.
- `notifications`: `id`, `title`, `body`, `target_audience` (`all|free|premium|beginners|inactive`), `scheduled_for`, `sent_at`, `status`, `created_by`.
- `content_pages`: `id`, `slug`, `content_type` (`banner|tip|quote|article|faq|policy|announcement`), `title`, `title_hi`, `body`, `body_hi`, `image_url`, `is_published`, `sort_order`.
