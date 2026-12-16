---
name: icankid-game
description: Quy trình làm game từ vựng iCanKid (Godot 2D). Dùng cho mọi việc của dự án game này, nhất là khi tạo hoặc sửa giao diện, hình ảnh, mascot (giao Codex), âm thanh, giọng đọc, nhạc (ElevenLabs), và khi duyệt kết quả (Opus).
---

# Quy trình game từ vựng iCanKid

Kịch bản: `docs/KICH-BAN-GAME.md`. Bản đồ code: `docs/CODE-MAP.md` (có sau Cổng 1). Đọc phần liên quan trước khi làm.

## Quy tắc do người dùng đặt ra

1. Người dùng quyết định mọi việc trước khi làm. Chưa được duyệt ở cổng nào thì không làm việc sau cổng đó.
2. Thiết kế giao diện và hình ảnh: giao **Codex**.
3. Lời giao cho Codex chỉ gồm việc cần hoàn thành, không nói gì thêm.
4. **Opus** duyệt kết quả của Codex xem đã đúng chưa.
5. Âm thanh: dùng **ElevenLabs**.
6. Mỗi thư mục một người làm, không chồng chéo.

Màn hình **dọc**, khung gốc 720×1280. Mọi thiết kế, nền và bố cục theo khung này.

## Giao việc cho Codex

Viết lời giao vào `design/briefs/<mã-việc>.md`. Chỉ ghi những gì cần để làm xong việc: làm gì, kích thước, nền trong suốt hay không, ảnh mẫu đính kèm, nơi lưu file. Không kể bối cảnh dự án, lý do, quy trình duyệt, tên model khác, lời chào hay lời khen. Một lời giao là một việc.

Ví dụ trọn vẹn một lời giao:

```
Vẽ bao lì xì 2D cho game, theo phong cách mascot trong ảnh đính kèm.
Mảng màu phẳng, góc bo tròn. Màu đỏ, viền vàng #FBB315. Giữa có ô trống màu kem để đặt hình.
PNG 512x512, nền trong suốt, không có chữ.
Lưu: design/out/li-xi/li-xi.png
```

Chạy bằng Bash, từ thư mục gốc của dự án, ở chế độ nền:

```bash
codex exec --skip-git-repo-check -s workspace-write -C "D:/Claude code/ican kid" \
  -o "design/out/<mã-việc>/codex.txt" -i "<ảnh mẫu>" - < "design/briefs/<mã-việc>.md"
```

- Tạo `design/out/<mã-việc>/` trước khi chạy.
- Codex chỉ ghi vào `design/out/`. Không dùng các tùy chọn bỏ sandbox.
- Codex tạo ảnh tạm ở `~/.codex/generated_images` trên ổ C. Xong việc, kiểm tra file đã nằm trong `design/out/`. Không tự xóa ảnh của dự án khác trong thư mục tạm đó.
- Cần sửa: viết lời giao mới chỉ nêu chỗ phải sửa, đính kèm ảnh hiện tại.

## Opus duyệt

Duyệt bằng một agent Opus mới (`model: "opus"`). Đưa cho nó lời giao, ảnh mẫu và file kết quả; không đưa nhận xét của bên làm. Agent phải mở xem từng ảnh và trả về ĐẠT hoặc KHÔNG ĐẠT kèm chỗ sai cụ thể.

Kiểm tra:
- Đúng và đủ những gì lời giao yêu cầu; đúng kích thước, định dạng; nền trong suốt thật, viền sạch.
- Mascot giống hình gốc: tỉ lệ, màu, nét mặt, số chi tiết.
- Đúng màu iCanKid: `#0058A4`, `#8DC540`, `#FBB315`, `#E13B8E`. Chữ giao diện: Baloo 2.
- Trẻ lớp 1 nhìn là nhận ra ở kích thước điện thoại; nút bấm đủ lớn.
- Hình minh họa từ vựng chỉ hiểu theo một nghĩa.
- Không có chữ sai, chi tiết thừa, nội dung không hợp trẻ em.

Không đạt: giao Codex sửa, tối đa 2 lần. Sau đó vẫn không đạt thì dừng và hỏi người dùng. Đạt: chép sang `game/`, đưa người dùng duyệt ở cổng tương ứng.

## Mascot

- SVG: `C:\Users\ADMIN\Desktop\ICK\animation\svg marcot` (`Cáo.svg` ở đây là bộ phận rời).
- Spine có animation: `E:\Ican kid\anim_*`.
- Cú luôn đội mũ nâu có lông vũ: trong Spine, mũ nằm ở skin `non/skin0_non`, phải bật khi xuất.
- Luôn đính kèm hình gốc khi giao việc có mascot. Không vẽ lại nhân vật từ mô tả. Không sửa file gốc.

## Âm thanh bằng ElevenLabs

- Dùng các tool `mcp__ElevenLabs__*`: `text_to_speech` (đọc từ, cụm từ), `text_to_sound_effects` (hiệu ứng), `compose_music` (nhạc nền).
- Làm mẫu 1 giọng đọc, 1 hiệu ứng, 1 đoạn nhạc cho người dùng nghe và chọn trước. Duyệt xong mới làm hàng loạt, vì mỗi lần tạo đều tốn credit.
- Một giọng cố định cho toàn bộ từ vựng, đọc rõ và chậm vừa. Ghi `voice_id` đã chọn vào file này.
- Giọng đã chọn (người dùng duyệt 16/12/2026): **Flicker**, `voice_id` `piI8Kku0DcvcL6TTSeQt`, speed 0.85, stability 0.6. Thu từng từ thành file riêng.
- Lưu vào `design/out/audio/` rồi mới chép sang `game/audio/`, không để ở Desktop hay ổ C.
- Nghe lại bằng `speech_to_text` để đối chiếu từng từ. Opus duyệt danh sách lệch.
