-- FITLIFE 360 Migration 0004: Indian Nutrition DB, Meal Tracking, Water, Steps & Body Progress

CREATE TABLE IF NOT EXISTS public.food_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  name_hi TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.foods (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  name_hi TEXT,
  category_id UUID REFERENCES public.food_categories(id) ON DELETE SET NULL,
  is_indian_staple BOOLEAN NOT NULL DEFAULT TRUE,
  diet_tags TEXT[] NOT NULL DEFAULT '{vegetarian}',
  default_serving_label TEXT NOT NULL DEFAULT '1 serving',
  default_serving_grams NUMERIC(6,1) NOT NULL DEFAULT 100,
  image_url TEXT,
  is_verified BOOLEAN NOT NULL DEFAULT TRUE,
  created_by_user_id UUID REFERENCES public.user_profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_foods_name ON public.foods USING gin (to_tsvector('english', name));

CREATE TABLE IF NOT EXISTS public.nutrition_values (
  food_id UUID PRIMARY KEY REFERENCES public.foods(id) ON DELETE CASCADE,
  calories_kcal NUMERIC(6,1) NOT NULL CHECK (calories_kcal >= 0),
  protein_g NUMERIC(5,1) NOT NULL DEFAULT 0 CHECK (protein_g >= 0),
  carbs_g NUMERIC(5,1) NOT NULL DEFAULT 0 CHECK (carbs_g >= 0),
  fat_g NUMERIC(5,1) NOT NULL DEFAULT 0 CHECK (fat_g >= 0),
  fiber_g NUMERIC(5,1) NOT NULL DEFAULT 0 CHECK (fiber_g >= 0),
  source_reference TEXT NOT NULL DEFAULT 'IFCT / USDA Verified Reference'
);

CREATE TABLE IF NOT EXISTS public.diet_plans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  title_hi TEXT,
  goal TEXT NOT NULL,
  diet_type TEXT NOT NULL CHECK (diet_type IN ('weight_management', 'muscle_building', 'high_protein', 'vegetarian', 'non_veg', 'balanced')),
  target_calories INTEGER NOT NULL,
  macro_split JSONB NOT NULL DEFAULT '{}',
  sample_meals JSONB NOT NULL DEFAULT '[]',
  is_published BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.meals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  meal_date DATE NOT NULL DEFAULT CURRENT_DATE,
  meal_type TEXT NOT NULL CHECK (meal_type IN ('breakfast', 'lunch', 'evening_snack', 'dinner')),
  notes TEXT,
  is_photo_estimated BOOLEAN NOT NULL DEFAULT FALSE,
  photo_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_meals_user_date ON public.meals(user_id, meal_date);

CREATE TABLE IF NOT EXISTS public.meal_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  meal_id UUID NOT NULL REFERENCES public.meals(id) ON DELETE CASCADE,
  food_id UUID REFERENCES public.foods(id) ON DELETE SET NULL,
  custom_food_name TEXT,
  servings NUMERIC(5,2) NOT NULL DEFAULT 1.0 CHECK (servings > 0),
  serving_grams NUMERIC(6,1),
  calories_kcal NUMERIC(6,1) NOT NULL,
  protein_g NUMERIC(5,1) NOT NULL DEFAULT 0,
  carbs_g NUMERIC(5,1) NOT NULL DEFAULT 0,
  fat_g NUMERIC(5,1) NOT NULL DEFAULT 0,
  fiber_g NUMERIC(5,1) NOT NULL DEFAULT 0,
  is_estimated BOOLEAN NOT NULL DEFAULT FALSE,
  user_confirmed BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS public.user_favorite_meals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  items JSONB NOT NULL DEFAULT '[]',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.water_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  logged_date DATE NOT NULL DEFAULT CURRENT_DATE,
  amount_ml INTEGER NOT NULL CHECK (amount_ml BETWEEN 10 AND 5000),
  logged_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_water_logs_user_date ON public.water_logs(user_id, logged_date);

CREATE TABLE IF NOT EXISTS public.weight_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  weight_kg NUMERIC(5,2) NOT NULL CHECK (weight_kg BETWEEN 25 AND 350),
  logged_date DATE NOT NULL DEFAULT CURRENT_DATE,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_weight_logs_user_date ON public.weight_logs(user_id, logged_date DESC);

CREATE TABLE IF NOT EXISTS public.body_measurements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  measured_date DATE NOT NULL DEFAULT CURRENT_DATE,
  chest_cm NUMERIC(5,1),
  waist_cm NUMERIC(5,1),
  hips_cm NUMERIC(5,1),
  arms_cm NUMERIC(5,1),
  thighs_cm NUMERIC(5,1),
  private_photo_path TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.step_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  log_date DATE NOT NULL DEFAULT CURRENT_DATE,
  steps INTEGER NOT NULL DEFAULT 0 CHECK (steps >= 0),
  distance_m INTEGER NOT NULL DEFAULT 0 CHECK (distance_m >= 0),
  duration_min INTEGER NOT NULL DEFAULT 0 CHECK (duration_min >= 0),
  estimated_calories NUMERIC(6,1) NOT NULL DEFAULT 0,
  data_source TEXT NOT NULL DEFAULT 'manual'
    CHECK (data_source IN ('manual', 'health_connect', 'healthkit', 'pedometer')),
  is_estimated BOOLEAN NOT NULL DEFAULT TRUE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, log_date, data_source)
);

CREATE TABLE IF NOT EXISTS public.activity_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  activity_type TEXT NOT NULL,
  duration_min INTEGER NOT NULL CHECK (duration_min > 0),
  distance_m INTEGER,
  estimated_calories NUMERIC(6,1),
  data_source TEXT NOT NULL DEFAULT 'manual',
  logged_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.health_integrations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  provider TEXT NOT NULL CHECK (provider IN ('health_connect', 'healthkit')),
  is_connected BOOLEAN NOT NULL DEFAULT FALSE,
  permissions_granted TEXT[] NOT NULL DEFAULT '{}',
  last_synced_at TIMESTAMPTZ,
  UNIQUE (user_id, provider)
);
