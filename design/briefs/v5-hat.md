Vẽ 6 hình cho trẻ 6–11 tuổi, phong cách và kiểu nhân vật như ảnh đính kèm. Cùng một bé gái, cùng một bé trai, cùng cỡ người và khung hình. Áo một màu trơn.

1. IM52.png: bé gái áo đỏ hát vào micro cầm tay, miệng mở, hai chân khép
2. IM53.png: giống hệt IM52, chỉ đổi áo thành xanh dương
3. IM54.png: bé gái áo đỏ vỗ tay, hai bàn tay chạm nhau, không micro
4. IM55.png: bé trai áo đỏ hát vào micro cầm tay, miệng mở, hai chân khép
5. IM70.png: giống hệt IM55, chỉ đổi áo thành xanh dương
6. IM71.png: bé trai áo đỏ vỗ tay, hai bàn tay chạm nhau, không micro

Vẽ bằng vector SVG trong Node.js, xuất PNG bằng sharp, như design/src/tu-mau-2/ve.cjs và design/src/tu-mau/ve.cjs. Dùng lại hàm nhân vật, mũ, bóng bay, pháo hoa trong hai file đó khi hợp. Không dùng công cụ tạo ảnh.
Mỗi hình một file PNG 1024x1024, nền trong suốt, viền sạch, chi tiết chính nằm trong 80% giữa khung, nhìn rõ khi thu nhỏ còn 90 px. Mỗi bàn tay đủ 5 ngón. Không có chữ, số hay vật nào ngoài những gì ghi ở trên.
Thêm sheet.png: tất cả hình xếp lưới trên nền #FFF5DC.
Mã vẽ: design/src/v5-hat/ve.cjs. Hình: design/out/v5-hat/
