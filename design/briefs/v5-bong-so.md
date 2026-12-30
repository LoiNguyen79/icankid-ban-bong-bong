Vẽ 29 hình minh họa từ vựng cho trẻ 6–11 tuổi, phong cách như ảnh đính kèm. Vật cùng loại dùng chung một hình vẽ.

Bóng bay đỏ và xanh dương, dây ngắn, các bóng to, không che nhau:
1. IM30.png: đúng 2 bóng đỏ
2. IM31.png: đúng 3 bóng đỏ
3. IM59.png: 3 bóng, hàng trên 2 đỏ, hàng dưới 1 xanh
4. IM72.png: 3 bóng, hàng trên 2 xanh, hàng dưới 1 đỏ
5. IM46.png: 4 bóng xanh xếp 2x2
6. IM56.png: 4 bóng 2x2, hàng trên đỏ đỏ, hàng dưới đỏ xanh
7. IM57.png: 4 bóng 2x2, hàng trên xanh xanh, hàng dưới đỏ xanh
8. IM58.png: 4 bóng 2x2, hàng trên đỏ đỏ, hàng dưới xanh xanh
9. IM75.png: 5 bóng, hàng trên xanh đỏ xanh, hàng dưới xanh xanh

Màn hình điện tử ngang màu xanh navy bo góc, chữ số trắng thật to, có mũi tên giữa các số:
10. IM11.png: 3 → 2 → 1
11. IM51.png: 1 → 2 → 3
12. IM49.png: 5 → 4 → 3
13. IM50.png: 4 → 3 → 2
14. IM73.png: 4 → 2 → 3
15. IM74.png: 3 → 4 → 2
16. IM76.png: 3 → 1 → 2
17. IM77.png: 2 → 3 → 1

Đồng hồ tròn có kim, viền xanh dương, 12 vạch, không có số, kim giờ ngắn và dày, kim phút dài:
18. IM02.png: đúng 3 giờ, không có nền trời
19. IM15.png: đúng 12 giờ, hai kim chỉ thẳng lên, nền trời đêm có trăng khuyết to
20. IM34.png: đúng 12 giờ, hai kim chỉ thẳng lên, nền trời sáng có mặt trời to
21. IM35.png: đúng 9 giờ, nền trời đêm có trăng khuyết to
22. IM36.png: đúng 6 giờ, nền trời đêm có trăng khuyết to

Đồng hồ điện tử để bàn, mặt tối, chữ sáng thật to:
23. IM62.png: 11:55 PM
24. IM63.png: 12:05 AM
25. IM68.png: 12:00 AM
26. IM69.png: 11:05 PM

Băng rôn, thiệp, dây giấy:
27. IM17.png: một băng rôn vải rộng buộc hai đầu, ghi đúng số 2027 màu trắng
28. IM60.png: phong bì mở, thiệp mời ló ra ghi đúng chữ YOU'RE INVITED thật to và một mũ tiệc nhỏ
29. IM81.png: một dải giấy xanh lá dài, hẹp, xoắn lò xo buông xuống, không nơ, không mảnh vụn

Vẽ bằng vector SVG trong Node.js, xuất PNG bằng sharp, như design/src/tu-mau-2/ve.cjs và design/src/tu-mau/ve.cjs. Dùng lại hàm nhân vật, mũ, bóng bay, pháo hoa trong hai file đó khi hợp. Không dùng công cụ tạo ảnh.
Mỗi hình một file PNG 1024x1024, nền trong suốt, viền sạch, chi tiết chính nằm trong 80% giữa khung, nhìn rõ khi thu nhỏ còn 90 px. Mỗi bàn tay đủ 5 ngón. Không có chữ, số hay vật nào ngoài những gì ghi ở trên.
Thêm sheet.png: tất cả hình xếp lưới trên nền #FFF5DC.
Mã vẽ: design/src/v5-bong-so/ve.cjs. Hình: design/out/v5-bong-so/
