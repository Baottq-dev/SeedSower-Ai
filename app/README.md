# SeedSower AI — Flutter App

Flutter app cho du an SeedSower AI. Xem [README goc](../README.md) de biet tong quan du an.

## Commands

```bash
flutter pub get              # Cai dependencies
flutter test                 # Chay toan bo tests
flutter analyze              # Static analysis
flutter run                  # Chay tren thiet bi
dart run build_runner build --delete-conflicting-outputs  # Code gen (drift, freezed)
```

## Cau truc

```
lib/
  main.dart          # Entry point
  app.dart           # MaterialApp.router, theme, l10n
  core/              # Constants, error handling, theme, router, utils
  features/          # Feature-first: conversation, onboarding, settings, ...
  l10n/              # Localization (vi/en)
```

## Thiet bi ho tro

| Tier | RAM | Mo hinh SLM |
|------|-----|-------------|
| Tier 2 (optimal) | 8GB+ | Qwen3-4B Q5_K_M |
| Tier 1 (target) | 6GB | Qwen3-4B Q4_K_M |
| Tier 3 (fallback) | 4GB | Qwen3-0.6B Q4 |
| Unsupported | <3GB | — |
