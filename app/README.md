# SeedSower AI — Flutter App

Flutter app cho du an SeedSower AI. Xem [README goc](../README.md) de biet tong quan du an va kien truc AI pipeline.

## Commands

```bash
# Cai dependencies
flutter pub get

# Code generation (drift, riverpod_generator)
dart run build_runner build --delete-conflicting-outputs

# Chay tren thiet bi (voi API keys)
flutter run --dart-define-from-file=.env

# Build release APK
flutter build apk --dart-define-from-file=.env

# Tests
flutter test

# Static analysis
flutter analyze

# Sinh lai l10n (chay tu dong khi build, hoac thu cong)
flutter gen-l10n
```

## Cau truc

```
lib/
  main.dart                    # Entry point, ProviderScope, sherpa_onnx init
  app.dart                     # MaterialApp.router, theme, l10n (vi/en)
  core/
    constants/                 # AppConstants (timeout, cloud config), ModelManifest (per-tier)
    error/                     # Sealed Failure + Result<T>
    router/                    # GoRouter, AppRoutes, skip-onboarding redirect
    safety/                    # ContentFilter, PromptGuard (child safety)
    theme/                     # Farm-themed Material 3 (AppColors, AppTheme)
    utils/                     # DeviceInfoService, LanguageDetector, TextSegmenter
  database/
    app_database.dart          # Drift @DriftDatabase — 7 tables + DAOs
    tables/                    # session_summary, error_pattern, student_profile,
                               # vocabulary, review_schedule, farm_state, chat_messages
    daos/                      # MissionProgressDao, VocabularyDao, FarmStateDao,
                               # StreakDao, ErrorPatternDao, SessionSummaryDao, ChatMessagesDao
  features/
    ai_pipeline/               # STT (Whisper), SLM (Hybrid cloud+local), TTS (Kokoro+Piper)
    conversation/              # Free chat UI, chat history drawer, pipeline status bar
    farm/                      # Dashboard: streak, coins, farm level, morning harvest card
    memory/                    # Long-term memory: error tracking, session summary, memory injector
    missions/                  # TBLT missions: 10 A1 missions, 7 activity types, lesson provider
    onboarding/                # Model download + progress, skip-if-downloaded logic
    pronunciation/             # VI-EN confusion table (scaffold)
    settings/                  # Language toggle (vi/en)
    shell/                     # MainShell: IndexedStack + NavigationBar (Farm/Missions/Chat)
    vocabulary/                # SM-2 spaced repetition, review provider, VocabularyListScreen
    vision/                    # Camera scan scaffold (Phase 2)
  l10n/                        # app_en.arb + app_vi.arb (song ngu)
assets/
  missions/a1/
    units.json                 # Noi dung 10 nhiem vu A1 (preTask → reviewQuiz)
    audio/                     # MP3 pre-generated cho listenInput (a1_listen.mp3 ... a10_listen.mp3)
```

## AI Pipeline chi tiet

**STT (offline):**
- `WhisperService`: sherpa_onnx OfflineRecognizer + Silero VAD
- `SttRepositoryImpl`: tu dong nhan dien ngon ngu, loc ky tu non-Latin

**SLM (hybrid):**
- `HybridSlmRepository`: online → `CloudSlmRepository`, offline → `SlmRepositoryImpl`
- `CloudLlmService`: OpenAI-compatible SSE, ho tro Gemini / Groq / OpenRouter
- `LlamaService`: llamadart FFI, Qwen3-0.6B Q4 GGUF, chay trong isolate

**TTS (offline, bilingual):**
- `KokoroService`: Kokoro-82M INT8 ONNX (tieng Anh)
- `PiperService`: Piper VITS ONNX (tieng Viet)
- `TtsRepositoryImpl`: phan biet ngon ngu, dinh tuyen sang dung engine

**Memory:**
- `MemoryInjector`: xay dung block `[STUDENT MEMORY]` (~300 tokens) inject vao system prompt
- `DeterministicSummarizer`: trich xuat keyword tu session theo tan suat
- `ErrorPatternDao`: dem loi theo danh muc, top-3 loi nhieu nhat duoc inject vao prompt

## Mission Activity Order

```
1. preTask        (60s)   — kich hoat so do nhan thuc, xem truoc ngu phap
2. vocabWarmup    (120s)  — 5 the flashcard Cambridge YLE Movers A1
3. listenInput    (180s)  — nghe MP3 / TTS, tra loi cau hoi
4. roleplay       (300s)  — hoi thoai voi AI (TBLT task cycle)
5. languageFocus  (90s)   — on lai ngu phap SAU nhiem vu (Ellis 2006)
6. writePractice  (180s)  — fill-blank, sentence reorder, translate
7. reviewQuiz     (120s)  — quiz tong ket, ghi loi vao long-term memory
```

## Database (Drift)

7 tables, SQLite:

| Table | Noi dung |
|-------|---------|
| `mission_progress` | Tien do, stars, coins moi nhiem vu |
| `vocabulary` | Tu vung da hoc, SM-2 params |
| `review_schedule` | Lich on tap next review |
| `farm_state` | Coins, streak, farm level |
| `error_pattern` | Loi ngu phap tich luy (danh muc + so lan) |
| `session_summary` | Lich su buoi hoc (topic keywords, turn count) |
| `chat_messages` | Lich su hoi thoai (Free Chat) |

## Yeu cau

- Flutter 3.x stable
- Android SDK 34+
- Dart 3+
- Thiet bi Android 4GB+ RAM (3GB+ de chay on-device SLM)
