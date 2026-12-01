# Thaai Isai – Calming Music for Expectant Mothers

This is the Flutter app from Phase 1 of the PRD. It shows picture-based screens in Tamil, English and Hindi, and it works offline.

## Run it
```bash
flutter pub get
flutter run                                    # demo mode: guest login + sample songs
flutter run --dart-define-from-file=env.json   # with Supabase (see docs/ARCHITECTURE.md)
```

## Check before committing
```bash
dart format lib test && flutter analyze && flutter test
```

To understand how the code is organised, start with [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
