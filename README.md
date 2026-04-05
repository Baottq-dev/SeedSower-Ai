# SeedSower AI

Ung dung hoc tieng Anh cho hoc sinh nong thon Viet Nam. STT va TTS chay hoan toan tren thiet bi (offline). SLM su dung Cloud API khi co ket noi mang, tu dong chuyen sang mo hinh on-device (Qwen3-0.6B) khi mat mang.

## Van de

65% hoc sinh nong thon Viet Nam khong co giao vien tieng Anh chuyen trach. Internet khong on dinh, chi phi cloud AI qua cao. SeedSower AI giai quyet bang cach:
- STT va TTS chay 100% tren thiet bi — khong can mang
- SLM uu tien Cloud API (re, nhanh, chinh xac hon) nhung van hoat dong offline khi mat mang

## AI Pipeline

```
LISTEN  → Whisper Small (sherpa_onnx, offline)      → unload sau khi nhan dien
THINK   → Cloud API neu co mang / Qwen3-0.6B Q4 neu offline
SPEAK   → Kokoro-82M INT8 (EN) + Piper VITS (VI)    → unload sau khi tong hop
```

| Thanh phan | Mo hinh | Kich thuoc | Che do |
|------------|---------|------------|--------|
| STT | Whisper Small ONNX + Silero VAD | ~300MB | Offline (sherpa_onnx) |
| SLM | Cloud: Gemini / Groq / OpenRouter | — | Online (OpenAI SSE, tu dong fallback) |
| SLM fallback | Qwen3-0.6B Q4 GGUF | ~400MB | Offline (llamadart) |
| TTS (EN) | Kokoro-82M INT8 ONNX | ~80MB | Offline (sherpa_onnx) |
| TTS (VI) | Piper VITS ONNX | ~60MB | Offline (sherpa_onnx) |

**Cloud SLM:** Api key cau hinh qua `--dart-define-from-file=.env` luc build. Thu tu uu tien: Gemini → Groq → OpenRouter. Tu dong chuyen provider khi bi rate limit (HTTP 429). Fallback sang Qwen3-0.6B neu tat ca provider that bai hoac khong co mang.

**STT:** Tu dong nhan dien ngon ngu, loc ky tu non-Latin (Hangul, CJK...) de tranh nhan dien sai.

**TTS:** Hai engine song ngu — Kokoro tong hop tieng Anh, Piper tong hop tieng Viet. Chay trong worker isolate de khong block UI.

## Tinh nang chinh

**TBLT Missions (10 nhiem vu A1):**
- 7 hoat dong moi nhiem vu: Pre-task → Vocab Warmup → Listen & Answer → Roleplay → Language Focus → Writing → Review Quiz
- Noi dung: ban rau, doi tien, chi duong, goi do an, gioi thieu ban than / gia dinh / nha o...
- Tu vung chuan Cambridge YLE Movers A1

**English Farm (Gamification):**
- Streak hang ngay, xu thuong sau moi nhiem vu (stars x 10 + vocab x 2)
- Farm level tang theo so nhiem vu hoan thanh
- Morning Harvest: on tap tu vung theo SM-2 spaced repetition

**Long-term Memory:**
- Theo doi 12 loai loi ngu phap (verbForm, article, wordOrder, preposition, lexicalChoice...)
- Chu dong nho loi sai vao system prompt de AI dieu chinh cach giang day
- Session summary tich luy qua tung buoi hoc

**Free Chat:**
- Hoi thoai song ngu Anh-Viet voi AI
- Lich su chat luu tru cuc bo (SQLite)
- Pipeline status hien thi trang thai STT/SLM/TTS theo thoi gian thuc

## Yeu cau thiet bi

| Tier | RAM | SLM offline |
|------|-----|-------------|
| Tier 2 (optimal) | 8GB+ | Qwen3-0.6B Q5 |
| Tier 1 (target) | 6GB | Qwen3-0.6B Q4 |
| Tier 3 (basic) | 4GB | Qwen3-0.6B Q4, context nho hon |
| Khong ho tro | <3GB | — |

Cloud SLM hoat dong tren moi thiet bi Android co ket noi mang, bat ke RAM.

## Tech stack

| Layer | Thu vien | Phien ban |
|-------|---------|-----------|
| Framework | Flutter | 3.x stable |
| State | flutter_riverpod | ^3.0.0 |
| Navigation | go_router | ^14.0.0 |
| Database | drift + sqlite3 | ^2.22.0 |
| SLM on-device | llamadart | ^0.6.10 |
| STT + TTS | sherpa_onnx | ^1.12.36 |
| HTTP (cloud) | dio | — |
| Audio | record + just_audio | ^6.2.0 / ^0.10.5 |

## Cau truc repo

```
seedsower-ai/
  app/          # Flutter app (Android primary target)
  docs/
    plans/      # MVP implementation plan
    researchs/  # 4 bai nghien cuu (58 nguon tham khao)
```

## Bat dau

```bash
# Tao file .env voi API keys
cp app/.env.example app/.env
# Chinh sua .env: them GEMINI_API_KEY, GROQ_API_KEY, hoac OPENROUTER_API_KEY

cd app
flutter pub get
flutter test
flutter run --dart-define-from-file=.env
```

App van chay neu khong co API key — chi can khong co mang, Qwen3-0.6B se duoc tai ve va su dung.

## Trang thai

- MVP hoan chinh: release APK ~175MB, da chay tren thiet bi Android
- 10 nhiem vu A1 voi day du noi dung (7 hoat dong/nhiem vu)
- 111 commits, test suite pass

## Bao mat

App huang den hoc sinh vi thanh nien:
- ContentFilter loc dau vao/dau ra truoc khi truyen cho SLM va TTS
- PromptGuard phat hien va chan prompt injection
- Khong thu thap PII, du lieu hoc tap luu cuc bo (SQLite ma hoa)

## Giay phep

Chua xac dinh.
