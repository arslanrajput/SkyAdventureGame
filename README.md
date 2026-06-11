# SkyAdvantureGame

**SkyTrail Adventure** — a Flutter mobile game where you guide Pip the fox across wobbly bridges, swinging ropes, and zip lines. Collect stars, earn badges, and race the clock!

Converted from the original Next.js mobile game design with matching colors, fonts (Baloo 2 + Nunito), animations, and gameplay.

## Features

- 5 progressive levels with unlock system
- Timing-based obstacle gameplay (bridge, rope, zipline)
- Lives, stars, and countdown timer
- Achievement badges
- Global & friends leaderboard
- Animated sky background with drifting clouds
- Fox mascot with hop/fall animations

## Requirements

- Flutter 3.41+ / Dart 3.11+
- Android SDK for Android builds

## Getting Started

```bash
flutter pub get
flutter run
```

## Build Android APK

```bash
flutter build apk --release
```

The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

## Project Structure

```
lib/
  app.dart              # Root navigation & screen routing
  data/game_data.dart   # Levels, badges, leaderboard data
  providers/            # Game progress state
  screens/              # All game screens
  theme/                # Colors & typography
  widgets/              # Reusable UI (sky, trail, mascot, nav)
```
