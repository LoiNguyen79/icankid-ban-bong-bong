Vẽ 9 hình cho trẻ 6–11 tuổi, phong cách như ảnh đính kèm.

Bốn hình dùng chung một mũ tiệc hình nón sọc xanh dương có cục bông và một hộp màu cam, cùng góc nhìn, cùng cỡ hộp, chỉ đổi vị trí mũ:
1. IM37.png: mũ đứng trên nắp hộp đóng kín
2. IM38.png: mũ ở trong hộp mở nắp, nửa dưới của mũ bị thành trước của hộp che
3. IM39.png: mũ đứng bên phải hộp đóng kín, cách hộp một khoảng rõ
4. IM40.png: mũ ở phía sau hộp đóng kín, nhô lên phía trên bên trái, một phần bị hộp che

Năm hình riêng:
5. IM10.png: pháo hoa nhiều màu nổ tỏa tròn, vệt sáng dài, trên mảng trời đêm xanh navy hình tròn
6. IM14.png: nhiều mảnh giấy màu hình chữ nhật nhỏ đang rơi, không dây giấy, không tia sáng
7. IM18.png: kèn trumpet vàng có ba van, ống cuộn, miệng loe
8. IM82.png: một que pháo sáng cầm tay mảnh đặt chéo, đầu que tóe chùm tia sáng nhỏ, trên mảng nền xanh navy hình tròn, không có tay người
9. IM83.png: mảng tường treo quạt giấy tròn, dây hoa giấy và dây đèn, không có người, cờ, đồng hồ

Vẽ bằng vector SVG trong Node.js, xuất PNG bằng sharp, như design/src/tu-mau-2/ve.cjs và design/src/tu-mau/ve.cjs. Dùng lại hàm nhân vật, mũ, bóng bay, pháo hoa trong hai file đó khi hợp. Không dùng công cụ tạo ảnh.
Mỗi hình một file PNG 1024x1024, nền trong suốt, viền sạch, chi tiết chính nằm trong 80% giữa khung, nhìn rõ khi thu nhỏ còn 90 px. Mỗi bàn tay đủ 5 ngón. Không có chữ, số hay vật nào ngoài những gì ghi ở trên.
Thêm sheet.png: tất cả hình xếp lưới trên nền #FFF5DC.
Mã vẽ: design/src/v5-hop/ve.cjs. Hình: design/out/v5-hop/
