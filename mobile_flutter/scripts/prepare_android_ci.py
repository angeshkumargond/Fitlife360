"""Configure Android Gradle minSdk and Internet permission for CI APK builds."""
from pathlib import Path
import re


def main() -> None:
    for gradle_name in ("android/app/build.gradle.kts", "android/app/build.gradle"):
        p = Path(gradle_name)
        if p.exists():
            txt = p.read_text(encoding="utf-8")
            txt = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 26", txt)
            txt = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 26", txt)
            p.write_text(txt, encoding="utf-8")

    manifest = Path("android/app/src/main/AndroidManifest.xml")
    if manifest.exists():
        mtxt = manifest.read_text(encoding="utf-8")
        if "android.permission.INTERNET" not in mtxt:
            mtxt = mtxt.replace(
                "<application",
                '    <uses-permission android:name="android.permission.INTERNET" />\n    <application',
                1,
            )
            manifest.write_text(mtxt, encoding="utf-8")


if __name__ == "__main__":
    main()
