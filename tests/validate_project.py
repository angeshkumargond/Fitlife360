"""Static validator for FITLIFE 360 PostgreSQL migrations, seed SQL, and Flutter Dart imports."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent.parent

REQUIRED_TABLES = [
    "user_profiles",
    "user_fitness_assessments",
    "user_preferences",
    "user_health_consents",
    "exercise_categories",
    "muscle_groups",
    "equipment",
    "exercises",
    "exercise_instructions",
    "exercise_media",
    "exercise_alternatives",
    "workout_programs",
    "workout_days",
    "workout_exercises",
    "workout_sessions",
    "workout_sets",
    "personal_records",
    "foods",
    "nutrition_values",
    "meals",
    "meal_items",
    "water_logs",
    "weight_logs",
    "body_measurements",
    "step_logs",
    "challenges",
    "ai_settings",
    "subscription_plans",
    "admin_roles",
    "admin_users",
    "audit_logs",
    "content_pages",
]


def check_balanced(text: str, filename: str) -> list[str]:
    errors = []
    # Check parentheses outside single-quoted SQL strings
    in_quote = False
    depth = 0
    i = 0
    while i < len(text):
        ch = text[i]
        if ch == "'" and (i == 0 or text[i - 1] != "\\"):
            in_quote = not in_quote
        elif not in_quote:
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth < 0:
                    errors.append(f"{filename}: unmatched ')' at index {i}")
                    break
        i += 1
    if depth != 0:
        errors.append(f"{filename}: unbalanced parentheses (net depth={depth})")
    return errors


def validate_sql() -> list[str]:
    errors = []
    mig_dir = ROOT / "supabase" / "migrations"
    seed_dir = ROOT / "supabase" / "seed"
    sql_files = sorted(list(mig_dir.glob("*.sql")) + list(seed_dir.glob("*.sql")))
    if len(sql_files) < 9:
        errors.append(f"Expected 9 SQL files (6 migrations + 3 seeds), found {len(sql_files)}")

    combined_mig = ""
    for f in sql_files:
        content = f.read_text(encoding="utf-8")
        errors.extend(check_balanced(content, str(f.relative_to(ROOT))))
        if f.parent == mig_dir:
            combined_mig += "\n" + content

    for table in REQUIRED_TABLES:
        if f"CREATE TABLE IF NOT EXISTS public.{table}" not in combined_mig:
            errors.append(f"Missing table definition: public.{table}")

    if "ENABLE ROW LEVEL SECURITY" not in combined_mig:
        errors.append("Missing RLS enablement statements")

    return errors


def validate_flutter() -> list[str]:
    errors = []
    lib_dir = ROOT / "mobile_flutter" / "lib"
    dart_files = sorted(lib_dir.rglob("*.dart"))
    if len(dart_files) < 12:
        errors.append(f"Expected >= 12 Dart source files, found {len(dart_files)}")

    import_re = re.compile(r"^import\s+'(\.\.?/[^']+)'", re.MULTILINE)
    for f in dart_files:
        text = f.read_text(encoding="utf-8")
        for match in import_re.finditer(text):
            rel = match.group(1)
            target = (f.parent / rel).resolve()
            if not target.exists():
                errors.append(f"{f.relative_to(ROOT)}: broken relative import '{rel}'")
        if text.count("{") != text.count("}"):
            errors.append(f"{f.relative_to(ROOT)}: unbalanced curly braces")
    return errors


def main() -> int:
    sql_errs = validate_sql()
    flutter_errs = validate_flutter()
    all_errs = sql_errs + flutter_errs
    if all_errs:
        for e in all_errs:
            print(f"ERROR: {e}")
        return 1
    print(
        f"OK: Validated {len(REQUIRED_TABLES)} SQL tables, migrations/seeds, and all Flutter relative imports/braces."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
