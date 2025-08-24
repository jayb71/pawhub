# 🐾 PawHub

Clean Architecture Flutter app for pet sightings, adoption, and community.

![PawHub logo](assets/icons/logo.jpg)

## Overview

PawHub helps communities track the drives conducted by NGOs for the welfare of animals, help animals in trouble, reunite lost pets and discover adoptables nearby. It brings together sightings, emergency reporting, adoption, and a social feed—on top of a modular, testable Flutter codebase.

## Feature highlights

- Map of nearby pet sightings (report, attach photo, auto-location)
- Emergency reporting and nearby resources directory (vets, shelters, etc.)
- Adoption gallery and animal profiles
- Community feed and missions/challenges
- Profile & Pets: register pets, mark pet as lost
- Auth with token/device headers via secure storage

## Tech stack

- Flutter (Material) • Dart 3.6+
- State: Riverpod 2 (providers, notifiers)
- Navigation: GoRouter (shell + guarded routes)
- Networking: Dio (+ PrettyDioLogger)
- Maps/Geo: flutter_map, geolocator, latlong2
- Storage: flutter_secure_storage; optional local drafts via Hive
- UI: google_fonts, shimmer, cached_network_image, image_picker, url_launcher

## Architecture

Feature-first Clean Architecture:

- `lib/src/core/` – API client, endpoints, DI providers, router, shared widgets/services
- `lib/src/features/*` – each feature has domain/data/presentation layers
	- auth, home, feed, community, adoption, sightings, emergency, directory, pets, profile

Routing uses a ShellRoute for the bottom nav and an auth-aware `appRouterProvider` that redirects unauthenticated users to `/login` (with a `/splash` while restoring state).

## Project structure

```text
lib/
|--	main.dart
|--	src/
|	|--	core/
|	|		api/
|	|			api_client.dart
|	|			api_endpoints.dart
|	|		errors/
|	|		providers/
|	|		router/
|	|			app_router.dart
|	|		screens/
|	|		services/
|	|		theme/
|	|		utils/
|	|		widgets/
|	|--	features/
|			adoption/
|			auth/
|			community/
|			directory/
|			emergency/
|			feed/
|			gamification/
|			home/
|			pets/
|			profile/
|			sightings/
assets/
	icons/
```

## API configuration

## Related repositories

- Backend API: [pawhubAPI](https://github.com/NarenKarthikBM/pawhubAPI/)
- ML service: [StatusCode2_pawhub-ML](https://github.com/spaceexplorer3672/StatusCode2_pawhub-ML)

- Base URL is defined in `lib/src/core/api/api_endpoints.dart`:
	- `ApiEndpoints.base = https://pawhub.ddns.net/api/`
- Update this constant if you target a different backend.

## Getting started

Prerequisites:

- Flutter 3.x, Dart >= 3.6 (see `pubspec.yaml` environment)
- Android Studio or Xcode for mobile targets; Desktop tooling for Windows/macOS

Install and run:

```powershell
# From the repo root
flutter pub get

# Run on your preferred device/emulator
flutter run

# Optional: run tests
flutter test
```

Permissions to accept on device:

- Location (nearby sightings/resources)
- Camera/Photos (sighting uploads)

Code generation (optional): if you add or modify generated code (e.g., Riverpod annotations), run:

```powershell
flutter pub run build_runner build --delete-conflicting-outputs
```

## Testing

Unit tests use Riverpod’s `ProviderContainer` and provider overrides. See `test/auth_notifier_test.dart` for a pattern using a fake secure storage to validate auth restore and logout flows.

## Development notes

- Networking is centralized in `ApiClient` (Dio) with Authorization + Device-Token headers sourced from `SecureStorageService` via providers.
- `GoRouter` shell routes: `/home`, `/feed`, `/community`, `/adopt`, `/profile`.
- Guarded routes redirect to `/login` when not authenticated; `/splash` shows while auth state restores.
- Local drafts for sightings can be backed by Hive (box wiring required in app boot if you enable it).

## Contributing

- Fork, create a feature branch, and open a PR.
- Keep features self-contained within `lib/src/features/<feature>`.
- Prefer providers/usecases for testability; add unit tests when changing public behavior.

