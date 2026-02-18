# SeedSower AI

Ung dung hoc tieng Anh offline cho hoc sinh nong thon Viet Nam, chay hoan toan tren thiet bi (on-device AI).

## Van de

65% hoc sinh nong thon Viet Nam khong co giao vien tieng Anh chuyen trach. Internet khong on dinh, chi phi cloud AI qua cao. SeedSower AI giai quyet bang cach chay 3 mo hinh AI truc tiep tren smartphone Android 6GB+ RAM.

## Cong nghe

**AI Pipeline (offline):**

| Thanh phan | Mo hinh | Kich thuoc |
|------------|---------|------------|
| Speech-to-Text | Whisper Small (ONNX) | ~300MB |
| Language Model | Qwen3-4B Q4_K_M (GGUF) | ~2.5GB |
| Text-to-Speech | Kokoro-82M INT8 (ONNX) | ~80MB |

**Pipeline tuan tu:** Chi 1 mo hinh lon tai 1 thoi diem, peak RAM 3.85GB tren thiet bi 6GB.

**Tech stack:** Flutter 3.x, Riverpod 3.0, llamadart, sherpa_onnx, drift (SQLCipher)

## Cau truc repo

```
seedsower-ai/
  app/          # Flutter app (Android)
  docs/
    plans/      # MVP implementation plan, checklist
    researchs/  # 4 bai nghien cuu (58 nguon tham khao)
  .claude/      # Claude Code agents, rules, skills
```

## Phuong phap su pham

- **TBLT (Task-Based Language Teaching):** Nhiem vu thuc te — "ban nhan cho khach du lich", "chi duong ra cho"
- **Gamification:** Chu de "Nong trai Tieng Anh" — hat giong, dong vat, nong cu
- **Ca nhan hoa:** AI theo doi loi sai lap di lap lai, tu dong dieu chinh bai tap

## Trang thai

- Research: hoan tat (4 docs, 58 sources)
- Sprint 1 (Scaffolding + Device Tier): hoan tat
- Sprint 2-8: chua bat dau
- Muc tieu: Pilot test tai 1-2 truong THCS nong thon, nop thi sang tao EdTech

## Yeu cau

- Flutter 3.41+
- Android SDK 34+
- Thiet bi Android 6GB+ RAM (de test on-device AI)

## Bat dau

```bash
cd app
flutter pub get
flutter test
flutter run
```

## Giay phep

Chua xac dinh.
