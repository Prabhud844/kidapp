# Little Linguist 🧒🎤

A voice-first Android app where **Mimi**, a friendly teacher, helps a 4-year-old learn **English, Hindi and Mandarin Chinese** using everyday **Coimbatore (Kongu) Tamil** as the bridge.

## Install on your phone (OnePlus, Redmi, Samsung, any Android 7+)

1. On the phone, open **https://github.com/Prabhud844/kidapp/releases/latest**
2. Tap **LittleLinguist.apk** to download it, then tap the downloaded file to install it.
3. The first time, Android asks you to allow "Install unknown apps" for Chrome. Allow it.
4. Open **Little Linguist** and allow the microphone.

New versions install over the old one, and your child's stars are kept.

### One-time voice setup (important for Tamil / Hindi / Chinese)
- **Voices:** Settings → search "Text-to-speech" → Preferred engine **Speech Services by Google** → ⚙️ → Install voice data → download **Tamil (India), Hindi (India), Chinese (Mandarin), English (India)**.
- **Microphone languages:** Gboard / Google voice typing → Languages → add Tamil, Hindi and Chinese. Offline speech recognition downloads make it faster.
- In the app: 🔒 (top-right) → answer the sum → **Check phone voices**.

## How a lesson works
Tap a picture group (animals, fruits, colours, numbers, body, daily words). For each picture:
1. Mimi says it in Tamil: "கண்ணு, இது என்ன தெரியுமா? யானை!"
2. Mimi says it in English, Hindi and Mandarin (twice each).
3. He repeats. A match earns a ⭐. If he misses, Mimi encourages him and says it again.
4. As stars grow, Mimi uses less Tamil and more of the new language (stage 0 → 1 → 2).

Tap any word chip to hear it again.

## Talk with Mimi (AI, optional)
A free voice chat. He speaks Tamil ("அம்மா தண்ணி குடுக்க சொன்னாங்க") and Mimi teaches the same idea in English, Hindi and Mandarin.
This needs internet and an API key from any **OpenAI-compatible** service. Enter it in 🔒 Parent settings (base URL, model, key).
The key stays on the phone. Use a key with a monthly spending limit.

## Parent controls
Behind a multiplication gate: child's name, session limit (default 15 min, then Mimi says goodbye), which languages, voice speed, voice check, AI settings, progress per language, reset.
No ads, no links, no accounts. Progress is stored only on the phone. Voice audio is processed by the phone's Google speech service and not saved by the app.

## How the APK is built
Every push to `main` runs `.github/workflows/build-apk.yml`. It creates the Android project, applies `tool/patch_android.py` (mic permission, app name, signing), builds the APK and publishes it under **Releases**.

`keystore/little_linguist.jks` is a personal signing key, kept fixed so updates install cleanly. Its password is in the patch script. Fine for family use. Before publishing on Google Play, make a new private key and store it in GitHub Secrets.

## Code map
- `lib/data.dart` – languages and the vocabulary (Tamil / English / Hindi / 中文 + pinyin)
- `lib/lines.dart` – everything Mimi says, in Kongu Tamil, with Tamil-first → immersion stages
- `lib/screens/lesson.dart` – the picture → listen → repeat → star loop
- `lib/screens/talk.dart`, `lib/ai_teacher.dart` – AI conversation and its safety prompt
- `lib/screens/parent.dart` – parent settings
- `lib/voice.dart` – text-to-speech and speech recognition
