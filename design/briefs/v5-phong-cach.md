# Prompt phong cách chung cho hình V5

Cách dùng: đính kèm ảnh mẫu `design/out/v5-agy/goc/IM41.jpg`, dán nguyên khối PHONG CÁCH, rồi thêm phần NỘI DUNG của từng hình. Không sửa khối PHONG CÁCH giữa các hình.

## PHONG CÁCH (giữ nguyên cho mọi hình)

```
STYLE - match the attached reference image exactly:
- Cheerful flat 2D cartoon icon for children aged 6-11, one consistent set.
- Outline: one continuous dark brown outline (#47241C) around every object, same medium thickness everywhere, about 1% of the picture width, rounded ends. Never black, blue or coloured outlines.
- Shading: flat colour, plus one slightly darker tone on the right side and one small soft white highlight at the upper left. No gradients, texture, 3D render, glow or painterly effects.
- Light always comes from the upper left.
- Colours: red #F0383F, blue #2F7DE1, yellow #FBB315, green #8DC540, purple #9B5DE5, orange #F59A45, navy #14295C. Use only the colours named in the subject, chosen from this list, plus natural skin, hair, wood and metal.
- Children: large round head, about 3 heads tall, big dark brown oval eyes with one white highlight, small nose, soft pink cheeks, warm light skin, dark brown hair, simple plain clothes, five fingers on each hand.
- Simple rounded shapes, few details, readable at 90 px.
- Front view, subject centred, all key details inside the central 70%, nothing touching the edges.
- Background: one perfectly flat solid colour {BACKGROUND}. No shadow on the background, no frame, no scenery unless named.
- No text, digits, sparkles or extra props unless named in the subject.
```

`{BACKGROUND}`: `pure green #00FF00`; dùng `pure magenta #FF00FF` khi hình có màu xanh lá (IM14, IM43, IM44, IM81, IM83).

## NỘI DUNG (thay cho từng hình)

```
SUBJECT: <câu đầu trong cột G của Image Bank, ví dụ: One plain red rectangular flag waving on a short pole, no emblem.>
```
