# Fonts

LifeOS bundles its fonts locally instead of letting `google_fonts` fetch them
at runtime, because the app must work fully offline from the very first launch.

Download these two families from [fonts.google.com](https://fonts.google.com)
and drop the `.ttf` files directly into this folder (flat, no subfolders):

**Manrope** (headings) — weights 400, 500, 600, 700, 800
**Inter** (body text) — weights 400, 500, 600, 700

Expected filenames (already wired up in `pubspec.yaml`):

```
assets/fonts/Manrope-Regular.ttf
assets/fonts/Manrope-Medium.ttf
assets/fonts/Manrope-SemiBold.ttf
assets/fonts/Manrope-Bold.ttf
assets/fonts/Manrope-ExtraBold.ttf
assets/fonts/Inter-Regular.ttf
assets/fonts/Inter-Medium.ttf
assets/fonts/Inter-SemiBold.ttf
assets/fonts/Inter-Bold.ttf
```

Once the files are in place, `flutter pub get` and the app will use them
with zero network calls, in the emulator or in airplane mode.
