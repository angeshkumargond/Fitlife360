-- FITLIFE 360 Seed 02: Workout Programs, Days, Challenges & Admin RBAC Defaults

INSERT INTO public.workout_programs (slug, title, title_hi, description, goal, environment, difficulty, duration_days, days_per_week, session_minutes, is_premium) VALUES
  ('7-day-beginner-fitness', '7-Day Beginner Fitness Starter', '7-दिन बिगिनर फिटनेस स्टार्टर', 'Gentle full-body introduction to build daily movement confidence at home with zero equipment.', 'general_fitness', 'home', 'beginner', 7, 5, 15, FALSE),
  ('30-day-home-workout', '30-Day Home Workout Plan', '30-दिन होम वर्कआउट प्लान', 'Structured progressive bodyweight program targeting strength, core stability, and stamina.', 'weight_management', 'home', 'beginner', 30, 5, 25, FALSE),
  ('30-day-gym-training', '30-Day Gym Strength Foundation', '30-दिन जिम स्ट्रेंथ फाउंडेशन', 'Balanced upper/lower split using barbells, dumbbells, and cables for safe progressive overload.', 'muscle_building', 'gym', 'intermediate', 30, 4, 45, TRUE),
  ('90-day-transformation', '90-Day Structured Fitness Program', '90-दिन फिटनेस प्रोग्राम', 'Editable 12-week progressive Home + Gym program combining strength, cardio, and recovery days.', 'strength_development', 'both', 'intermediate', 90, 5, 40, TRUE)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.challenges (slug, title, title_hi, description, duration_days, category, badge_name, is_premium) VALUES
  ('7-day-consistency', '7-Day Consistency Kickstart', '7-दिन कंसिस्टेंसी चैलेंज', 'Complete 15 minutes of daily movement for 7 days to build your exercise habit.', 7, 'habit', 'First Week Finisher', FALSE),
  ('30-day-walking', '30-Day Walking Challenge', '30-दिन वॉकिंग चैलेंज', 'Reach your personalized daily step goal consistently across 30 days.', 30, 'walking', '30-Day Step Strider', FALSE),
  ('30-day-core', '30-Day Core Stability Challenge', '30-दिन कोर चैलेंज', 'Progressive core strengthening focusing on planks, bridges, and posture.', 30, 'core', 'Core Anchor', FALSE),
  ('90-day-strength', '90-Day Strength Milestone', '90-दिन स्ट्रेंथ चैलेंज', 'Track progressive compound lifts and bodyweight mastery over 90 days.', 90, 'strength', 'Iron Consistency', TRUE)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.achievement_badges (slug, title, description, rule_key) VALUES
  ('first-workout', 'First Step Taken', 'Completed your first FITLIFE 360 workout session.', 'workouts_completed >= 1'),
  ('streak-7', '7-Day Streak', 'Maintained activity for 7 consecutive days.', 'streak_days >= 7'),
  ('hydration-hero', 'Hydration Hero', 'Met your daily water intake goal 5 days in a row.', 'water_goal_streak >= 5')
ON CONFLICT (slug) DO NOTHING;

-- Admin RBAC Roles & Permissions
INSERT INTO public.admin_roles (slug, name, description) VALUES
  ('super_admin', 'Super Admin', 'Full platform access including roles, billing, settings, and AI keys.'),
  ('admin', 'Admin', 'Full operational access across users, content, programs, and analytics.'),
  ('content_manager', 'Content Manager', 'Manages exercises, media, programs, nutrition DB, and CMS pages.'),
  ('fitness_trainer', 'Fitness Trainer', 'Creates and verifies exercises, biomechanics media, and workout programs.'),
  ('support_manager', 'Support Manager', 'Assists users, manages feedback, notifications, and account status.'),
  ('analyst', 'Analyst', 'Read-only access to platform analytics, engagement, and reports.')
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.admin_permissions (permission_key, description) VALUES
  ('analytics.read', 'View analytics and retention reports'),
  ('users.read', 'Search and view user profiles and history'),
  ('users.write', 'Update user status and restrictions'),
  ('exercises.read', 'View exercise catalog'),
  ('exercises.write', 'Create, edit, delete exercises'),
  ('media.write', 'Upload and manage videos, 3D GLBs, and thumbnails'),
  ('programs.read', 'View workout programs and challenges'),
  ('programs.write', 'Create and publish workout programs and challenges'),
  ('nutrition.write', 'Manage Indian food database and diet plans'),
  ('ai.write', 'Configure AI coach prompts and usage limits'),
  ('cms.write', 'Manage CMS pages, banners, FAQs, and policies'),
  ('notifications.write', 'Create and schedule push notifications'),
  ('billing.write', 'Manage subscription plans, prices, and coupons'),
  ('settings.write', 'Modify general app settings and maintenance mode'),
  ('admin.manage', 'Manage admin users, roles, and view audit logs')
ON CONFLICT (permission_key) DO NOTHING;
