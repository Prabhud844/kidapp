"""Patch the `flutter create`-generated Android project:
mic/internet permissions, speech + TTS package visibility, app name,
and a fixed signing key so new APKs install over old ones (progress is kept).
"""
import pathlib
import re
import sys

root = pathlib.Path(__file__).resolve().parent.parent
android = root / "android"

# ---------- AndroidManifest ----------
man = android / "app/src/main/AndroidManifest.xml"
t = man.read_text()

perms = (
    '    <uses-permission android:name="android.permission.INTERNET"/>\n'
    '    <uses-permission android:name="android.permission.RECORD_AUDIO"/>\n'
)
if "RECORD_AUDIO" not in t:
    t = re.sub(r"(<manifest[^>]*>)", lambda m: m.group(1) + "\n" + perms, t, count=1)

t = re.sub(r'android:label="[^"]*"', 'android:label="Little Linguist"', t, count=1)

intents = (
    '        <intent>\n'
    '            <action android:name="android.intent.action.TTS_SERVICE"/>\n'
    '        </intent>\n'
    '        <intent>\n'
    '            <action android:name="android.speech.RecognitionService"/>\n'
    '        </intent>\n'
)
if "TTS_SERVICE" not in t:
    if "<queries>" in t:
        t = t.replace("<queries>", "<queries>\n" + intents, 1)
    else:
        t = t.replace("</manifest>", "    <queries>\n" + intents + "    </queries>\n</manifest>", 1)
man.write_text(t)
print("Manifest patched")

# ---------- Gradle signing ----------
kts = android / "app/build.gradle.kts"
groovy = android / "app/build.gradle"
if kts.exists():
    g = kts.read_text()
    block = '''    signingConfigs {
        create("release") {
            storeFile = rootProject.file("../keystore/little_linguist.jks")
            storePassword = "littlelinguist"
            keyAlias = "littlelinguist"
            keyPassword = "littlelinguist"
        }
    }

    buildTypes {'''
    if "little_linguist.jks" not in g:
        if "    buildTypes {" not in g:
            sys.exit("buildTypes block not found in build.gradle.kts")
        g = g.replace("    buildTypes {", block, 1)
        new = re.sub(r'signingConfig = signingConfigs\.getByName\("debug"\)',
                     'signingConfig = signingConfigs.getByName("release")', g)
        if new == g:
            sys.exit("debug signingConfig line not found in build.gradle.kts")
        g = new
    kts.write_text(g)
elif groovy.exists():
    g = groovy.read_text()
    block = '''    signingConfigs {
        release {
            storeFile rootProject.file("../keystore/little_linguist.jks")
            storePassword "littlelinguist"
            keyAlias "littlelinguist"
            keyPassword "littlelinguist"
        }
    }

    buildTypes {'''
    if "little_linguist.jks" not in g:
        g = g.replace("    buildTypes {", block, 1)
        g = re.sub(r"signingConfig\s*=?\s*signingConfigs\.debug",
                   "signingConfig signingConfigs.release", g)
    groovy.write_text(g)
else:
    sys.exit("No app build.gradle found")
print("Gradle signing patched")
