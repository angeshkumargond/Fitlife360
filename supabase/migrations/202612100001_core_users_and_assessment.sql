-- FITLIFE 360 Migration 0001: Core Users, Fitness Assessments, Preferences & Consents
-- Requires PostgreSQL 15+ / Supabase Auth

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Shared updated_at trigger helper
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- User Profiles (1:1 with auth.users)
CREATE TABLE IF NOT EXISTS public.user_profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT,
  phone TEXT,
  full_name TEXT NOT NULL DEFAULT '',
  avatar_url TEXT,
  preferred_language TEXT NOT NULL DEFAULT 'en'
    CHECK (preferred_language IN ('en', 'hi', 'hinglish', 'bn', 'mr', 'ta', 'te', 'gu', 'pa')),
  theme_mode TEXT NOT NULL DEFAULT 'dark'
    CHECK (theme_mode IN ('dark', 'light', 'system')),
  account_status TEXT NOT NULL DEFAULT 'active'
    CHECK (account_status IN ('active', 'restricted', 'deactivated')),
  subscription_tier TEXT NOT NULL DEFAULT 'free'
    CHECK (subscription_tier IN ('free', 'premium')),
  onboarding_completed BOOLEAN NOT NULL DEFAULT FALSE,
  is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
  deleted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_user_profiles_updated_at
  BEFORE UPDATE ON public.user_profiles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- User Fitness Assessments (versioned history; one active assessment per user)
CREATE TABLE IF NOT EXISTS public.user_fitness_assessments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  age INTEGER CHECK (age BETWEEN 13 AND 100),
  gender TEXT CHECK (gender IN ('male', 'female', 'other', 'prefer_not_to_say')),
  height_cm NUMERIC(5,2) CHECK (height_cm BETWEEN 90 AND 250),
  current_weight_kg NUMERIC(5,2) CHECK (current_weight_kg BETWEEN 25 AND 350),
  target_weight_kg NUMERIC(5,2) CHECK (target_weight_kg BETWEEN 25 AND 350),
  fitness_level TEXT NOT NULL DEFAULT 'beginner'
    CHECK (fitness_level IN ('beginner', 'intermediate', 'advanced')),
  primary_goal TEXT NOT NULL DEFAULT 'general_fitness'
    CHECK (primary_goal IN (
      'weight_management', 'muscle_building', 'strength_development',
      'general_fitness', 'improve_stamina', 'flexibility_mobility',
      'cardiovascular_fitness', 'healthy_lifestyle'
    )),
  secondary_goals TEXT[] NOT NULL DEFAULT '{}',
  workout_experience TEXT,
  preferred_location TEXT NOT NULL DEFAULT 'home'
    CHECK (preferred_location IN ('home', 'gym', 'both', 'outdoor')),
  available_equipment TEXT[] NOT NULL DEFAULT '{no_equipment}',
  workout_duration_min INTEGER NOT NULL DEFAULT 20 CHECK (workout_duration_min BETWEEN 5 AND 180),
  preferred_days TEXT[] NOT NULL DEFAULT '{mon,wed,fri}',
  injury_limitations TEXT,
  exercise_restrictions TEXT,
  health_conditions TEXT,
  requires_medical_clearance BOOLEAN NOT NULL DEFAULT FALSE,
  medical_clearance_acknowledged BOOLEAN NOT NULL DEFAULT FALSE,
  is_current BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_assessments_user_current ON public.user_fitness_assessments(user_id, is_current);

CREATE TRIGGER trg_assessments_updated_at
  BEFORE UPDATE ON public.user_fitness_assessments
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- User Preferences
CREATE TABLE IF NOT EXISTS public.user_preferences (
  user_id UUID PRIMARY KEY REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  step_goal INTEGER NOT NULL DEFAULT 6000 CHECK (step_goal BETWEEN 1000 AND 50000),
  daily_calorie_target INTEGER CHECK (daily_calorie_target BETWEEN 1000 AND 6000),
  water_target_ml INTEGER NOT NULL DEFAULT 2500 CHECK (water_target_ml BETWEEN 500 AND 8000),
  unit_system TEXT NOT NULL DEFAULT 'metric' CHECK (unit_system IN ('metric', 'imperial')),
  workout_reminders_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  motivational_notifications_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  challenge_reminders_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  weekly_report_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  reminder_time TIME NOT NULL DEFAULT '07:30:00',
  voice_guidance_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_user_preferences_updated_at
  BEFORE UPDATE ON public.user_preferences
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- Explicit Consent Records for Health & AI Data
CREATE TABLE IF NOT EXISTS public.user_health_consents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  consent_type TEXT NOT NULL CHECK (
    consent_type IN ('health_assessment', 'health_connect', 'healthkit', 'progress_photos', 'ai_personalization', 'terms_privacy')
  ),
  granted BOOLEAN NOT NULL,
  consent_version TEXT NOT NULL DEFAULT 'v1.0',
  purpose_summary TEXT NOT NULL,
  granted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  revoked_at TIMESTAMPTZ
);

CREATE INDEX idx_consents_user_type ON public.user_health_consents(user_id, consent_type);
