#!/usr/bin/env python3
"""Génère les dossiers Android/iOS/Web de MUSLEM puis ajoute permissions et réglages.

À lancer une fois depuis apps/mobile, avec Flutter installé :
    python3 tool/setup_platforms.py
Le script est idempotent : le relancer ne duplique rien.
"""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def run(*cmd):
    print("$", " ".join(cmd))
    subprocess.run(cmd, cwd=ROOT, check=True)


def patch(path: Path, marker: str, fn):
    if not path.exists():
        sys.exit(f"✗ {path} introuvable : flutter create a-t-il réussi ?")
    text = path.read_text()
    if marker in text:
        print(f"• {path.relative_to(ROOT)} déjà configuré")
        return
    new = fn(text)
    if new == text:
        sys.exit(f"✗ impossible de modifier {path} automatiquement, voir README")
    path.write_text(new)
    print(f"✓ {path.relative_to(ROOT)}")


ANDROID_PERMISSIONS = """
    <!-- MUSLEM : position facultative (horaires, Qibla), rappels de prière locaux -->
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.VIBRATE"/>
"""

ANDROID_RECEIVERS = """
        <!-- MUSLEM : rappels de prière planifiés (flutter_local_notifications) -->
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
            </intent-filter>
        </receiver>
"""

IOS_KEYS = """	<!-- MUSLEM -->
	<key>NSLocationWhenInUseUsageDescription</key>
	<string>Votre position sert uniquement à calculer les horaires de prière et la Qibla sur l'appareil. — يُستخدم موقعك لحساب مواقيت الصلاة واتجاه القبلة على الجهاز فقط.</string>
	<key>CFBundleLocalizations</key>
	<array>
		<string>fr</string>
		<string>ar</string>
	</array>
"""


def main():
    run("flutter", "create", ".", "--platforms=android,ios,web", "--org", "org.muslem", "--project-name", "muslem")

    manifest = ROOT / "android/app/src/main/AndroidManifest.xml"
    patch(manifest, "MUSLEM : position", lambda t: re.sub(r"(<manifest[^>]*>)", r"\1" + ANDROID_PERMISSIONS, t, count=1))
    patch(manifest, "MUSLEM : rappels", lambda t: t.replace("</application>", ANDROID_RECEIVERS + "    </application>", 1))

    gradle = ROOT / "android/app/build.gradle.kts"
    if gradle.exists():
        patch(gradle, "isCoreLibraryDesugaringEnabled", lambda t: re.sub(
            r"compileOptions\s*\{", "compileOptions {\n        isCoreLibraryDesugaringEnabled = true", t, count=1)
            + '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n')
    else:
        gradle = ROOT / "android/app/build.gradle"
        patch(gradle, "coreLibraryDesugaringEnabled", lambda t: re.sub(
            r"compileOptions\s*\{", "compileOptions {\n        coreLibraryDesugaringEnabled true", t, count=1)
            + "\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'\n}\n")

    plist = ROOT / "ios/Runner/Info.plist"
    patch(plist, "NSLocationWhenInUseUsageDescription", lambda t: t[: t.rfind("</dict>")] + IOS_KEYS + t[t.rfind("</dict>"):])

    run("flutter", "pub", "get")
    print("\n✓ Plateformes prêtes. Lancer : flutter test && flutter run")


if __name__ == "__main__":
    main()
