-- FITLIFE 360 Migration 0002: Exercise Library, Categories, Muscles, Equipment & 3D/Video Media

CREATE TABLE IF NOT EXISTS public.exercise_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  name_hi TEXT,
  environment TEXT NOT NULL DEFAULT 'both' CHECK (environment IN ('home', 'gym', 'both')),
  icon_name TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.muscle_groups (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  name_hi TEXT,
  body_region TEXT NOT NULL CHECK (body_region IN ('upper', 'core', 'lower', 'full_body', 'cardio')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.equipment (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  name_hi TEXT,
  is_home_friendly BOOLEAN NOT NULL DEFAULT TRUE,
  image_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.exercises (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  name_hi TEXT,
  description TEXT NOT NULL,
  description_hi TEXT,
  category_id UUID REFERENCES public.exercise_categories(id) ON DELETE SET NULL,
  environment TEXT NOT NULL DEFAULT 'home' CHECK (environment IN ('home', 'gym', 'both')),
  difficulty TEXT NOT NULL DEFAULT 'beginner' CHECK (difficulty IN ('beginner', 'intermediate', 'advanced')),
  primary_muscle_id UUID REFERENCES public.muscle_groups(id) ON DELETE SET NULL,
  secondary_muscle_ids UUID[] NOT NULL DEFAULT '{}',
  equipment_ids UUID[] NOT NULL DEFAULT '{}',
  default_sets INTEGER NOT NULL DEFAULT 3 CHECK (default_sets BETWEEN 1 AND 20),
  default_reps TEXT NOT NULL DEFAULT '12',
  default_duration_sec INTEGER CHECK (default_duration_sec IS NULL OR default_duration_sec BETWEEN 5 AND 3600),
  rest_duration_sec INTEGER NOT NULL DEFAULT 45 CHECK (rest_duration_sec BETWEEN 5 AND 600),
  estimated_calories_per_min NUMERIC(4,2) NOT NULL DEFAULT 5.0,
  contraindications TEXT,
  beginner_variation TEXT,
  advanced_variation TEXT,
  thumbnail_url TEXT,
  is_premium BOOLEAN NOT NULL DEFAULT FALSE,
  is_published BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_exercises_env_diff ON public.exercises(environment, difficulty, is_published);
CREATE INDEX idx_exercises_category ON public.exercises(category_id);
CREATE INDEX idx_exercises_primary_muscle ON public.exercises(primary_muscle_id);

CREATE TRIGGER trg_exercises_updated_at
  BEFORE UPDATE ON public.exercises
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.exercise_instructions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  exercise_id UUID NOT NULL REFERENCES public.exercises(id) ON DELETE CASCADE,
  language_code TEXT NOT NULL DEFAULT 'en',
  starting_position TEXT NOT NULL,
  movement_steps JSONB NOT NULL DEFAULT '[]',
  breathing_technique TEXT NOT NULL,
  correct_form_cues JSONB NOT NULL DEFAULT '[]',
  common_mistakes JSONB NOT NULL DEFAULT '[]',
  UNIQUE (exercise_id, language_code)
);

-- Stores real trainer videos, 3D character renders/GLBs, and muscle-highlight assets.
-- Note: Only assets verified by a fitness professional should have is_verified_biomechanics = TRUE.
CREATE TABLE IF NOT EXISTS public.exercise_media (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  exercise_id UUID NOT NULL REFERENCES public.exercises(id) ON DELETE CASCADE,
  media_style TEXT NOT NULL CHECK (media_style IN ('real_human', '3d_character', 'muscle_highlight')),
  character_gender TEXT NOT NULL DEFAULT 'neutral' CHECK (character_gender IN ('male', 'female', 'neutral')),
  camera_angle TEXT NOT NULL DEFAULT 'front' CHECK (camera_angle IN ('front', 'side', '360')),
  asset_type TEXT NOT NULL CHECK (asset_type IN ('mp4', 'webm', 'glb', 'image')),
  quality_tier TEXT NOT NULL DEFAULT 'hd' CHECK (quality_tier IN ('sd', 'hd', 'uhd')),
  url TEXT NOT NULL,
  duration_sec INTEGER,
  is_verified_biomechanics BOOLEAN NOT NULL DEFAULT FALSE,
  is_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_exercise_media_exercise ON public.exercise_media(exercise_id, media_style, is_enabled);

CREATE TABLE IF NOT EXISTS public.exercise_alternatives (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  exercise_id UUID NOT NULL REFERENCES public.exercises(id) ON DELETE CASCADE,
  alternative_exercise_id UUID NOT NULL REFERENCES public.exercises(id) ON DELETE CASCADE,
  reason TEXT NOT NULL DEFAULT 'home_swap'
    CHECK (reason IN ('no_equipment', 'home_swap', 'joint_friendly', 'progression', 'regression')),
  CHECK (exercise_id <> alternative_exercise_id),
  UNIQUE (exercise_id, alternative_exercise_id)
);
