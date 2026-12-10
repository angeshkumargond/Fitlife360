-- FITLIFE 360 Seed 01: Exercise Categories, Muscle Groups, Equipment & Core Home/Gym Exercises

INSERT INTO public.exercise_categories (slug, name, name_hi, environment, sort_order) VALUES
  ('full-body', 'Full Body Workout', 'फुल बॉडी वर्कआउट', 'home', 1),
  ('chest', 'Chest Workout', 'चेस्ट वर्कआउट', 'both', 2),
  ('back', 'Back Workout', 'बैक वर्कआउट', 'both', 3),
  ('shoulders', 'Shoulder Workout', 'शोल्डर वर्कआउट', 'both', 4),
  ('biceps', 'Biceps Workout', 'बाइसेप्स वर्कआउट', 'both', 5),
  ('triceps', 'Triceps Workout', 'ट्राइसेप्स वर्कआउट', 'both', 6),
  ('legs-glutes', 'Legs & Glutes Workout', 'लेग्स और ग्लूट्स वर्कआउट', 'both', 7),
  ('abs-core', 'Abs & Core Workout', 'एब्स और कोर वर्कआउट', 'both', 8),
  ('cardio-hiit', 'Cardio & HIIT', 'कार्डियो और HIIT', 'both', 9),
  ('yoga-mobility', 'Stretching, Yoga & Mobility', 'स्ट्रेचिंग और योगा', 'home', 10)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.muscle_groups (slug, name, name_hi, body_region) VALUES
  ('chest', 'Chest (Pectorals)', 'छाती', 'upper'),
  ('back', 'Back (Lats & Traps)', 'पीठ', 'upper'),
  ('shoulders', 'Shoulders (Deltoids)', 'कंधे', 'upper'),
  ('biceps', 'Biceps', 'बाइसेप्स', 'upper'),
  ('triceps', 'Triceps', 'ट्राइसेप्स', 'upper'),
  ('abs', 'Abs & Core', 'पेट और कोर', 'core'),
  ('quads', 'Quadriceps', 'जांघ के आगे', 'lower'),
  ('hamstrings', 'Hamstrings', 'जांघ के पीछे', 'lower'),
  ('glutes', 'Glutes', 'ग्लूट्स', 'lower'),
  ('calves', 'Calves', 'पिंडलियां', 'lower'),
  ('full_body', 'Full Body', 'पूरा शरीर', 'full_body'),
  ('cardio', 'Cardiovascular', 'हृदय और सहनशक्ति', 'cardio')
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.equipment (slug, name, name_hi, is_home_friendly) VALUES
  ('no_equipment', 'No Equipment', 'बिना उपकरण', TRUE),
  ('dumbbells', 'Dumbbells', 'डम्बल', TRUE),
  ('resistance_bands', 'Resistance Bands', 'रेसिस्टेंस बैंड', TRUE),
  ('kettlebells', 'Kettlebells', 'केटलबेल', TRUE),
  ('barbell', 'Barbell', 'बारबेल', FALSE),
  ('bench', 'Workout Bench', 'बेंच', FALSE),
  ('cable_machine', 'Cable Machine', 'केबल मशीन', FALSE),
  ('treadmill', 'Treadmill', 'ट्रेडमिल', FALSE),
  ('pull_up_bar', 'Pull-Up Bar', 'पुल-अप बार', TRUE)
ON CONFLICT (slug) DO NOTHING;

-- Core Home & Gym Exercises
WITH cats AS (SELECT slug, id FROM public.exercise_categories),
     mus AS (SELECT slug, id FROM public.muscle_groups),
     eq  AS (SELECT slug, id FROM public.equipment)
INSERT INTO public.exercises (
  slug, name, name_hi, description, category_id, environment, difficulty,
  primary_muscle_id, secondary_muscle_ids, equipment_ids,
  default_sets, default_reps, default_duration_sec, rest_duration_sec,
  estimated_calories_per_min, contraindications, beginner_variation, advanced_variation, is_premium
) VALUES
  (
    'push-ups', 'Push-Ups', 'पुश-अप्स',
    'Classic bodyweight upper-body push strengthening chest, shoulders, triceps, and core stability.',
    (SELECT id FROM cats WHERE slug = 'chest'), 'home', 'beginner',
    (SELECT id FROM mus WHERE slug = 'chest'),
    ARRAY[(SELECT id FROM mus WHERE slug = 'triceps'), (SELECT id FROM mus WHERE slug = 'shoulders')],
    ARRAY[(SELECT id FROM eq WHERE slug = 'no_equipment')],
    3, '10-15', NULL, 45, 7.0,
    'Avoid or regress to wall push-ups if experiencing acute wrist or rotator cuff pain.',
    'Wall Push-Ups or Knee Push-Ups', 'Decline Push-Ups or Tempo Push-Ups', FALSE
  ),
  (
    'bodyweight-squats', 'Bodyweight Squats', 'बॉडीवेट स्क्वाट्स',
    'Foundational lower-body movement building quadriceps, glutes, and functional hip mobility.',
    (SELECT id FROM cats WHERE slug = 'legs-glutes'), 'home', 'beginner',
    (SELECT id FROM mus WHERE slug = 'quads'),
    ARRAY[(SELECT id FROM mus WHERE slug = 'glutes'), (SELECT id FROM mus WHERE slug = 'hamstrings')],
    ARRAY[(SELECT id FROM eq WHERE slug = 'no_equipment')],
    3, '15', NULL, 45, 6.5,
    'Limit depth to pain-free range if you have knee osteoarthritis or meniscus discomfort.',
    'Chair-Assisted Box Squats', 'Jump Squats or Bulgarian Split Squats', FALSE
  ),
  (
    'plank', 'Forearm Plank', 'फोरआर्म प्लैंक',
    'Isometric core stabilization exercise targeting transverse abdominis, obliques, and lower back endurance.',
    (SELECT id FROM cats WHERE slug = 'abs-core'), 'both', 'beginner',
    (SELECT id FROM mus WHERE slug = 'abs'),
    ARRAY[(SELECT id FROM mus WHERE slug = 'shoulders')],
    ARRAY[(SELECT id FROM eq WHERE slug = 'no_equipment')],
    3, '30-45 sec', 40, 30, 4.5,
    'Stop if lower back sags or feels sharp lumbar strain; perform elevated incline plank instead.',
    'Incline Forearm Plank on Bench/Wall', 'Weighted Plank or Plank Shoulder Taps', FALSE
  ),
  (
    'glute-bridges', 'Glute Bridges', 'ग्लूट ब्रिज',
    'Hip extension exercise strengthening glutes and hamstrings while relieving lower-back stiffness.',
    (SELECT id FROM cats WHERE slug = 'legs-glutes'), 'home', 'beginner',
    (SELECT id FROM mus WHERE slug = 'glutes'),
    ARRAY[(SELECT id FROM mus WHERE slug = 'hamstrings'), (SELECT id FROM mus WHERE slug = 'abs')],
    ARRAY[(SELECT id FROM eq WHERE slug = 'no_equipment')],
    3, '15', NULL, 40, 5.0,
    'Avoid hyperextending the lumbar spine at the top.',
    'Short-Range Glute Bridge', 'Single-Leg Glute Bridge', FALSE
  ),
  (
    'mountain-climbers', 'Mountain Climbers', 'माउंटेन क्लाइम्बर्स',
    'Dynamic full-body cardio and core conditioning drill.',
    (SELECT id FROM cats WHERE slug = 'cardio-hiit'), 'home', 'intermediate',
    (SELECT id FROM mus WHERE slug = 'cardio'),
    ARRAY[(SELECT id FROM mus WHERE slug = 'abs'), (SELECT id FROM mus WHERE slug = 'shoulders')],
    ARRAY[(SELECT id FROM eq WHERE slug = 'no_equipment')],
    3, '30 sec', 30, 45, 9.5,
    'Use elevated hands on a sturdy bench for low-impact pacing.',
    'Slow Step-In Mountain Climbers', 'Cross-Body Fast Mountain Climbers', FALSE
  ),
  (
    'barbell-bench-press', 'Barbell Bench Press', 'बारबेल बेंच प्रेस',
    'Primary gym compound chest press for upper-body strength and hypertrophy.',
    (SELECT id FROM cats WHERE slug = 'chest'), 'gym', 'intermediate',
    (SELECT id FROM mus WHERE slug = 'chest'),
    ARRAY[(SELECT id FROM mus WHERE slug = 'triceps'), (SELECT id FROM mus WHERE slug = 'shoulders')],
    ARRAY[(SELECT id FROM eq WHERE slug = 'barbell'), (SELECT id FROM eq WHERE slug = 'bench')],
    4, '8-10', NULL, 90, 6.0,
    'Always use safety spotter arms or a spotter; keep shoulder blades retracted.',
    'Machine Chest Press or Dumbbell Press', 'Paused Barbell Bench Press', FALSE
  ),
  (
    'lat-pulldown', 'Lat Pulldown', 'लैट पुलडाउन',
    'Controlled vertical pulling movement developing latissimus dorsi width and upper-back posture.',
    (SELECT id FROM cats WHERE slug = 'back'), 'gym', 'beginner',
    (SELECT id FROM mus WHERE slug = 'back'),
    ARRAY[(SELECT id FROM mus WHERE slug = 'biceps')],
    ARRAY[(SELECT id FROM eq WHERE slug = 'cable_machine')],
    3, '10-12', NULL, 60, 5.5,
    'Avoid pulling bar behind the neck to protect cervical spine and shoulders.',
    'Light Resistance Band Pulldown', 'Weighted Assisted Pull-Ups', FALSE
  ),
  (
    'dumbbell-shoulder-press', 'Dumbbell Shoulder Press', 'डम्बल शोल्डर प्रेस',
    'Overhead press building deltoid strength and scapular stability.',
    (SELECT id FROM cats WHERE slug = 'shoulders'), 'both', 'beginner',
    (SELECT id FROM mus WHERE slug = 'shoulders'),
    ARRAY[(SELECT id FROM mus WHERE slug = 'triceps')],
    ARRAY[(SELECT id FROM eq WHERE slug = 'dumbbells')],
    3, '10-12', NULL, 60, 5.5,
    'Keep ribs down and avoid excessive lower-back arching; stop on shoulder impingement.',
    'Seated Back-Supported Press', 'Standing Arnold Press', FALSE
  ),
  (
    'romanian-deadlift', 'Romanian Deadlift', 'रोमानियन डेडलिफ्ट',
    'Posterior-chain hip hinge targeting hamstrings, glutes, and spinal erectors.',
    (SELECT id FROM cats WHERE slug = 'legs-glutes'), 'gym', 'intermediate',
    (SELECT id FROM mus WHERE slug = 'hamstrings'),
    ARRAY[(SELECT id FROM mus WHERE slug = 'glutes'), (SELECT id FROM mus WHERE slug = 'back')],
    ARRAY[(SELECT id FROM eq WHERE slug = 'barbell')],
    3, '8-10', NULL, 90, 6.5,
    'Maintain a neutral spine throughout; reduce load immediately if lumbar rounding occurs.',
    'Bodyweight Good Morning / Dumbbell Hinge', 'Deficit Romanian Deadlift', TRUE
  ),
  (
    'triceps-pushdown', 'Cable Triceps Pushdown', 'केबल ट्राइसेप्स पुशडाउन',
    'Isolated elbow-extension exercise targeting all three heads of the triceps.',
    (SELECT id FROM cats WHERE slug = 'triceps'), 'gym', 'beginner',
    (SELECT id FROM mus WHERE slug = 'triceps'),
    ARRAY[]::UUID[],
    ARRAY[(SELECT id FROM eq WHERE slug = 'cable_machine')],
    3, '12-15', NULL, 45, 4.5,
    'Keep elbows pinned softly at your sides without flaring or swinging torso.',
    'Resistance Band Pushdown', 'Single-Arm Reverse-Grip Pushdown', FALSE
  )
ON CONFLICT (slug) DO NOTHING;

-- Sample Instructions for Push-Ups & Barbell Bench Press
INSERT INTO public.exercise_instructions (exercise_id, language_code, starting_position, movement_steps, breathing_technique, correct_form_cues, common_mistakes)
SELECT id, 'en',
  'Start in a high plank with hands slightly wider than shoulder-width, wrists stacked under shoulders, and body in a straight line.',
  '["Brace your core and glutes.", "Bend elbows at roughly a 45-degree angle to lower chest toward the floor.", "Pause briefly 2-3 cm above the floor.", "Press palms firmly into the ground to return to start."]'::jsonb,
  'Inhale smoothly while lowering down; exhale steadily as you push up.',
  '["Keep neck neutral looking slightly ahead", "Maintain rigid plank from head to heels", "Elbows track 45 degrees rather than flaring out 90 degrees"]'::jsonb,
  '["Hips sagging toward the floor", "Flaring elbows straight out", "Partial half-reps without full extension"]'::jsonb
FROM public.exercises WHERE slug = 'push-ups'
ON CONFLICT (exercise_id, language_code) DO NOTHING;

INSERT INTO public.exercise_instructions (exercise_id, language_code, starting_position, movement_steps, breathing_technique, correct_form_cues, common_mistakes)
SELECT id, 'en',
  'Lie flat on the bench with eyes under the bar, feet planted firmly on the floor, and shoulder blades pulled back and down.',
  '["Grip the bar slightly wider than shoulder width.", "Unrack and hold bar steady over mid-chest.", "Lower bar under control to touch lower-mid chest lightly.", "Drive feet into floor and press bar back up over shoulders."]'::jsonb,
  'Take a deep breath at the top, brace core during descent, exhale past the sticking point on the press.',
  '["Keep wrists stacked directly over forearms", "Maintain natural upper-back arch with glutes on bench", "Use safety pins or a spotter"]'::jsonb,
  '["Bouncing the bar off the chest", "Lifting glutes off the bench", "Flaring elbows too wide"]'::jsonb
FROM public.exercises WHERE slug = 'barbell-bench-press'
ON CONFLICT (exercise_id, language_code) DO NOTHING;
