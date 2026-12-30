Vẽ 5 hình cho trẻ 6–11 tuổi, phong cách và kiểu nhân vật như ảnh đính kèm.

1. IM09.png: ba bạn nhỏ cười vui quanh bàn đồ ăn nhẹ, phía trên có dây cờ tam giác; không có mũ, đồng hồ, bánh kem, kèn, giấy vụn
2. IM84.png: ba thành viên đội diễu hành mặc đồng phục đi thành hàng trên phố, một người cầm cờ, hai người đánh trống, chân nhấc đều
3. IM85.png: một bạn nhỏ nhắm mắt, hai tay chắp trước một ngọn nến sáng, cười nhẹ, không có đồ ăn
4. IM86.png: một bạn nhỏ hào hứng khum hai tay quanh miệng đang mở để cổ vũ, có nét âm thanh cong, phía xa có một người đang chạy đua
5. IM87.png: ba bạn nhỏ cùng ăn mừng, giơ cao tay, cười tươi, phía sau có bảng to ghi đúng số 2027, không có máy ảnh

Vẽ bằng vector SVG trong Node.js, xuất PNG bằng sharp, như design/src/tu-mau-2/ve.cjs và design/src/tu-mau/ve.cjs. Dùng lại hàm nhân vật, mũ, bóng bay, pháo hoa trong hai file đó khi hợp. Không dùng công cụ tạo ảnh.
Mỗi hình một file PNG 1024x1024, nền trong suốt, viền sạch, chi tiết chính nằm trong 80% giữa khung, nhìn rõ khi thu nhỏ còn 90 px. Mỗi bàn tay đủ 5 ngón. Không có chữ, số hay vật nào ngoài những gì ghi ở trên.
Thêm sheet.png: tất cả hình xếp lưới trên nền #FFF5DC.
Mã vẽ: design/src/v5-canh/ve.cjs. Hình: design/out/v5-canh/
