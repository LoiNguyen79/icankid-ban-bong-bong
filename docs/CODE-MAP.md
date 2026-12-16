# Bản đồ code: Thuyền Bay

Trạng thái: **ĐÃ DUYỆT 16/12/2026 (Cổng 1)**. Theo kịch bản `docs/KICH-BAN-GAME.md` đã duyệt ngày 16/12/2026.

Godot 4.7.2, GDScript, 2D, màn hình dọc, khung gốc 720×1280, tự giãn theo máy.

## 1. Thư mục và người giữ

Mỗi đường dẫn chỉ có một người giữ. Không ai sửa đường dẫn của người khác.

| Đường dẫn | Nội dung | Người giữ | Bước |
|---|---|---|---|
| `game/project.godot`, `game/core/` | Tín hiệu chung, phiên chơi, chuyển màn, thông số cân bằng, kiểu dữ liệu | Opus | 1 |
| `game/gameplay/` | Thuyền, làn, cổng lì xì, kẹo, điều phối 4 chặng | Opus | 2a |
| `game/learning/` | Đọc gói từ, tạo câu hỏi, đáp án nhiễu, lặp từ sai | Sonnet A | 2b |
| `game/progress/` | Điểm, sao, huy hiệu, lưu máy, xếp hạng | Sonnet B | 2b |
| `tools/packs/` | Bảng Excel mẫu, công cụ chuyển Excel thành gói từ | Sonnet C | 2c |
| `game/packs/` | Dữ liệu gói từ | Haiku | 2c |
| `game/mascots/` | Chuyển động 5 mascot xuất từ Spine | Sonnet | 3a |
| `design/out/` | Hình do Codex làm, chờ duyệt | Codex | 3b |
| `game/themes/` | Hình đã duyệt, màu, danh mục theme | Opus chép vào sau khi duyệt | 3b |
| `game/ui/` | Menu, chọn bài, HUD, kết quả, xếp hạng | Sonnet | 3c |
| `game/ui/fx.gd`, `game/ui/shine.gdshader` | Hiệu ứng dùng chung: lóe sáng, sao và cánh hoa bung, chữ điểm cộng, vệt sáng quét banner. Hình lấy từ theme: `big-star`, `rays`, `glow`, `sparkle`, `petal`, `banner` | Opus | 4 |
| `game/audio/` | Tiếng đọc, hiệu ứng, nhạc, bộ phát | Haiku (ElevenLabs) | 3d |
| `web/`, `xuat-web.sh`, `CHOI-WEB.bat` | Trang bọc khung dọc, lệnh xuất và lệnh mở bản web (kết quả ở `build/web/`) | Opus | 4 |
| `xuat-android.sh`, `game/android_icon/` | Lệnh xuất APK chơi thử, ký khóa debug (kết quả ở `build/android/`; thêm `cai` để cài lên máy đang cắm), và biểu tượng app | Opus | 4 |
| `game/tests/test_<phần>.gd` | Kiểm tra của từng phần | Người giữ phần đó | cùng bước |

## 2. Ai được gọi ai

```
            core  (mọi phần đều dùng, core không gọi ai)
              |
   +----------+-----------+-----------+
learning   gameplay    progress      ui
   ^          |            ^          |
   +----------+            +----------+
```

- `gameplay` hỏi `learning` để lấy câu hỏi. `ui` hỏi `progress` để lấy điểm và xếp hạng.
- Mọi liên lạc khác đi qua tín hiệu trong `core/events.gd`.
- `themes`, `audio`, `mascots` chỉ cung cấp tài nguyên theo tên. Thiếu file thì hiện hình khối hoặc im lặng, không báo lỗi. Nhờ vậy bản chơi thử chạy được khi chưa có hình và tiếng.

## 3. File chính

| File | Nhiệm vụ |
|---|---|
| `core/events.gd` | Danh sách tín hiệu chung (autoload `Events`) |
| `core/session.gd` | Bé đang chơi, bài, mức độ, theme hiện tại (autoload `Session`) |
| `core/router.gd` | Chuyển màn (autoload `Router`) |
| `core/assets.gd` | Lấy hình, tiếng, mascot theo tên, có bản thay thế (autoload `Assets`) |
| `core/balance.gd` | Thời lượng chặng, tốc độ, điểm; nơi duy nhất chứa con số cân bằng |
| `core/question.gd` | Kiểu dữ liệu câu hỏi |
| `learning/pack_loader.gd` | Đọc và kiểm tra gói từ |
| `learning/question_director.gd` | Chọn câu tiếp theo, nhận kết quả đúng/sai |
| `gameplay/run.tscn` | Màn chơi |
| `gameplay/stage_runner.gd` | Chạy lần lượt các đoạn theo thời gian |
| `gameplay/boat.gd`, `gate.gd`, `candy.gd` | Thuyền, cổng lì xì, kẹo |
| `progress/score_keeper.gd` | Tính điểm, chuỗi đúng, sao |
| `progress/save_store.gd` | Lưu và đọc dữ liệu trên máy |
| `progress/leaderboard.gd` | Xếp hạng; thay được bằng bản nối máy chủ sau này |
| `gameplay/sky.gd` | Nền theo chặng, cánh hoa bay |
| `mascots/mascot.gd` | Phát chuyển động mascot từ tấm lưới khung hình |
| `ui/kit.gd` | Nút, thẻ, chữ, biểu tượng dùng chung |
| `ui/home.tscn` | Màn chính, chọn bé, thêm bé, chọn bài |
| `ui/hud.tscn`, `result.tscn`, `ranking.tscn` | Thanh trên khi chơi, kết quả, xếp hạng |
| `tools/chep_hinh.py` | Chép hình đã duyệt từ `design/out/` sang game |
| `tools/mascot/xuat.py`, `dong_goi.py` | Xuất mascot từ Spine (cú phải bật skin mũ), gom thành tấm lưới |
| `tools/audio/cat_giong.py` | Cắt giọng đọc thành từng từ và kiểm tra lại |

## 4. Tín hiệu chung

| Tín hiệu | Bên phát | Bên nghe |
|---|---|---|
| `run_started(pack_id, level)` | gameplay | progress, ui, audio |
| `stage_started(stage)` | gameplay | ui, audio |
| `question_shown(question)` | gameplay | ui, audio |
| `question_answered(question, correct)` | gameplay | progress, ui, audio |
| `candy_collected()` | gameplay | progress, audio |
| `score_changed(score, streak, multiplier)` | progress | ui |
| `run_finished()` | gameplay | progress |
| `result_ready(result)` | progress | ui |

`question_answered` phát đúng 40 lần mỗi lượt. Câu ghép chữ chỉ phát một lần khi ghép xong; sai bất kỳ chữ nào thì cả câu tính là sai.

## 5. Định dạng dữ liệu

### Gói từ: `game/packs/<id>.json`

```json
{
  "id": "demo-new-year",
  "grade": 0, "unit": 0, "lesson": 1,
  "title": "New Year", "title_vi": "Năm mới",
  "items": [
    {"id": "gift", "text": "gift", "vi": "món quà", "image": "gift", "audio": "gift", "spell": "gift"},
    {"id": "fireworks", "text": "fireworks", "vi": "pháo hoa", "image": "fireworks", "audio": "fireworks", "spell": null},
    {"id": "lion-dance", "text": "lion dance", "vi": "múa lân", "image": "lion-dance", "audio": "lion-dance", "spell": "lion"},
    {"id": "happy-new-year", "text": "Happy New Year", "vi": "Chúc mừng năm mới", "image": "happy-new-year", "audio": "happy-new-year", "spell": "*"}
  ]
}
```

- `spell`: từ dùng cho chặng ghép chữ, dài 3 đến 6 chữ cái. `"*"` là ghép từng từ của cả cụm. `null` là không dùng ở chặng này.
- Gói hợp lệ: đúng 10 mục, `id` không trùng, ít nhất 4 mục có `spell`. Công cụ Excel chia bài dài và báo lỗi theo số dòng.
- `game/packs/index.json` liệt kê các gói theo khối, unit, bài để màn chọn bài đọc.

### Câu hỏi

| Trường | Ý nghĩa |
|---|---|
| `kind` | `LISTEN_PICTURE`, `PICTURE_TEXT`, `SPELL_LETTERS`, `ORDER_WORDS` |
| `item` | Mục từ vựng đang hỏi |
| `steps` | Danh sách cổng phải qua; mỗi cổng có `choices` và `answer_index` |

Hai kiểu đầu có 1 cổng. Kiểu ghép có nhiều cổng.

### Dữ liệu lưu: `user://save.json`

```json
{
  "version": 1,
  "last_profile": "p1",
  "profiles": [{
    "id": "p1", "nick": "Bin", "mascot": "fox", "level": 1,
    "best": {"demo-new-year|1": {"score": 9800, "stars": 3, "accuracy": 0.95}},
    "weak": {"lantern": 2},
    "badges": ["first_run"]
  }]
}
```

`best` giữ mức cao nhất của từng trường riêng, nên phá kỷ lục điểm không làm mất sao. `last_profile` là bé chơi gần nhất, được chọn sẵn khi mở app.

Ghi ra file tạm rồi mới thay file chính, để tắt máy giữa chừng không mất dữ liệu. Ghi lỗi (máy đầy) thì giữ nguyên bản cũ. Không lưu họ tên, trường, ảnh.

## 6. Con số cân bằng

| | Mở màn | Làm quen | Chặng 1 | Chặng 2 | Chặng 3 | Chặng 4 | Về đích |
|---|---|---|---|---|---|---|---|
| Giây | 15 | 40 | 60 | 60 | 60 | 45 | 20 |
| Câu | | | 12 | 12 | 4 | 12 | |
| Giây mỗi câu | | 4 mỗi từ | 5 | 5 | 15 | 3,75 | |

- Số làn bằng số lựa chọn: mức 1 có 2 làn, mức 2 có 3 làn. Không có làn trống.
- Kẹo: 2 viên mỗi câu ở chặng 1, 2, 4 (72 viên), 7 viên mỗi câu ở chặng 3 (28 viên). Tổng 100.
- Điểm tối đa: 400 (4 câu x1) + 1.000 (5 câu x2) + 9.300 (31 câu x3) + 1.000 (kẹo) = 11.700.
- Câu trả lời sai: từ đó thế vào một lượt sau trong cùng lượt chơi, tổng vẫn 40 câu.
- App bị ẩn hoặc có cuộc gọi: tự tạm dừng.

**Đổi so với kịch bản:** chặng 3 mức 1 điền **2** chỗ trống thay vì 1. Nếu chỉ 1 thì bé chờ 15 giây mới có một cổng, rất chán.

## 7. Kiểm tra tự động

Chạy `sh test.sh` ở thư mục gốc (hoặc `sh test.sh learning` cho một phần). Dùng Godot không mở cửa sổ, không cần cài thêm gì.

| Phần | Phải chứng minh được |
|---|---|
| learning | Mỗi lượt đủ 40 câu; đáp án đúng luôn có mặt, không trùng; từ sai quay lại |
| progress | Đúng hết và đủ kẹo ra 11.700; mốc sao 60/80/95%; file lưu hỏng không làm sập game |
| packs | Mọi gói hợp lệ; gói sai báo đúng lỗi |
| gameplay | Chạy nhanh một lượt từ đầu đến cuối, phát đúng 40 lần trả lời, tổng thời gian 300 giây |

Opus chạy toàn bộ kiểm tra trước mỗi cổng duyệt.

## 8. Thứ tự làm

1. **Bước 1 (Opus):** tạo dự án Godot và `core/`. Sau bước này phần chung bị khóa; muốn đổi phải qua Opus.
2. **Bước 2 (song song):** gameplay, learning, progress, công cụ và dữ liệu gói từ. Opus ghép lại thành bản hình khối chơi được trên máy tính. **Cổng 2: bạn chơi thử.**
3. **Bước 3:** mascot, thiết kế của Codex, âm thanh song song. **Cổng 3: bạn duyệt hình và giọng mẫu**, sau đó mới code giao diện thật.
4. **Bước 4:** ghép, xuất **bản web cho người dùng chơi thử trước** (`sh xuat-web.sh`, rồi mở `CHOI-WEB.bat`), sau đó mới tới điện thoại Android. **Bước 5:** Opus phiên riêng review. **Cổng 4.**

Đề xuất bật git cục bộ trong thư mục dự án từ bước 1, để kiểm tra được mỗi model chỉ sửa đúng phần của mình và quay lại bản cũ khi cần. Không đẩy lên mạng.

## 9. Hàm các phần gọi nhau

```gdscript
# learning
PackLoader.list_packs() -> Array            # nội dung "packs" trong packs/index.json
PackLoader.load_pack(id: String) -> Dictionary   # {} nếu lỗi
PackLoader.validate(pack: Dictionary) -> PackedStringArray   # rỗng là hợp lệ
QuestionDirector.new().setup(pack: Dictionary, level: int, weak: Dictionary = {}, random_seed: int = -1)
director.next(stage: int) -> Question       # stage là Balance.Stage
director.report(question: Question, correct: bool)

# progress (autoload SaveStore, ScoreKeeper)
SaveStore.profiles() -> Array
SaveStore.add_profile(nick: String, mascot: String, level: int) -> String   # trả id
SaveStore.profile(id: String) -> Dictionary  # {} nếu không có
SaveStore.save_result(profile_id: String, result: Dictionary)
ScoreKeeper.score / streak / correct_count / candy_count
Leaderboard.top(pack_id: String, level: int, limit: int = 10) -> Array   # [{"nick","mascot","score","stars"}]
```

`packs/index.json`: `{"packs": [{"id","grade","unit","lesson","title","title_vi"}]}`

Kết quả trong `result_ready`: `{"pack_id","level","score","correct","total","accuracy","stars","candies","weak": Array[String], "asked": Array[String], "is_best": bool, "new_badges": Array[String]}`
