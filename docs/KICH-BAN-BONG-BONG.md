# Kịch Bản & Kế Hoạch Phát Triển Game: BONG BÓNG GIẢI CỨU

Trạng thái: **ĐÃ DUYỆT 23/12/2026**.

Tài liệu này được xây dựng đồng bộ với hệ sinh thái **iCanKid** hiện có trong dự án (5 mascot gốc, bảng màu thương hiệu, font Baloo 2, khung màn hình dọc `720×1280`, có thể gắn trực tiếp vào sảnh `web-sanh` cạnh *Chạy Đua* và *Thuyền Bay*).

---

## 1. Tổng Quan Ý Tưởng (Concept)

- **Tên đề xuất:** **Bong Bóng Giải Cứu** *(tên tiếng Anh gợi ý: Bubble Rescue)*
- **Câu chuyện:** Trong lễ hội ngoài trời của khu rừng iCanKid, những quả bong bóng thần kỳ bất ngờ cuốn lấy các bạn mascot (Nhím, Cáo, Hà Mã, Khỉ...) và **kéo các bạn bay dần lên bầu trời**. Bé sẽ đứng dưới mặt đất điều khiển **bệ bắn bong bóng** (ná cao su / pháo nước thân thiện), bắn trúng những quả bong bóng mang **đáp án đúng** (hình ảnh, từ vựng, chữ cái hoặc mảnh cụm từ) để làm vỡ bong bóng, giảm lực nâng và **đưa mascot hạ cánh an toàn xuống mặt đất**.
- **Đối tượng:** Học sinh tiểu học (Lớp 1–5), chia 2 mức độ dễ–vừa.
- **Thời lượng 1 lượt chơi:** Khoảng **4–5 phút** (4 vòng chơi, học & ôn 10–12 từ/cụm từ trong bài).
- **Triết lý thiết kế cho trẻ em:**
  - Thao tác **1 ngón tay** (chạm bắn trực tiếp hoặc kéo-ngắm-thả).
  - **Không có "Game Over" gây nản:** Mascot không bao giờ bị rơi hay mất tích. Nếu bắn nhầm nhiều khiến mascot bay chạm đám mây trên cùng, cô giáo **Cú** sẽ bay lên kéo nhẹ mascot về mốc an toàn và gợi ý lại câu hỏi.

---

## 2. Cơ Chế Gameplay Cốt Lõi (Core Loop)

### 2.1. Vòng lặp vật lý "Kéo lên – Bắn vỡ – Hạ xuống"

```mermaid
flowchart TD
    A["Bắt đầu câu / vòng: Mascot bị chùm bong bóng kéo bay lên"] --> B["Cú ra câu hỏi (Phát âm / Hiện hình / Ô chữ khuyết)"]
    B --> C["Bé ngắm và bắn vào bong bóng mang đáp án"]
    C --> D{"Bắn trúng bong bóng nào?"}
    D -- "Đáp án ĐÚNG" --> E["Bong bóng nổ 'BỤP!' + sao lấp lánh + giọng khen"]
    E --> F["Giảm lực nâng -> Mascot hạ thấp xuống một nấc"]
    F --> G{"Đã vỡ đủ bong bóng yêu cầu?"}
    G -- "Chưa" --> B
    G -- "Rồi" --> H["Mascot đáp đất an toàn + ăn mừng + cộng điểm thưởng giải cứu!"]
    D -- "Đáp án SAI" --> I["Bong bóng nảy đàn hồi 'BOING!' + lắc nhẹ"]
    I --> J["Gió thổi -> Mascot bay nhích lên cao hơn 1 đoạn + mất chuỗi combo"]
    J --> K{"Chạm mốc mây cảnh báo?"}
    K -- "Chưa" --> B
    K -- "Rồi" --> L["Cú bay lên kéo mascot xuống mốc an toàn + làm nổi bật gợi ý"]
    L --> B
```

### 2.2. Hai cơ chế bắn (linh hoạt theo độ tuổi)

| Cơ chế | Đối tượng phù hợp | Cách điều khiển | Cảm giác chơi |
|---|---|---|---|
| **Chạm để bắn (Tap-to-Shoot)** | Mức 1 (Lớp 1–2) | Bé chạm trực tiếp vào quả bong bóng muốn bắn → pháo ở dưới tự xoay nòng và bắn tia nước/bóng nhỏ bay thẳng tới đó. | Dễ làm quen, không bị trượt vì thao tác tay yếu, tập trung hoàn toàn vào nhận diện từ. |
| **Kéo – Ngắm – Thả (Aim & Shoot)** | Mức 2 (Lớp 3–5) | Bé kéo nhẹ trên màn hình để hiện đường ngắm chấm bi (có hỗ trợ hút mục tiêu nhẹ — *aim-assist*), thả tay để bắn. Có thể chuyển sang Tap trong Cài đặt. | Đã tay, giống game bắn bong bóng/ná cao su cổ điển, tăng tính thử thách và hào hứng. |

### 2.3. Các loại hiển thị trên bong bóng

Mỗi quả bong bóng là một khung tròn trong suốt, viền màu nổi bật theo bộ màu iCanKid (`#0058A4`, `#8DC540`, `#FBB315`, `#E13B8E`), chứa được **4 loại nội dung**:
1. **Bong bóng Hình ảnh:** Hình minh họa rõ nét, chỉ hiểu theo 1 nghĩa (ví dụ: quả táo, đèn lồng, con mèo).
2. **Bong bóng Từ vựng:** Chữ tiếng Anh rõ, cỡ lớn (font `Baloo 2 ExtraBold`), ví dụ: `apple`, `lantern`, `lion dance`.
3. **Bong bóng Chữ cái / Ký tự:** Một chữ cái to (VD: `A`, `P`, `L`, `E`) hoặc cụm âm phonics (`sh`, `ch`, `oo`).
4. **Bong bóng Đặc biệt (Power-up xuất hiện ngẫu nhiên khi đúng chuỗi):**
   - **Bong bóng Gió Lặng (Xanh băng):** Làm chậm tốc độ bay lên trong 5 giây.
   - **Bong bóng Sao Vàng:** Bắn trúng được thưởng điểm bonus và hiệu ứng pháo giấy.

---

## 3. Vai Trò Của 5 Mascot iCanKid

Tận dụng nguyên bộ animation Spine & SVG đã có trong dự án (không vẽ lại nhân vật):

| Mascot | Vai trò trong game | Khoảnh khắc nổi bật |
|---|---|---|
| **Cú** *(luôn đội mũ lông vũ)* | **Cô giáo dẫn chuyện & Cứu hộ dự phòng** | Đọc đề bài, hiện bong bóng thoại gợi ý, bay lên kéo bạn xuống khi sắp chạm mây. |
| **Nhím** | **Mascot được cứu ở Vòng 1** | Bị 3 bong bóng nhỏ kéo lên, mắt tròn ngại ngùng; đáp đất sẽ nhảy mừng (`level_up`). |
| **Cáo** | **Xạ thủ mặc định** (và được cứu ở Vòng 2) | Cầm ná/pháo bắn bong bóng dưới đất. Ở Vòng 2, Cáo bị kéo lên và Hà Mã cầm pháo bắn cứu Cáo! |
| **Hà Mã** | **Mascot được cứu ở Vòng 3** (vòng ghép chữ) | Vì Hà Mã nặng nên bị cả chùm 4–6 bong bóng chữ cái kéo lên; bắn đúng từng chữ cái là Hà Mã tụt xuống từng nấc, đáp đất vỗ tay (`vo_tay`). |
| **Khỉ** | **Nhân vật gây rối & Mascot Vòng 4** | Vòng 4 Khỉ nghịch ngợm thổi gió làm bong bóng đung đưa, rồi chính Khỉ bị chùm bong bóng khổng lồ cuốn bay lên (vừa bay vừa cười gãi đầu) để bé giải cứu! |

---

## 4. Kịch Bản Chi Tiết Một Lượt Chơi (4 Vòng – 5 Phút)

Cấu trúc học từ đi từ **Làm quen → Nghe hiểu → Đọc hiểu → Đánh vần → Ôn tập tổng hợp**:

| Giai đoạn | Thời lượng | Bối cảnh & Mascot | Nhiệm vụ trên bong bóng | Kỹ năng luyện |
|---|---|---|---|---|
| **Mở màn & Làm quen** | 0:45 | Bãi cỏ sáng sớm. Cú giới thiệu bài học. | Các bong bóng mẫu bay chậm qua màn hình (mỗi bong bóng có **Hình + Chữ + Giọng đọc**). Bé chạm làm vỡ bong bóng để thu thập từ vào sổ tay. | Nghe – Nhìn – Ghi nhớ mặt chữ |
| **Vòng 1: Giải cứu Nhím** | 1:00 | Bầu trời sáng trong. Nhím bị chùm bong bóng **Hình ảnh** kéo lên. | Cú đọc 1 từ tiếng Anh (có nút loa nghe lại). Trên trời có 3–4 bong bóng mang hình khác nhau. Bé bắn trúng bong bóng có **hình đúng** (8 câu). | **Nghe hiểu** (Audio → Image) |
| **Vòng 2: Giải cứu Cáo** | 1:00 | Bầu trời mây trắng. Cáo bị chùm bong bóng **Từ vựng** kéo lên. | Bảng dưới hiện **Hình ảnh** (hoặc nghĩa tiếng Việt / âm thanh). Trên bong bóng là các **từ tiếng Anh**. Bé bắn trúng bong bóng chứa **từ đúng** (8 câu). | **Đọc hiểu** (Image → Word) |
| **Vòng 3: Giải cứu Hà Mã** | 1:15 | Bầu trời hoàng hôn. Hà Mã bị chùm bong bóng **Chữ cái / Ký tự** kéo lên. | Hiện hình ảnh + ô chữ cần điền (Mức 1: khuyết 1–2 chữ cái, VD `C _ K E`; Mức 2: bắn đủ chữ cái theo đúng thứ tự `C → A → K → E`). Mỗi chữ đúng nổ 1 bong bóng, Hà Mã hạ dần xuống đất (4–5 từ). | **Đánh vần & Ký tự** (Spelling / Phonics) |
| **Vòng 4: Giải cứu Khỉ & Cả Nhóm** | 1:00 | Bầu trời lễ hội, gió thổi nhẹ làm bong bóng đung đưa. | **Trộn kỹ năng + Ghép cụm từ:** xen kẽ bắn Hình, bắn Từ, và bắn từng từ theo thứ tự cho cụm từ (VD: `Happy` → `New` → `Year`). Hoàn thành thì bong bóng cuối nổ pháo hoa, cả 5 mascot reo hò! (8 câu) | **Tổng hợp & Trật tự từ** |

### Phân hóa 2 mức độ

| Thông số | Mức 1 (Lớp 1–2) | Mức 2 (Lớp 3–5) |
|---|---|---|
| Số bong bóng mỗi câu | 2–3 bong bóng | 3–4 bong bóng (vòng chữ cái có thêm 1–2 chữ nhiễu) |
| Tốc độ kéo bay lên | Chậm, đứng yên ngang | Vừa, đung đưa nhẹ theo gió (lắc sin) |
| Cách bắn mặc định | Chạm trực tiếp (Tap-to-Shoot) | Kéo ngắm bắn (Aim & Shoot, có aim-assist) |
| Vòng 3 (Chữ cái) | Điền 1–2 chữ cái thiếu | Bắn ghép trọn từ theo thứ tự |
| Gợi ý khi sai 2 lần | Tự phát lại âm thanh + làm bong bóng đúng phát sáng nhẹ | Chỉ phát lại âm thanh, sai lần 3 mới phát sáng gợi ý |

---

## 5. Điểm Số, Sao & Động Lực Học

- **Điểm câu hỏi:**
  - Bắn trúng lần đầu: `+100 điểm`.
  - Chuỗi đúng liên tiếp (Combo): từ câu 3 trở đi `×1.5`, từ câu 6 trở đi `×2`, từ câu 10 trở đi `×3`.
  - **Thưởng Giải Cứu (Rescue Bonus):** Cứ mỗi mascot hạ cánh an toàn mà không cần Cú cứu hộ, thưởng `+300 điểm`.
- **Xếp hạng Sao (dựa trên tỉ lệ bắn trúng):**
  - 1 sao: ≥ 60% | 2 sao: ≥ 80% | 3 sao: ≥ 95%.
- **Bộ sưu tập & Ôn từ yếu:**
  - Màn kết thúc hiển thị **3–5 từ bé bắn nhầm nhiều nhất** kèm nút loa nghe lại ngay.
  - Lưu lịch sử cục bộ theo từng bé (biệt danh + avatar mascot, không thu thập dữ liệu cá nhân trẻ em).

---

## 6. Thiết Kế Hệ Thống Ngân Hàng Từ Tự Cập Nhật Cho Từng Vòng Chơi

### 6.1. Kiến trúc đồng bộ 3 tầng

```mermaid
flowchart LR
    subgraph Nguon["1. Nguồn biên tập (Giáo viên / Nội dung)"]
        EX["File Excel / Google Sheet mẫu"]
        CMS["Trang quản trị nhẹ / Trình tạo bộ từ"]
    end

    subgraph ChuyenDoi["2. Đóng gói & Kiểm lỗi tự động"]
        VAL["Script kiểm tra (trùng ID, thiếu ảnh/audio, đủ từ từng vòng)"]
        CDN["Kho lưu trữ JSON + Asset (manifest.json + version)"]
    end

    subgraph Game["3. Trong Game (Online + Offline)"]
        SYNC["Bộ kiểm tra cập nhật nền khi mở game"]
        CACHE["Bộ nhớ đệm trên máy (Local Cache / IndexedDB)"]
        DIR["Round Word Director (Chọn từ theo từng vòng + lặp từ sai)"]
    end

    EX --> VAL
    CMS --> VAL
    VAL --> CDN
    CDN -- "Tải ngầm phần mới" --> SYNC
    SYNC --> CACHE
    CACHE --> DIR
```

### 6.2. Cấu trúc dữ liệu Ngân hàng từ theo từng vòng (`pack.json`)

Mở rộng tương thích ngược với định dạng `game/packs/<id>.json` hiện có của *Thuyền Bay*, bổ sung trường `rounds` để **mỗi vòng chơi có thể chỉ định ngân hàng từ riêng hoặc tự động rút từ kho chung**:

```json
{
  "id": "grade2-unit3-animals",
  "version": 4,
  "updated_at": "2026-12-23T10:00:00Z",
  "grade": 2,
  "unit": 3,
  "lesson": 1,
  "title": "Animals",
  "title_vi": "Động vật",
  "word_bank": [
    {
      "id": "cat",
      "text": "cat",
      "vi": "con mèo",
      "image": "https://cdn.../animals/cat.webp",
      "audio": "https://cdn.../animals/cat.mp3",
      "spell": "cat",
      "missing_idx": [1],
      "distractors": ["dog", "duck", "cow"],
      "tags": ["round1", "round2", "round3"]
    },
    {
      "id": "big-elephant",
      "text": "big elephant",
      "vi": "voi to",
      "image": "https://cdn.../animals/big-elephant.webp",
      "audio": "https://cdn.../animals/big-elephant.mp3",
      "spell": "*",
      "tags": ["round4"]
    }
  ],
  "rounds": [
    {
      "round_id": 1,
      "mascot": "hedgehog",
      "mode": "LISTEN_TO_IMAGE",
      "question_count": 8,
      "word_source": "tag:round1",
      "include_weak_words": 2
    },
    {
      "round_id": 2,
      "mascot": "fox",
      "mode": "IMAGE_TO_WORD",
      "question_count": 8,
      "word_source": "tag:round2",
      "include_weak_words": 2
    },
    {
      "round_id": 3,
      "mascot": "hippo",
      "mode": "SPELL_LETTERS",
      "question_count": 4,
      "word_source": "has_spell",
      "include_weak_words": 1
    },
    {
      "round_id": 4,
      "mascot": "monkey",
      "mode": "MIXED_AND_ORDER",
      "question_count": 8,
      "word_source": "all",
      "include_weak_words": 3
    }
  ]
}
```

### 6.3. Ba cách cập nhật ngân hàng từ (từ dễ đến nâng cao)

1. **Cập nhật qua Google Sheet / Excel (Giai đoạn 1):** Đội nội dung điền bảng mẫu gồm `Khối | Unit | Bài | Từ tiếng Anh | Nghĩa | Ảnh | Âm thanh | Dùng cho vòng nào (1,2,3,4) | Đáp án nhiễu`. Công cụ xuất `manifest.json` + `<pack_id>.json` và tự kiểm tra lỗi.
2. **Tự động đồng bộ OTA khi mở game (Giai đoạn 2):** Khi mở game, client kiểm tra `manifest.json`; nếu `version` tăng thì tải ngầm JSON + asset mới vào cache cục bộ (mất mạng vẫn chơi bình thường).
3. **Chế độ "Bộ từ tự tạo" cho Giáo viên / Phụ huynh (Giai đoạn 3):** Nhập nhanh 5–15 từ trên web quản trị, tự tạo giọng đọc và mã phòng 6 ký tự / QR Code.
4. **Tự động cập nhật thông minh theo năng lực bé (Adaptive Loop):** Tự chèn các từ bé hay bắn sai ở lượt trước vào vòng chơi tiếp theo qua trường `include_weak_words`.

---

## 7. Đề Xuất Công Nghệ & Tích Hợp Hệ Sinh Thái iCanKid

| Tiêu chí | Phương án A: Godot 4.7.2 *(Giống Thuyền Bay)* | Phương án B: Web HTML5 (Canvas / PixiJS / Vite) |
|---|---|---|
| **Tái sử dụng code** | Tái sử dụng trực tiếp `core/`, `learning/`, `progress/`, `mascots/`, `tools/packs/` từ *Thuyền Bay*. | Tái sử dụng trực tiếp asset `web-sanh` (WebP mascot, MP3, font Baloo 2), cấu trúc JSON giữ nguyên. |
| **Tốc độ mở trên Web / Mobile** | Cần tải gói WebAssembly (~15–25 MB lần đầu). | Siêu nhẹ (~1–2 MB), mở tức thì trên điện thoại yếu và nhúng mượt trong `web-sanh`. |
| **Xuất App Android/iOS** | Xuất APK/AAB trực tiếp từ Godot (`xuat-android.sh`). | Cần bọc WebView / Capacitor nếu muốn ra APK. |
| **Cập nhật ngân hàng từ Online** | Hỗ trợ tốt qua `HTTPRequest` + lưu cache `user://`. | Hỗ trợ cực kỳ tự nhiên qua `fetch` + `IndexedDB` / Service Worker. |

---

## 8. Kế Hoạch Phát Triển & Các Cổng Duyệt (Roadmap)

| Giai đoạn | Hạng mục công việc | Sản phẩm đầu ra (Deliverable) | Thời lượng dự kiến | Cổng duyệt |
|---|---|---|---|---|
| **GĐ 1: Chốt kịch bản & Kiến trúc** | Hoàn thiện GDD, chọn nền tảng (Godot vs Web), viết `CODE-MAP`, chốt schema `pack.json` hỗ trợ ngân hàng từ theo vòng. | `docs/KICH-BAN-BONG-BONG.md`, `docs/CODE-MAP-BONG-BONG.md`, khung `core/`. | 1–2 ngày | **Cổng 1:** Duyệt kịch bản & công nghệ |
| **GĐ 2: Prototype hình khối (Playable Core)** | Code vật lý bong bóng bay lên – dây nối mascot – ngắm/chạm bắn – vỡ bong bóng hạ mascot; 4 chế độ câu hỏi; bộ nạp ngân hàng từ + tool Excel → JSON. | Bản chơi thử chạy được đủ 4 vòng với hình khối cơ bản & 1 gói từ mẫu (10 từ). | 4–5 ngày | **Cổng 2:** Chơi thử, chốt độ vui, tốc độ bay & cảm giác bắn |
| **GĐ 3: Đồ họa, Mascot & Âm thanh** | Lắp animation 5 mascot iCanKid; vẽ bong bóng 4 màu, nền bầu trời 4 khung giờ, hiệu ứng nổ bọt xà phòng; tạo âm thanh (bụp, boing, reo hò, giọng đọc **Flicker** qua ElevenLabs). | Bộ asset đã duyệt hoàn chỉnh + giọng đọc & SFX cho gói mẫu. | 4–6 ngày | **Cổng 3:** Duyệt mỹ thuật, giao diện & âm thanh mẫu |
| **GĐ 4: Ngân hàng từ tự cập nhật & UI hoàn thiện** | Xây cơ chế tải ngầm `manifest.json` + lưu cache offline; màn hình Chọn Lớp/Unit/Bài, Kết quả & Ôn từ sai, Bảng xếp hạng; tích hợp vào `web-sanh`. | Bản Beta đầy đủ tính năng, cập nhật được từ vựng không cần build lại game. | 3–4 ngày | Test nội bộ & sửa lỗi |
| **GĐ 5: Kiểm thử, Tối ưu & Phát hành** | Kiểm thử tự động; test cảm ứng trên điện thoại nhỏ & tablet; tối ưu dung lượng & FPS; xuất bản Web / APK. | Bản phát hành v1.0 sẵn sàng cho học sinh dùng thử. | 2–3 ngày | **Cổng 4:** Nghiệm thu phát hành |

**Tổng thời gian dự kiến cho bản v1.0 hoàn chỉnh:** Khoảng **2,5 – 3 tuần**.

---

## 9. Rủi Ro & Biện Pháp Phòng Tránh

| Rủi ro | Ảnh hưởng | Cách xử lý ngay từ thiết kế |
|---|---|---|
| **Chữ/hình trên bong bóng quá nhỏ trên điện thoại** | Trẻ lớp 1 nhìn nhầm, bắn sai oan. | Khóa tối đa 4 bong bóng trên màn hình dọc `720×1280`; đường kính tối thiểu `150px`, chữ `Baloo 2 ExtraBold` tương phản cao. |
| **Bong bóng chồng lên nhau gây bắn nhầm** | Khó bấm trúng quả mong muốn. | Áp dụng lực đẩy mềm (*soft separation*) giữa các bong bóng trong cùng chùm để luôn tách nhau rõ ràng. |
| **Mất mạng giữa giờ học ở trường** | Không tải được ngân hàng từ mới. | Thiết kế **Offline-First**: luôn có sẵn gói từ nhúng kèm và cache cục bộ; chỉ đồng bộ ngầm khi có kết nối. |
| **Giáo viên nhập sai định dạng Excel/Sheet** | Game bị lỗi hoặc trống câu hỏi. | Script kiểm tra báo rõ số dòng lỗi trước khi xuất bản; trong game có cơ chế *fallback* bỏ qua mục lỗi thay vì văng app. |
