# Kithwild installers

Installers for [Kithwild](installers/), an open-world creature, automation and survival game.

## Install

- **[Download for Windows 10 or 11](https://github.com/andifatwa/kithwild-installers/raw/main/installers/Kithwild-Setup-0.1.1.exe)** (94 MB)
- **[Download for Android 11 or newer](https://github.com/andifatwa/kithwild-installers/raw/main/installers/Kithwild-0.1.1.apk)** (2.1 MB)

**Windows.** Run the setup file. It is not code-signed, so SmartScreen may warn: choose *More info*, then *Run anyway*. It installs for your user only.

**Android.** Open the APK on the phone and allow installing from that source when asked. It works offline. Playing with friends is not available in the Android app.

## Build

```bash
./build.sh path/to/game
```

Needs Node 18+, JDK 17+, `zip`, `makensis`, and the Android SDK (`ANDROID_HOME`) with `platforms;android-34` and `build-tools;35.0.0`. Set `KEYSTORE` and `KEYSTORE_PASS` to the same signing key every time, or a new APK will not install over the old one.
