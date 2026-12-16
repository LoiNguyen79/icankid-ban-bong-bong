# Thuyền Bay: kịch bản game

Dòng phụ: **Đón năm mới - May mắn đong đầy** (tên do người dùng đặt 16/12/2026).

Trạng thái: **ĐÃ DUYỆT 16/12/2026**, đổi sang màn hình dọc cùng ngày theo yêu cầu, bản 2 (đổi từ Giáng sinh sang Tết, từ vựng theo giáo trình). Bản web đã được người dùng đồng ý 16/12/2026; đã có bản Android chơi thử (APK ký khóa debug).

## 1. Ý tưởng

Cáo lái thuyền rồng bay qua bầu trời đêm giao thừa. Trời có 3 làn. Cú đọc một từ hoặc cụm từ tiếng Anh, các bao lì xì mang hình bay tới, bé vuốt trái hoặc phải để lái thuyền vào bao lì xì đúng. Gom đủ lì xì thì kịp về dự tiệc năm mới và pháo hoa nổ.

- Thể loại: chạy né theo làn, 2D, **màn hình dọc**. Thuyền ở phía dưới, bao lì xì bay từ trên xuống.
- Người chơi: học sinh lớp 1 đến lớp 5.
- Một lượt: khoảng 5 phút, học 10 từ hoặc cụm từ của một bài.
- Điều khiển: một ngón tay, vuốt hoặc chạm vào làn.
- Không có "Game over". Sai thì thuyền lắc nhẹ, mất chuỗi đúng, và từ đó quay lại ở lượt sau.

## 2. Vai của các mascot

Hai nguồn hình gốc, dùng nguyên, không vẽ lại nhân vật:

- `C:\Users\ADMIN\Desktop\ICK\animation\svg marcot`: SVG của cả 5 mascot, dùng cho menu, ảnh đại diện, bảng xếp hạng. Riêng `Cáo.svg` ở đây là các bộ phận rời, hình cáo hoàn chỉnh lấy từ Spine. Trong thư mục `ICK` còn có icon bục xếp hạng và loa dùng lại được.
- `E:\Ican kid`: bộ Spine của cả 5 mascot, dùng cho nhân vật chuyển động trong game.

Các file cần dùng sẽ được sao chép vào thư mục dự án, file gốc giữ nguyên. Vai được chọn theo animation đã có sẵn (theo tên animation, sẽ xem lại từng cái khi xuất hình).

| Mascot | Vai | Animation có sẵn |
|---|---|---|
| Cáo | Lái thuyền, nhân vật bé điều khiển | chạy, bay, chớp mắt, nói |
| Cú | Cô giáo đọc từ, hướng dẫn | bay, đi, nhảy, level up |
| Khỉ | Tinh nghịch, tráo lì xì ở chặng cuối | ngồi cười, gãi đầu, level up |
| Nhím | Tặng kẹo khi bé đúng nhiều lần liên tiếp | đưa kẹo, ngại ngùng, level up |
| Hà mã | Đón cả nhóm ở tiệc năm mới, vỗ tay | vỗ tay, đứng chờ |

Năm mới: thêm khăn đóng và áo dài. Các mascot đã tách riêng phần mũ, áo, giày, tay nên đổi trang phục được mà không phải vẽ lại nhân vật.

## 3. Một lượt chơi 5 phút

| Đoạn | Thời lượng | Bé làm gì | Luyện |
|---|---|---|---|
| Mở màn | 0:15 | Cú giao nhiệm vụ, thuyền cất cánh | |
| Làm quen | 0:40 | 10 bao lì xì bay qua, mỗi bao hiện hình, chữ và tiếng đọc | Nghe, nhìn |
| Chặng 1: Vườn hoa đào | 1:00 | Nghe từ, chọn hình đúng (12 lượt) | Nghe hiểu |
| Chặng 2: Phố đèn lồng | 1:00 | Nhìn hình, chọn chữ đúng (12 lượt) | Đọc |
| Chặng 3: Đêm pháo hoa | 1:00 | Nhặt chữ cái để ghép từ, hoặc nhặt từng từ để ghép cụm từ (4 câu) | Đánh vần, trật tự từ |
| Chặng 4: Khỉ tráo lì xì | 0:45 | Trộn cả hai kiểu câu hỏi, tốc độ nhanh hơn (12 lượt) | Ôn tập |
| Về đích | 0:20 | Hà mã đón, pháo hoa nổ, hiện điểm, sao và từ cần ôn | |
| **Tổng** | **5:00** | **40 câu trả lời** | |

### Hai mức độ

| | Mức 1 (lớp 1–2) | Mức 2 (lớp 3–5) |
|---|---|---|
| Số lựa chọn | 2 | 3 |
| Chặng 3 | Điền 1 chữ cái hoặc 1 từ còn thiếu | Ghép cả từ hoặc cả cụm từ theo thứ tự |
| Tốc độ | Chậm | Vừa |

## 4. Điểm và thành tích

- Đúng: 100 điểm. Đúng liên tiếp từ câu thứ 5: x2. Từ câu thứ 10: x3.
- Kẹo dọc đường: 10 điểm mỗi viên, 100 viên mỗi lượt.
- Số câu và số kẹo cố định, nên điểm tối đa luôn là 11.700. Các bé so điểm công bằng.
- Sao theo tỉ lệ đúng: 60% được 1 sao, 80% được 2 sao, 95% được 3 sao.
- Lưu cho từng bé: điểm cao nhất mỗi bài, số sao, từ hay sai, huy hiệu.
- Bảng xếp hạng tách riêng theo bài và theo mức độ. Chỉ dùng biệt danh và mascot đại diện, không lấy thông tin cá nhân của trẻ.

## 5. Từ vựng theo giáo trình

Bé (hoặc giáo viên, phụ huynh) chọn **Khối lớp → Unit → Bài**, rồi chơi đúng từ của bài đó.

- Mỗi bài là một file dữ liệu. Mỗi mục gồm: từ hoặc cụm từ, nghĩa tiếng Việt, hình, tiếng đọc.
- Đội nội dung điền một bảng Excel mẫu; công cụ chuyển bảng thành gói từ cho game. Thêm bài mới không cần sửa code.
- Mỗi lượt dùng 10 mục. Bài dài hơn được chia thành nhiều lượt; bài ngắn hơn thì ôn thêm từ bé hay sai.
- Cụm từ từ 3 từ trở lên (ví dụ "Happy New Year") dùng kiểu ghép từng từ. Từ đơn và cụm 2 từ dùng kiểu ghép chữ cái của một từ.

**Gói mẫu để làm bản chơi thử** (sẽ thay bằng giáo trình iCanKid khi có):

| Chủ đề | Từ và cụm từ |
|---|---|
| New Year | gift, cake, party, family, lantern, fireworks, lion dance, lucky money, peach blossom, Happy New Year |

## 6. Đổi theme

Theme là một thư mục riêng: nền, phương tiện, vật phẩm, phụ kiện mascot, nhạc, màu. Luật chơi không nhắc tới năm mới. Sau này đổi sang Giáng sinh thì thuyền rồng thành xe trượt tuyết, bao lì xì thành hộp quà. Theme và từ vựng độc lập với nhau: đang theme Tết vẫn học được bài bất kỳ trong giáo trình.

## 7. Hình ảnh

- Màu lấy từ logo iCanKid: xanh dương `#0058A4`, xanh lá `#8DC540`, vàng `#FBB315`, hồng `#E13B8E`.
- Nền đêm xanh đậm để mascot và bao lì xì nổi bật; đỏ và vàng Tết dùng làm màu nhấn. Nét bo tròn, mảng phẳng như mascot gốc.
- Chữ: Baloo 2, font đã dùng trong file Figma ICK app.

## 8. Bản đồ code (phác thảo)

Bản chi tiết sẽ viết thành `docs/CODE-MAP.md` ngay khi kịch bản được duyệt, trước dòng code đầu tiên.

```
game/
  core/       trạng thái game, tín hiệu chung, chuyển màn
  gameplay/   thuyền, làn, bao lì xì, 4 chặng
  learning/   chọn câu hỏi, đáp án nhiễu, lặp lại từ sai
  progress/   điểm, sao, huy hiệu, lưu, bảng xếp hạng
  ui/         menu, chọn khối/unit/bài, HUD, kết quả
  themes/     tet/ (sau này christmas/ ...)
  packs/      gói từ theo khối/unit, công cụ chuyển từ Excel
  mascots/    animation của 5 mascot
  audio/      phát tiếng đọc, nhạc, hiệu ứng
tests/        kiểm tra tự động
```

Quy tắc chống chồng chéo:

1. Mỗi thư mục chỉ có một người làm. Không ai sửa thư mục của người khác.
2. Các phần chỉ nói chuyện qua tín hiệu chung trong `core/` và định dạng dữ liệu đã chốt.
3. Cần đổi phần chung thì báo điều phối; chỉ điều phối được sửa `core/`.

## 9. Phân công và các cổng duyệt

| Bước | Việc | Model | Phụ thuộc | Bạn duyệt |
|---|---|---|---|---|
| 1 | `CODE-MAP.md`, định dạng dữ liệu, khung `core/` | Opus | | **Cổng 1:** bản đồ code |
| 2a | Bản chơi thử bằng hình khối: `gameplay/` | Opus | 1 | |
| 2b | `learning/` và `progress/` | Sonnet | 1 | |
| 2c | Công cụ và bảng Excel mẫu; gói New Year trong `packs/` | Sonnet làm công cụ, Haiku làm dữ liệu | 1 | **Cổng 2:** chơi thử, chốt độ vui và tốc độ |
| 3a | Xuất animation mascot từ Spine | Sonnet | Cổng 2 | |
| 3b | Thiết kế giao diện, hình nền, thuyền, bao lì xì, trang phục Tết, hình 10 từ mẫu | Codex làm, Opus duyệt | Cổng 2 | **Cổng 3:** hình mẫu trước khi làm hàng loạt |
| 3c | Code `ui/` theo thiết kế đã duyệt | Sonnet | Cổng 3 | |
| 3d | `audio/`: tiếng đọc, nhạc, hiệu ứng | ElevenLabs (Haiku chạy, Opus duyệt) | Cổng 2 | Nghe thử giọng mẫu |
| 4 | Ghép, kiểm tra trên điện thoại | Opus | 3 | |
| 5 | Review độc lập | Opus, phiên riêng | 4 | **Cổng 4:** bản phát hành |

Các việc 2a, 2b, 2c chạy song song vì nằm ở thư mục khác nhau; 3a, 3b, 3d cũng vậy.

Cách giao việc cho Codex, cách duyệt và cách làm âm thanh nằm trong skill dự án `.claude/skills/icankid-game/SKILL.md`.

## 10. Kỹ thuật và rủi ro

- **Godot 4.7.2** đã có trên máy, kèm bộ xuất Android.
- **Mascot là Spine 3.8.99**, còn bản Spine cho Godot dùng dữ liệu Spine 4.2. Đề xuất xuất mỗi animation thành chuỗi ảnh để chạy thẳng trong Godot. Cần xác nhận công ty có giấy phép Spine.
- **Mốc thời gian:** hôm nay là 16/12/2026, mùng 1 Tết là 06/02/2027. Đề xuất có bản chơi thử trước, chốt hình và âm thanh trong tháng 1, gửi duyệt store sớm vì thời gian store duyệt không do mình quyết định.
- **Giáo trình:** cần danh sách từ, cụm từ theo khối và unit của iCanKid. Chưa có thì vẫn làm được bản chơi thử bằng gói mẫu.
- **Xếp hạng giữa nhiều máy** cần máy chủ và tài khoản iCanKid. Bản đầu lưu trên máy, nhiều bé dùng chung một máy được.
