-- FITLIFE 360 Migration 0003: Workout Programs, Daily Plans, Sessions, Sets & PRs

CREATE TABLE IF NOT EXISTS public.workout_programs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  title_hi TEXT,
  description TEXT NOT NULL,
  goal TEXT NOT NULL,
  environment TEXT NOT NULL DEFAULT 'home' CHECK (environment IN ('home', 'gym', 'both')),
  difficulty TEXT NOT NULL DEFAULT 'beginner' CHECK (difficulty IN ('beginner', 'intermediate', 'advanced')),
  duration_days INTEGER NOT NULL DEFAULT 30 CHECK (duration_days BETWEEN 1 AND 365),
  days_per_week INTEGER NOT NULL DEFAULT 4 CHECK (days_per_week BETWEEN 1 AND 7),
  session_minutes INTEGER NOT NULL DEFAULT 25 CHECK (session_minutes BETWEEN 5 AND 180),
  cover_image_url TEXT,
  is_premium BOOLEAN NOT NULL DEFAULT FALSE,
  is_published BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_programs_updated_at
  BEFORE UPDATE ON public.workout_programs
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.workout_days (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NOT NULL REFERENCES public.workout_programs(id) ON DELETE CASCADE,
  day_number INTEGER NOT NULL CHECK (day_number >= 1),
  title TEXT NOT NULL,
  focus_area TEXT,
  is_rest_day BOOLEAN NOT NULL DEFAULT FALSE,
  notes TEXT,
  UNIQUE (program_id, day_number)
);

CREATE TABLE IF NOT EXISTS public.workout_exercises (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  workout_day_id UUID NOT NULL REFERENCES public.workout_days(id) ON DELETE CASCADE,
  exercise_id UUID NOT NULL REFERENCES public.exercises(id) ON DELETE CASCADE,
  sort_order INTEGER NOT NULL DEFAULT 0,
  sets INTEGER NOT NULL DEFAULT 3 CHECK (sets BETWEEN 1 AND 20),
  reps_target TEXT NOT NULL DEFAULT '12',
  duration_sec INTEGER,
  rest_sec INTEGER NOT NULL DEFAULT 45,
  notes TEXT
);

CREATE INDEX idx_workout_exercises_day ON public.workout_exercises(workout_day_id, sort_order);

CREATE TABLE IF NOT EXISTS public.user_program_enrollments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  program_id UUID NOT NULL REFERENCES public.workout_programs(id) ON DELETE CASCADE,
  current_day INTEGER NOT NULL DEFAULT 1,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'paused', 'completed')),
  custom_schedule JSONB NOT NULL DEFAULT '{}',
  enrolled_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_enrollments_user ON public.user_program_enrollments(user_id, status);

CREATE TABLE IF NOT EXISTS public.workout_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  program_id UUID REFERENCES public.workout_programs(id) ON DELETE SET NULL,
  workout_day_id UUID REFERENCES public.workout_days(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  environment TEXT NOT NULL DEFAULT 'home' CHECK (environment IN ('home', 'gym', 'outdoor')),
  status TEXT NOT NULL DEFAULT 'in_progress'
    CHECK (status IN ('in_progress', 'completed', 'stopped_early', 'abandoned')),
  stop_reason TEXT,
  perceived_fatigue INTEGER CHECK (perceived_fatigue BETWEEN 1 AND 5),
  started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at TIMESTAMPTZ,
  total_duration_sec INTEGER NOT NULL DEFAULT 0,
  estimated_calories_burned NUMERIC(6,1) NOT NULL DEFAULT 0
);

CREATE INDEX idx_workout_sessions_user_date ON public.workout_sessions(user_id, started_at DESC);

CREATE TABLE IF NOT EXISTS public.workout_sets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID NOT NULL REFERENCES public.workout_sessions(id) ON DELETE CASCADE,
  exercise_id UUID NOT NULL REFERENCES public.exercises(id) ON DELETE CASCADE,
  set_number INTEGER NOT NULL CHECK (set_number >= 1),
  reps_completed INTEGER,
  weight_kg NUMERIC(6,2) CHECK (weight_kg IS NULL OR weight_kg >= 0),
  duration_sec INTEGER,
  rest_taken_sec INTEGER,
  completed BOOLEAN NOT NULL DEFAULT TRUE,
  logged_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_workout_sets_session ON public.workout_sets(session_id);
CREATE INDEX idx_workout_sets_exercise ON public.workout_sets(exercise_id, logged_at DESC);

CREATE TABLE IF NOT EXISTS public.personal_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  exercise_id UUID NOT NULL REFERENCES public.exercises(id) ON DELETE CASCADE,
  record_type TEXT NOT NULL CHECK (record_type IN ('max_weight', 'max_reps', 'longest_hold')),
  value NUMERIC(8,2) NOT NULL,
  session_id UUID REFERENCES public.workout_sessions(id) ON DELETE SET NULL,
  achieved_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, exercise_id, record_type)
);

CREATE TABLE IF NOT EXISTS public.user_favorite_exercises (
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  exercise_id UUID NOT NULL REFERENCES public.exercises(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (user_id, exercise_id)
);
