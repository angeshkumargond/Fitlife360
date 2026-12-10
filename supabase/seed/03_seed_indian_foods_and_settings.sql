-- FITLIFE 360 Seed 03: Indian Food Database (Verified Reference Values), AI Settings, Plans & App Settings

INSERT INTO public.food_categories (slug, name, name_hi, sort_order) VALUES
  ('grains-breads', 'Roti, Rice & Grains', 'रोटी, चावल और अनाज', 1),
  ('dal-legumes', 'Dal, Pulses & Sprouts', 'दाल और अंकुरित अनाज', 2),
  ('dairy-paneer', 'Dairy & Paneer', 'डेयरी और पनीर', 3),
  ('protein-nonveg', 'Eggs, Chicken & Fish', 'अंडे, चिकन और मछली', 4),
  ('indian-breakfast', 'Indian Breakfast Staples', 'भारतीय नाश्ता', 5),
  ('fruits-veg-nuts', 'Fruits, Vegetables & Nuts', 'फल, सब्जियां और मेवे', 6)
ON CONFLICT (slug) DO NOTHING;

WITH fc AS (SELECT slug, id FROM public.food_categories),
inserted_foods AS (
  INSERT INTO public.foods (name, name_hi, category_id, is_indian_staple, diet_tags, default_serving_label, default_serving_grams, is_verified) VALUES
    ('Whole Wheat Roti (Phulka)', 'गेहूं की रोटी', (SELECT id FROM fc WHERE slug = 'grains-breads'), TRUE, '{vegetarian,vegan}', '1 medium roti (35g)', 35, TRUE),
    ('Cooked White Rice', 'पका हुआ सफेद चावल', (SELECT id FROM fc WHERE slug = 'grains-breads'), TRUE, '{vegetarian,vegan}', '1 katori / bowl (150g)', 150, TRUE),
    ('Moong Dal (Cooked, Plain)', 'मूंग दाल', (SELECT id FROM fc WHERE slug = 'dal-legumes'), TRUE, '{vegetarian,vegan,high_protein}', '1 katori (150g)', 150, TRUE),
    ('Paneer (Low-Fat / Homemade)', 'पनीर', (SELECT id FROM fc WHERE slug = 'dairy-paneer'), TRUE, '{vegetarian,high_protein}', '100g cube serving', 100, TRUE),
    ('Toned Milk', 'टोंड दूध', (SELECT id FROM fc WHERE slug = 'dairy-paneer'), TRUE, '{vegetarian}', '1 glass (250ml)', 250, TRUE),
    ('Plain Curd (Dahi)', 'दही', (SELECT id FROM fc WHERE slug = 'dairy-paneer'), TRUE, '{vegetarian}', '1 katori (150g)', 150, TRUE),
    ('Boiled Whole Egg', 'उबला अंडा', (SELECT id FROM fc WHERE slug = 'protein-nonveg'), TRUE, '{non_veg,high_protein}', '1 large egg (50g)', 50, TRUE),
    ('Grilled Chicken Breast', 'ग्रिल्ड चिकन ब्रेस्ट', (SELECT id FROM fc WHERE slug = 'protein-nonveg'), TRUE, '{non_veg,high_protein}', '100g cooked', 100, TRUE),
    ('Rohu / Steamed Fish Curry Cut', 'मछली', (SELECT id FROM fc WHERE slug = 'protein-nonveg'), TRUE, '{non_veg,high_protein}', '100g cooked', 100, TRUE),
    ('Rolled Oats (Dry)', 'ओट्स', (SELECT id FROM fc WHERE slug = 'indian-breakfast'), FALSE, '{vegetarian,vegan}', '1/2 cup (40g)', 40, TRUE),
    ('Vegetable Poha', 'वेजिटेबल पोहा', (SELECT id FROM fc WHERE slug = 'indian-breakfast'), TRUE, '{vegetarian,vegan}', '1 plate (180g)', 180, TRUE),
    ('Suji Upma', 'सूजी उपमा', (SELECT id FROM fc WHERE slug = 'indian-breakfast'), TRUE, '{vegetarian}', '1 bowl (180g)', 180, TRUE),
    ('Steamed Idli', 'इडली', (SELECT id FROM fc WHERE slug = 'indian-breakfast'), TRUE, '{vegetarian,vegan}', '2 medium idlis (120g)', 120, TRUE),
    ('Plain Dosa', 'सादा डोसा', (SELECT id FROM fc WHERE slug = 'indian-breakfast'), TRUE, '{vegetarian,vegan}', '1 medium dosa (90g)', 90, TRUE),
    ('Boiled Moong Sprouts', 'अंकुरित मूंग', (SELECT id FROM fc WHERE slug = 'dal-legumes'), TRUE, '{vegetarian,vegan,high_protein}', '1 cup (100g)', 100, TRUE),
    ('Apple (Medium)', 'सेब', (SELECT id FROM fc WHERE slug = 'fruits-veg-nuts'), TRUE, '{vegetarian,vegan}', '1 medium (150g)', 150, TRUE),
    ('Mixed Seasonal Sabzi (Low Oil)', 'मिक्स वेज सब्जी', (SELECT id FROM fc WHERE slug = 'fruits-veg-nuts'), TRUE, '{vegetarian,vegan}', '1 katori (150g)', 150, TRUE),
    ('Raw Almonds (Badam)', 'बादाम', (SELECT id FROM fc WHERE slug = 'fruits-veg-nuts'), TRUE, '{vegetarian,vegan}', '10 almonds (12g)', 12, TRUE)
  RETURNING id, name
)
INSERT INTO public.nutrition_values (food_id, calories_kcal, protein_g, carbs_g, fat_g, fiber_g, source_reference)
SELECT id,
  CASE name
    WHEN 'Whole Wheat Roti (Phulka)' THEN 104
    WHEN 'Cooked White Rice' THEN 195
    WHEN 'Moong Dal (Cooked, Plain)' THEN 158
    WHEN 'Paneer (Low-Fat / Homemade)' THEN 265
    WHEN 'Toned Milk' THEN 150
    WHEN 'Plain Curd (Dahi)' THEN 92
    WHEN 'Boiled Whole Egg' THEN 78
    WHEN 'Grilled Chicken Breast' THEN 165
    WHEN 'Rohu / Steamed Fish Curry Cut' THEN 136
    WHEN 'Rolled Oats (Dry)' THEN 152
    WHEN 'Vegetable Poha' THEN 250
    WHEN 'Suji Upma' THEN 220
    WHEN 'Steamed Idli' THEN 156
    WHEN 'Plain Dosa' THEN 168
    WHEN 'Boiled Moong Sprouts' THEN 105
    WHEN 'Apple (Medium)' THEN 78
    WHEN 'Mixed Seasonal Sabzi (Low Oil)' THEN 115
    WHEN 'Raw Almonds (Badam)' THEN 70
  END,
  CASE name
    WHEN 'Whole Wheat Roti (Phulka)' THEN 3.1
    WHEN 'Cooked White Rice' THEN 4.0
    WHEN 'Moong Dal (Cooked, Plain)' THEN 10.5
    WHEN 'Paneer (Low-Fat / Homemade)' THEN 18.3
    WHEN 'Toned Milk' THEN 7.5
    WHEN 'Plain Curd (Dahi)' THEN 4.7
    WHEN 'Boiled Whole Egg' THEN 6.3
    WHEN 'Grilled Chicken Breast' THEN 31.0
    WHEN 'Rohu / Steamed Fish Curry Cut' THEN 22.0
    WHEN 'Rolled Oats (Dry)' THEN 5.4
    WHEN 'Vegetable Poha' THEN 5.2
    WHEN 'Suji Upma' THEN 5.5
    WHEN 'Steamed Idli' THEN 4.5
    WHEN 'Plain Dosa' THEN 3.9
    WHEN 'Boiled Moong Sprouts' THEN 7.5
    WHEN 'Apple (Medium)' THEN 0.4
    WHEN 'Mixed Seasonal Sabzi (Low Oil)' THEN 3.2
    WHEN 'Raw Almonds (Badam)' THEN 2.5
  END,
  CASE name
    WHEN 'Whole Wheat Roti (Phulka)' THEN 20.5
    WHEN 'Cooked White Rice' THEN 42.0
    WHEN 'Moong Dal (Cooked, Plain)' THEN 26.0
    WHEN 'Paneer (Low-Fat / Homemade)' THEN 3.6
    WHEN 'Toned Milk' THEN 12.0
    WHEN 'Plain Curd (Dahi)' THEN 6.5
    WHEN 'Boiled Whole Egg' THEN 0.6
    WHEN 'Grilled Chicken Breast' THEN 0.0
    WHEN 'Rohu / Steamed Fish Curry Cut' THEN 0.0
    WHEN 'Rolled Oats (Dry)' THEN 27.0
    WHEN 'Vegetable Poha' THEN 45.0
    WHEN 'Suji Upma' THEN 36.0
    WHEN 'Steamed Idli' THEN 32.0
    WHEN 'Plain Dosa' THEN 29.0
    WHEN 'Boiled Moong Sprouts' THEN 18.0
    WHEN 'Apple (Medium)' THEN 20.7
    WHEN 'Mixed Seasonal Sabzi (Low Oil)' THEN 14.0
    WHEN 'Raw Almonds (Badam)' THEN 2.6
  END,
  CASE name
    WHEN 'Whole Wheat Roti (Phulka)' THEN 1.1
    WHEN 'Cooked White Rice' THEN 0.4
    WHEN 'Moong Dal (Cooked, Plain)' THEN 1.2
    WHEN 'Paneer (Low-Fat / Homemade)' THEN 20.0
    WHEN 'Toned Milk' THEN 7.5
    WHEN 'Plain Curd (Dahi)' THEN 5.0
    WHEN 'Boiled Whole Egg' THEN 5.3
    WHEN 'Grilled Chicken Breast' THEN 3.6
    WHEN 'Rohu / Steamed Fish Curry Cut' THEN 4.5
    WHEN 'Rolled Oats (Dry)' THEN 2.7
    WHEN 'Vegetable Poha' THEN 5.5
    WHEN 'Suji Upma' THEN 6.0
    WHEN 'Steamed Idli' THEN 0.8
    WHEN 'Plain Dosa' THEN 3.7
    WHEN 'Boiled Moong Sprouts' THEN 0.5
    WHEN 'Apple (Medium)' THEN 0.3
    WHEN 'Mixed Seasonal Sabzi (Low Oil)' THEN 5.0
    WHEN 'Raw Almonds (Badam)' THEN 6.0
  END,
  CASE name
    WHEN 'Whole Wheat Roti (Phulka)' THEN 2.7
    WHEN 'Cooked White Rice' THEN 0.6
    WHEN 'Moong Dal (Cooked, Plain)' THEN 7.6
    WHEN 'Paneer (Low-Fat / Homemade)' THEN 0.0
    WHEN 'Toned Milk' THEN 0.0
    WHEN 'Plain Curd (Dahi)' THEN 0.0
    WHEN 'Boiled Whole Egg' THEN 0.0
    WHEN 'Grilled Chicken Breast' THEN 0.0
    WHEN 'Rohu / Steamed Fish Curry Cut' THEN 0.0
    WHEN 'Rolled Oats (Dry)' THEN 4.0
    WHEN 'Vegetable Poha' THEN 3.0
    WHEN 'Suji Upma' THEN 2.8
    WHEN 'Steamed Idli' THEN 1.4
    WHEN 'Plain Dosa' THEN 1.2
    WHEN 'Boiled Moong Sprouts' THEN 5.5
    WHEN 'Apple (Medium)' THEN 3.6
    WHEN 'Mixed Seasonal Sabzi (Low Oil)' THEN 4.2
    WHEN 'Raw Almonds (Badam)' THEN 1.5
  END,
  'IFCT 2017 / USDA Standard Reference (Demo Seed)'
FROM inserted_foods;

INSERT INTO public.ai_settings (provider, model_name, system_instructions, safety_instructions, daily_free_limit, daily_premium_limit)
VALUES (
  'gemini',
  'gemini-2.5-flash',
  'You are FITLIFE 360 Coach, a supportive, evidence-based personal fitness and Indian nutrition assistant.',
  'Never diagnose medical conditions, prescribe medicines/supplements, or recommend crash diets or extreme calorie deficits. Respect user injuries and recommend consulting a doctor when pain or dizziness is reported. Always mark calorie/macro estimates as estimates.',
  5,
  60
);

INSERT INTO public.subscription_plans (code, name, billing_period, price_amount, currency, features) VALUES
  ('free', 'FITLIFE Free', 'free', 0, 'INR', '["Basic Home & Gym Workouts", "Starter Exercise Library", "Basic Progress & Step Tracking", "Selected Challenges"]'::jsonb),
  ('pro_monthly', 'FITLIFE Pro Monthly', 'monthly', 299, 'INR', '["Complete Exercise & 3D Library", "Adaptive Workout Planner", "Full Indian Nutrition Tracker", "AI Fitness Coach (60/day)", "All 7/30/90-Day Challenges", "Offline Selected Workouts"]'::jsonb),
  ('pro_annual', 'FITLIFE Pro Annual', 'annual', 1999, 'INR', '["All Pro Monthly Features", "Priority AI Coach Access", "90-Day Structured Programs", "Best Annual Value"]'::jsonb)
ON CONFLICT (code) DO NOTHING;

INSERT INTO public.app_settings (key, value) VALUES
  ('general', '{"appName":"FITLIFE 360","tagline":"Your Personal Fitness Coach – Anytime, Anywhere.","primaryBg":"#071B36","primaryAccent":"#16A58A","secondaryAccent":"#0878E8","highlight":"#FFD600","supportedLanguages":["en","hi","hinglish"],"currency":"INR","timeZone":"Asia/Kolkata","maintenanceMode":false}'::jsonb),
  ('legal', '{"privacyPolicy":"FITLIFE 360 processes health and fitness data strictly with your explicit consent and never sells personal health information.","terms":"FITLIFE 360 provides general fitness guidance and is not a substitute for professional medical advice."}'::jsonb)
ON CONFLICT (key) DO NOTHING;
