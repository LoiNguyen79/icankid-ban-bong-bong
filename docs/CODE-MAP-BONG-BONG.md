# Bản Đồ Code: Bong Bóng Giải Cứu

Trạng thái: **CHỜ DUYỆT CỔNG 1** (theo kịch bản `docs/KICH-BAN-BONG-BONG.md` đã duyệt 23/12/2026).

Nền tảng: **Godot 4.7.2**, GDScript, 2D, màn hình dọc khung gốc `720×1280` (tự giãn theo máy), xuất được **Web HTML5** và **Android APK**. Đặt trong thư mục riêng `game-bong-bong/` để **không ảnh hưởng** dự án *Thuyền Bay* (`game/`).

---

## 1. Cấu Trúc Thư Mục & Phân Công (Chống Chồng Chéo)

Mỗi thư mục chỉ có **một bên giữ**. Không ai sửa thư mục của bên khác.

| Đường dẫn | Nội dung | Bên giữ | Bước |
|---|---|---|---|
| `game-bong-bong/project.godot`, `game-bong-bong/core/` | Autoload (`Events`, `Session`, `Router`, `Assets`), `Balance`, `Question`, `RoundConfig` | Agent chính (Điều phối) | 1 |
| `game-bong-bong/gameplay/` | Vòng chơi, mascot treo dây, chùm bong bóng, bệ bắn (Tap & Aim), nền trời 4 khung giờ, Cú cứu hộ | Agent chính | 2a |
| `game-bong-bong/learning/` | `PackLoader` (hỗ trợ ngân hàng từ theo vòng + tương thích ngược), `RoundDirector` (chọn từ, đáp án nhiễu, lặp từ sai) | **Codex** (Agent chính duyệt) | 2b |
| `game-bong-bong/progress/` | `ScoreKeeper` (điểm, combo, thưởng giải cứu, sao, huy hiệu), `SaveStore`, `Leaderboard` | **Codex** (Agent chính duyệt) | 2b |
| `tools/packs-bong-bong/` | Bảng Excel mẫu có cột `Vòng` & `Đáp án nhiễu`, script `excel_to_packs.py` + test | **Codex** (Agent chính duyệt) | 2c |
| `game-bong-bong/packs/` | Gói từ mẫu (`demo-new-year.json` nâng cấp có phân vòng + `index.json` + ảnh từ) | Chép từ `game/packs/` + công cụ sinh | 2c |
| `game-bong-bong/mascots/` | 5 mascot spritesheet + JSON (sao chép nguyên bộ đã duyệt từ `game/mascots/`) | Agent chính (chép) | 2a |
| `design/briefs/bb-*.md` → `design/out/bb-*/` | Mỹ thuật riêng: bong bóng 4 màu + bong bóng băng/sao, pháo/ná bắn, nền bầu trời 4 khung giờ, mây cảnh báo, hiệu ứng nổ bọt, tên game | **Codex** (vẽ) → **Agent chính** (duyệt) | 3a |
| `game-bong-bong/themes/` | Hình đã duyệt chép từ `design/out/bb-*/` | Agent chính (sau duyệt) | 3a |
| `game-bong-bong/ui/` | Màn chính, chọn bé/bài/mức độ, HUD độ cao & điểm, màn kết quả & ôn từ sai, bảng xếp hạng | **Codex** / Agent chính | 3b |
| `game-bong-bong/audio/` | Tái sử dụng giọng đọc **Flicker** & nhạc từ `game/audio/`, bổ sung SFX `pop`, `boing`, `shoot`, `rescue` (ElevenLabs) | Agent chính | 3c |
| `game-bong-bong/tests/` | Bộ test tự động cho từng phần (`runner.tscn` + `test_*.gd`) | Bên giữ phần đó viết test của mình | cùng bước |
| `test-bong-bong.sh`, `CHOI-BONG-BONG.bat`, `xuat-web-bong-bong.sh`, `xuat-android-bong-bong.sh` | Lệnh kiểm tra, mở chơi thử, xuất Web (`build/web-bong-bong/`) & APK (`build/android/`) | Agent chính | 1 & 4 |

---

## 2. Sơ Đồ Phụ Thuộc (Ai Được Gọi Ai)

```mermaid
flowchart TD
    CORE["core/ (Mọi phần đều dùng, core không gọi ai)"]
    LEARN["learning/ (PackLoader, RoundDirector)"]
    GAME["gameplay/ (Run, TetheredMascot, BubbleCluster, Launcher)"]
    PROG["progress/ (ScoreKeeper, SaveStore, Leaderboard)"]
    UI["ui/ (Home, HUD, Result, Ranking)"]

    CORE --> LEARN
    CORE --> GAME
    CORE --> PROG
    CORE --> UI
    GAME -->|"Hỏi câu tiếp theo & báo kết quả"| LEARN
    UI -->|"Lấy điểm, hồ sơ, BXH"| PROG
```

- Mọi giao tiếp chéo khác đi qua tín hiệu trong `core/events.gd`.
- `themes/`, `audio/`, `mascots/` chỉ cung cấp tài nguyên qua `Assets`. Thiếu file → tự vẽ hình khối/bong bóng vector dự phòng hoặc dùng TTS/im lặng, không bao giờ lỗi. Nhờ vậy **Bản chơi thử Bước 2 chạy mượt ngay cả trước khi vẽ mỹ thuật Bước 3**.

---

## 3. Các File Chính Trong `game-bong-bong/`

| File | Nhiệm vụ |
|---|---|
| `core/events.gd` | Tín hiệu chung (autoload `Events`) |
| `core/session.gd` | Hồ sơ bé đang chơi, `pack_id`, `level` (1 hoặc 2), `shoot_mode` (`TAP` hoặc `AIM`), `theme_id` (autoload `Session`) |
| `core/router.gd` | Chuyển màn: `home` ↔ `run` ↔ `result` / `ranking` (autoload `Router`) |
| `core/assets.gd` | Nạp texture theme, icon, hình từ vựng, giọng đọc + fallback TTS, phát SFX & nhạc nền (autoload `Assets`) |
| `core/balance.gd` | Nơi duy nhất chứa toàn bộ thông số cân bằng (số vòng, số câu, điểm, combo, tốc độ bay, độ cao) |
| `core/question.gd` | Kiểu dữ liệu `Question` (`LISTEN_IMAGE`, `IMAGE_WORD`, `SPELL_LETTERS`, `ORDER_WORDS`) |
| `learning/pack_loader.gd` | Đọc & kiểm tra gói từ JSON (tương thích ngược gói cũ của *Thuyền Bay* + hỗ trợ `rounds` và `tags` từng vòng) |
| `learning/round_director.gd` | Tạo danh sách câu hỏi theo từng vòng chơi, chọn đáp án nhiễu, ưu tiên lặp lại từ sai & từ yếu |
| `gameplay/run.tscn` & `round_runner.gd` | Màn chơi chính; điều phối Mở màn/Làm quen → 4 Vòng giải cứu (Nhím, Cáo, Hà Mã, Khỉ) → Về đích |
| `gameplay/tethered_mascot.gd` | Mascot treo dây nối lên chùm bong bóng; điều khiển độ cao `0.0..1.0`, hiệu ứng đáp đất ăn mừng & Cú bay kéo xuống khi chạm mây |
| `gameplay/bubble_cluster.gd` & `bubble.gd` | Quản lý 2–4 bong bóng (Hình / Từ / Chữ cái / Cụm từ / Power-up), lực đẩy mềm chống chồng lấn, đung đưa theo gió, hiệu ứng nổ "BỤP!" / nảy "BOING!" |
| `gameplay/launcher.gd` & `projectile.gd` | Bệ bắn dưới đất (Cáo hoặc Hà Mã cầm pháo/ná); hỗ trợ cả **Tap-to-Shoot** (Mức 1) và **Aim & Shoot có đường ngắm chấm bi + aim-assist** (Mức 2) |
| `gameplay/sky_bg.gd` | Bầu trời chuyển màu theo 4 khung giờ, mây trôi, vạch mây cảnh báo phía trên |
| `progress/score_keeper.gd` | Tính điểm, chuỗi combo, thưởng giải cứu mascot, sao, huy hiệu (autoload `ScoreKeeper`) |
| `progress/save_store.gd` | Lưu/đọc `user://bong_bong_save.json` an toàn (ghi file tạm trước khi thay) (autoload `SaveStore`) |
| `progress/leaderboard.gd` | Bảng xếp hạng cục bộ theo bài & mức độ |
| `ui/home.tscn`, `hud.tscn`, `result.tscn`, `ranking.tscn` | Các màn giao diện dùng `Baloo 2` và bảng màu iCanKid |

---

## 4. Tín Hiệu Chung (`core/events.gd`)

| Tín hiệu | Bên phát | Bên nghe |
|---|---|---|
| `run_started(pack_id: String, level: int, question_count: int, round_count: int)` | gameplay | progress, ui |
| `round_started(round_index: int, mascot_id: String, mode: int)` | gameplay | ui, audio |
| `question_shown(question: Question)` | gameplay | ui, audio |
| `question_answered(question: Question, correct: bool)` | gameplay | progress, ui, audio |
| `mascot_altitude_changed(altitude: float)` | gameplay | ui |
| `mascot_rescued(round_index: int, mascot_id: String, perfect: bool)` | gameplay | progress, ui, audio |
| `owl_assisted(round_index: int)` | gameplay | ui, audio |
| `powerup_triggered(kind: String)` | gameplay | gameplay, ui, audio |
| `score_changed(score: int, streak: int, multiplier: float)` | progress | ui |
| `run_finished()` | gameplay | progress |
| `result_ready(result: Dictionary)` | progress | ui |

> Quy tắc: `question_answered` phát đúng **28 lần** mỗi lượt chơi. Câu ghép chữ/ghép cụm từ chỉ phát 1 lần khi hoàn tất cả các bước của câu; nếu sai bất kỳ chữ/từ nào trong câu đó thì tính là sai (vẫn tiếp tục cho bé bắn tiếp để hoàn thành từ và giải cứu mascot).

---

## 5. Định Dạng Ngân Hàng Từ Theo Từng Vòng (`packs/<id>.json`)

### Tương thích ngược + Mở rộng cho từng vòng

```json
{
  "id": "demo-new-year",
  "grade": 0,
  "unit": 0,
  "lesson": 1,
  "title": "New Year",
  "title_vi": "Năm mới",
  "items": [
    {
      "id": "gift",
      "text": "gift",
      "vi": "món quà",
      "image": "gift",
      "audio": "gift",
      "spell": "gift",
      "rounds": [1, 2, 3, 4],
      "distractors": ["cake", "lantern"]
    }
  ],
  "rounds": [
    {"round_id": 1, "mascot": "hedgehog", "mode": "LISTEN_IMAGE", "count": 8},
    {"round_id": 2, "mascot": "fox",      "mode": "IMAGE_WORD",   "count": 8},
    {"round_id": 3, "mascot": "hippo",    "mode": "SPELL_LETTERS","count": 4},
    {"round_id": 4, "mascot": "monkey",   "mode": "MIXED_ORDER",  "count": 8}
  ]
}
```

- Trường `"rounds"` ở cả cấp gói lẫn cấp từng từ đều **tùy chọn**:
  - Nếu gói không khai báo `"rounds"`, game dùng cấu hình 4 vòng mặc định trong `Balance`.
  - Nếu một từ không khai báo `"rounds"` (như file cũ của *Thuyền Bay*), từ đó mặc định dùng được cho mọi vòng phù hợp.
- **File Excel mẫu (`tools/packs-bong-bong/mau-tu-vung-bong-bong.xlsx`):** giữ nguyên các cột của *Thuyền Bay* và thêm 2 cột tùy chọn cuối:
  - `Vòng chơi` (VD: `1,2,3` hoặc `4` hoặc để trống = tất cả vòng)
  - `Đáp án nhiễu` (tùy chọn, cách nhau dấu phẩy)
- Chạy `python tools/packs-bong-bong/excel_to_packs.py <file.xlsx> game-bong-bong/packs` để cập nhật ngân hàng từ không cần sửa code.

---

## 6. Con Số Cân Bằng (`core/balance.gd`)

| Giai đoạn | Mascot được cứu | Xạ thủ | Số câu | Kiểu nội dung trên bong bóng |
|---|---|---|---|---|
| **Làm quen** | Cú hướng dẫn | — | 0 *(tối đa 10 bong bóng mẫu)* | Hình + Chữ + Giọng đọc |
| **Vòng 1** | Nhím (`hedgehog`) | Cáo (`fox`) | 8 | **Hình ảnh** (Nghe → bắn hình) |
| **Vòng 2** | Cáo (`fox`) | Hà Mã (`hippo`) | 8 | **Từ tiếng Anh** (Nhìn hình → bắn từ) |
| **Vòng 3** | Hà Mã (`hippo`) | Cáo (`fox`) | 4 | **Chữ cái / Ký tự** (Mức 1: điền 2 chữ thiếu; Mức 2: ghép cả từ) |
| **Vòng 4** | Khỉ (`monkey`) | Cáo (`fox`) | 8 | **Trộn Hình/Từ + Ghép cụm từ** theo thứ tự |
| **Tổng** | **4 mascot** | | **28 câu** | |

### Điểm, Sao & Vật lý độ cao
- **Số bong bóng trên trời mỗi bước:** Mức 1 = `3` quả (hoặc `2` ở câu rất dễ), Mức 2 = `4` quả. Đường kính bong bóng tối thiểu `152px` trên khung `720×1280`.
- **Điểm câu đúng:** `100` điểm × hệ số chuỗi:
  - Chuỗi 1–2: `×1` (`100`)
  - Chuỗi 3–5: `×1.5` (`150`)
  - Chuỗi 6–9: `×2` (`200`)
  - Chuỗi 10+: `×3` (`300`)
- **Thưởng giải cứu hoàn hảo (không cần Cú đỡ):** `+300` điểm / vòng (4 vòng = `1.200`).
- Bài Năm mới có 28 câu và đạt tối đa 8.350 điểm. Bài Lớp học vui vẻ có 22 câu và đạt tối đa 6.550 điểm. Số sao dựa trên tỉ lệ câu đúng của bài đang chơi.
- **Mốc sao:** 1 sao ≥ `60%`, 2 sao ≥ `80%`, 3 sao ≥ `95%`.
- **Độ cao mascot (`0.0` = mặt đất, `1.0` = đám mây cảnh báo):**
  - Bắt đầu vòng ở `0.55`.
  - Trôi lên tự nhiên: `+0.014/giây` (Mức 1) | `+0.022/giây` (Mức 2).
  - Bắn đúng 1 câu/bước: hạ đều về `0.0` theo số câu còn lại của vòng.
  - Bắn sai 1 lần: nhích lên `+0.13`, bong bóng sai nảy đàn hồi.
  - Chạm `1.0`: Cú bay ra kéo mascot về `0.60`, phát lại từ + làm sáng bong bóng đúng (không Game Over).

---

## 7. Hợp Đồng Hàm Giữa Các Phần

```gdscript
# learning/
PackLoader.list_packs() -> Array
PackLoader.load_pack(id: String) -> Dictionary
PackLoader.validate(pack: Dictionary) -> PackedStringArray
RoundDirector.new().setup(pack: Dictionary, level: int, weak: Dictionary = {}, random_seed: int = -1) -> RoundDirector
director.round_config(round_index: int) -> Dictionary    # {"round_id", "mascot", "mode", "count"}
director.next_question(round_index: int) -> Question
director.report(question: Question, correct: bool)

# progress/ (autoload SaveStore, ScoreKeeper)
SaveStore.profiles() -> Array
SaveStore.add_profile(nick: String, mascot: String, level: int) -> String
SaveStore.profile(id: String) -> Dictionary
SaveStore.save_result(profile_id: String, result: Dictionary)
ScoreKeeper.score / streak / correct_count / rescued_count
Leaderboard.top(pack_id: String, level: int, limit: int = 10) -> Array
```

---

## 8. Kiểm Tra Tự Động (`test-bong-bong.sh`)

Chạy Godot headless không cần mở cửa sổ:
- `test_core.gd`: kiểm tra `Balance` (tính ra đúng `MAX_SCORE = 8350`, mốc sao, công thức combo).
- `test_learning.gd`: kiểm tra `PackLoader` (đọc được gói cũ *Thuyền Bay* lẫn gói mới có `rounds`; bắt đúng lỗi gói hỏng) & `RoundDirector` (đủ 28 câu qua 4 vòng, đúng chế độ từng vòng, không trùng lựa chọn, lặp lại từ sai).
- `test_progress.gd`: đúng hết 28 câu + 4 lần giải cứu hoàn hảo ra đúng `8.350` điểm; lưu file hỏng không làm sập game.
- `test_gameplay.gd`: giả lập trọn 1 lượt chơi từ Làm quen → 4 vòng → Kết quả, xác minh phát đủ 28 `question_answered`, 4 `mascot_rescued`, kích hoạt đúng `owl_assisted` khi độ cao chạm `1.0`.

---

## 9. Trình Tự Triển Khai (Phối Hợp Cùng Codex)

1. **Bước 1 (Agent chính – ngay sau khi bạn duyệt Cổng 1):** Tạo `game-bong-bong/project.godot`, `core/`, sao chép mascot/font/icon/audio sẵn có, tạo script `test-bong-bong.sh` và `CHOI-BONG-BONG.bat`.
2. **Bước 2 (Chạy song song Agent chính + Codex):**
   - **Agent chính** làm `gameplay/` (vật lý bong bóng kéo mascot, bắn Tap & Aim, 4 vòng chơi, Cú cứu hộ, màn chơi thử hình khối).
   - **Codex** làm `learning/`, `progress/` và `tools/packs-bong-bong/` theo đúng hợp đồng mục 5–7.
   - Agent chính kiểm tra chéo, chạy `test-bong-bong.sh` xanh toàn bộ → **Cổng 2: bạn mở chơi thử trên máy tính để chốt độ vui và cảm giác bắn.**
3. **Bước 3 (Codex vẽ mỹ thuật + ElevenLabs SFX):**
   - Giao Codex qua `design/briefs/bb-*.md` → `design/out/bb-*/`, duyệt từng ảnh rồi chép vào `game-bong-bong/themes/`.
   - **Cổng 3: bạn duyệt hình mẫu & SFX**, sau đó hoàn thiện `ui/`.
4. **Bước 4:** Xuất bản **Web** (`xuat-web-bong-bong.sh`), gắn thử vào `web-sanh`, và xuất **Android APK** (`xuat-android-bong-bong.sh`) → **Cổng 4: nghiệm thu.**
