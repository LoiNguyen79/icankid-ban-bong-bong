Vẽ 8 hình cho trẻ 6–11 tuổi, phong cách và kiểu nhân vật như ảnh đính kèm. Cùng một bé gái áo tím ở các hình có bé gái, cùng một bé trai áo xanh lá ở các hình có bé trai.

1. IM19.png: bé gái nhảy múa, thấy cả người, một gối nhấc cao, hai tay dang rộng, không micro
2. IM20.png: bé gái vỗ tay, hai bàn tay chạm nhau trước ngực, vài nét rung nhỏ
3. IM48.png: bé gái đứng yên vẫy một tay, miệng khép
4. IM41.png: bé gái đang thổi một quả bóng đỏ, má phồng, môi chạm miệng bóng
5. IM42.png: bé gái cầm dây một quả bóng đỏ đã thổi, bóng ở xa mặt
6. IM43.png: bé trai đang thổi một quả bóng đỏ, cùng bố cục với IM41
7. IM44.png: bé trai cầm dây một quả bóng đỏ đã thổi, cùng bố cục với IM42
8. IM61.png: bé gái đưa máy ảnh lên mắt chụp ảnh, ống kính hướng ra trước

Vẽ bằng vector SVG trong Node.js, xuất PNG bằng sharp, như design/src/tu-mau-2/ve.cjs và design/src/tu-mau/ve.cjs. Dùng lại hàm nhân vật, mũ, bóng bay, pháo hoa trong hai file đó khi hợp. Không dùng công cụ tạo ảnh.
Mỗi hình một file PNG 1024x1024, nền trong suốt, viền sạch, chi tiết chính nằm trong 80% giữa khung, nhìn rõ khi thu nhỏ còn 90 px. Mỗi bàn tay đủ 5 ngón. Không có chữ, số hay vật nào ngoài những gì ghi ở trên.
Thêm sheet.png: tất cả hình xếp lưới trên nền #FFF5DC.
Mã vẽ: design/src/v5-hanh-dong/ve.cjs. Hình: design/out/v5-hanh-dong/
