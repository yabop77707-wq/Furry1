# Colossal Rampage (Android)

An original, touch-controlled 3D city-destruction sandbox for Android, inspired by broad giant-monster destruction gameplay. This project uses original placeholder geometry and code; it does not include Pawperty Damage assets or source code.

## Build APK

Push to `main` or run **Actions → Build Android APK → Run workflow**. The workflow builds a debug APK and uploads it as `colossal-rampage-debug-apk`.

## Gameplay prototype

- Third-person-style 3D scene rendered with OpenGL ES 2.0.
- Touch movement and smash controls.
- Buildings collapse into debris; destruction increases score and character size.
- Cars can be picked up/thrown.

The APK is unsigned debug output for testing. A release APK needs a signing key configured as GitHub Actions secrets.
