# Thaai Isai – Architecture

How the PRD's design (B6 System Architecture, B7 Class Diagram) maps to code.

## HLD – system parts (PRD B6)

| PRD part | Code |
|---|---|
| Mobile App | `lib/` (Flutter) |
| Backend Server + Database | Supabase – schema in `supabase/migrations/0001_init.sql` |
| Song Storage | Supabase Storage bucket `songs` |
| Admin Web Panel | Not built yet (milestone S5). Uses the same Supabase tables; `song_report` view gives reports |
| Music Device | `features/device_sync` – interface ready, Bluetooth in Phase 2 |

## LLD – building blocks (PRD B7)

| Class diagram | Domain type / interface | Implementation(s) |
|---|---|---|
| User | `auth/domain/app_user.dart`, `AuthRepository` | `SupabaseAuthRepository`, `LocalAuthRepository` (demo) |
| Preferences | `preferences/domain/preferences.dart`, `PreferencesRepository` | `LocalPreferencesRepository` (+ outbox sync) |
| Song, Playlist | `library/domain/song.dart`, `playlist.dart`, `CatalogRepository` | `SupabaseCatalogRepository`, `DemoCatalogRepository`, `CachedCatalogRepository` (decorator) |
| Music Player | `player/domain/audio_player_service.dart` | `JustAudioPlayerService` (+ `PlaybackMemory` for resume) |
| Download Manager | `downloads/domain/download_manager.dart` | `DioDownloadManager` |
| Feedback | `feedback/domain/feedback.dart` (`FeedbackRepository`, `PlayEventLogger`) | `OutboxFeedbackRepository`, `OutboxPlayEventLogger` |
| Device Sync, Music Device | `device_sync/domain/*` | `UnsupportedDeviceSyncService` (Phase 1 stub) |

Relationships from B7: a User has one Preferences, a Playlist has many Songs (`Playlist.songIds`), the Player plays one Song at a time (`PlaybackState.current`), and the Download Manager saves Songs for offline use.

## Folder layout

```
lib/
  main.dart              entry point → bootstrap() → runApp
  app/
    bootstrap.dart       opens Hive, audio service, Supabase (if keys)
    providers.dart       COMPOSITION ROOT: interface → implementation
    router.dart          screens + onboarding redirects
    background_services.dart  resume, analytics, sync, auto-download
    app.dart             MaterialApp (theme, language, router)
  core/                  shared infrastructure (storage, network, outbox, voice, theme)
  features/<name>/
    domain/              plain Dart models + interfaces (no Flutter/Supabase)
    data/                implementations (Supabase, Hive, Dio, just_audio)
    application/         services that coordinate domain objects
    presentation/        screens, widgets, Riverpod controllers
  l10n/                  app_ta.arb, app_en.arb, app_hi.arb
```

**Dependency rule:** `presentation → domain ← data`. Screens never import from `data/`, and only `app/providers.dart` does.

## SOLID in this codebase

- **S – Single responsibility:** `Outbox` only queues and sends. `PlaybackMemory` only remembers position. `PlaybackAnalytics` only logs plays. Each screen only renders.
- **O – Open/closed:** `CachedCatalogRepository` adds offline caching around any `CatalogRepository` without editing it. Bluetooth will be a new class, not edits to existing ones.
- **L – Liskov substitution:** `DemoCatalogRepository` and `SupabaseCatalogRepository` can replace each other. The tests swap in fakes for the player, network and downloads.
- **I – Interface segregation:** small interfaces (`AudioSourceResolver`, `PlayEventLogger`, `FavouritesRepository`) instead of one big "service".
- **D – Dependency inversion:** controllers depend on interfaces through Riverpod providers. Concrete classes are chosen in one place (`app/providers.dart`).

## Offline-first data flow

1. **Catalog:** fetched from the network, cached in Hive, and served from the cache when offline.
2. **Writes** (feedback, favourites, preferences, play events): saved to the `outbox` box first, then flushed to Supabase when the phone is online.
3. **Audio:** `DownloadAwareSourceResolver` plays the local file if it has been saved, otherwise streams it.
4. **On Wi-Fi:** favourite songs are saved automatically (Journey 2).

## Turning on Supabase

1. Create a Supabase project and run `supabase/migrations/0001_init.sql` in the SQL editor.
2. Under Authentication → Providers, enable **Phone** (needs an SMS provider such as Twilio or MSG91) and **Anonymous sign-ins** (used for guests).
3. Copy `env.example.json` to `env.json` and fill in the URL and the publishable key.
4. Run `flutter run --dart-define-from-file=env.json`.
5. Make yourself admin: `update profiles set role = 'admin' where phone = '91XXXXXXXXXX';`
