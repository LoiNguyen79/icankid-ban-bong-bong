Vẽ 24 hình minh họa từ vựng cho trẻ 6–11 tuổi, phong cách như ảnh đính kèm. Vật cùng loại dùng chung một hình vẽ, chỉ đổi màu, số lượng, vị trí.

1. IM04.png: một trống xanh dương và hai dùi trống
2. IM25.png: như IM04, trống màu đỏ
3. IM07.png: một bóng bay đỏ, dây ngắn
4. IM26.png: một bóng bay xanh dương, dây ngắn
5. IM08.png: một mũ tiệc hình nón sọc xanh dương, có cục bông trên đỉnh
6. IM27.png: như IM08, màu đỏ
7. IM32.png: đúng hai mũ IM08 đứng cạnh nhau
8. IM12.png: một cặp nốt nhạc nối nhau và một nốt móc đơn riêng, màu tím
9. IM16.png: một dải ruy băng lụa đỏ thắt nơ, hai đuôi dài, không có hộp
10. IM78.png: một mặt nạ dạ hội che mắt màu vàng, hai lỗ mắt to, không lông vũ, không que cầm
11. IM88.png: như IM78, màu xanh dương
12. IM92.png: đúng hai mặt nạ vàng cạnh nhau
13. IM79.png: một lá cờ đỏ trơn hình chữ nhật bay trên cán ngắn, không biểu tượng
14. IM89.png: như IM79, màu xanh dương
15. IM90.png: đúng hai lá cờ đỏ trên hai cán riêng
16. IM91.png: đúng ba lá cờ đỏ trên ba cán riêng
17. IM93.png: mặt nạ vàng bên trái, cờ đỏ bên phải
18. IM94.png: như IM93, mặt nạ xanh dương, cờ đỏ
19. IM95.png: như IM93, mặt nạ vàng, cờ xanh dương
20. IM96.png: như IM93, mặt nạ xanh dương, cờ xanh dương
21. IM80.png: một kèn giấy tiệc hình nón xanh dương, có đầu thổi và miệng loe rộng, không van, không cục bông
22. IM97.png: như IM80, màu đỏ
23. IM22.png: một máy ảnh nhỏ, ống kính tròn to
24. IM13.png: lịch để bàn có hai vòng gáy, ghi đúng chữ JAN và số 1 thật to

Vẽ bằng vector SVG trong Node.js, xuất PNG bằng sharp, như design/src/tu-mau-2/ve.cjs và design/src/tu-mau/ve.cjs. Dùng lại hàm nhân vật, mũ, bóng bay, pháo hoa trong hai file đó khi hợp. Không dùng công cụ tạo ảnh.
Mỗi hình một file PNG 1024x1024, nền trong suốt, viền sạch, chi tiết chính nằm trong 80% giữa khung, nhìn rõ khi thu nhỏ còn 90 px. Mỗi bàn tay đủ 5 ngón. Không có chữ, số hay vật nào ngoài những gì ghi ở trên.
Thêm sheet.png: tất cả hình xếp lưới trên nền #FFF5DC.
Mã vẽ: design/src/v5-do-vat-l1/ve.cjs. Hình: design/out/v5-do-vat-l1/
