"""Tạo file Excel mẫu cho giáo viên: python make_template.py [đường dẫn ra]"""
import sys
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill

HEADERS = ["Khối", "Unit", "Bài", "Tên bài (Anh)", "Tên bài (Việt)",
           "Từ/cụm từ", "Nghĩa tiếng Việt", "Từ để ghép chữ (có thể để trống)"]
WIDTHS = [8, 8, 8, 24, 24, 26, 28, 30]
EXAMPLE = [("Hello", "Xin chào"), ("Goodbye", "Tạm biệt"), ("Good morning", "Chào buổi sáng"),
           ("teacher", "giáo viên"), ("student", "học sinh"), ("book", "quyển sách"),
           ("pencil", "bút chì"), ("school bag", "cặp sách"), ("How are you?", "Bạn khỏe không?"),
           ("I am fine, thank you", "Tôi khỏe, cảm ơn bạn")]
GUIDE = [
    "HƯỚNG DẪN NHẬP TỪ VỰNG",
    "",
    "1. Mỗi dòng ở sheet \"Từ vựng\" là một từ hoặc cụm từ.",
    "2. Các dòng cùng Khối, Unit, Bài sẽ thành một bài học. Ghi đủ 8 cột trên mọi dòng của bài (Tên bài lặp lại cũng được).",
    "3. Mỗi bài cần ít nhất 10 từ. Bài nhiều hơn 10 từ sẽ tự chia thành nhiều gói, mỗi gói 10 từ.",
    "4. Không ghi trùng một từ trong cùng một bài.",
    "5. Cột \"Từ để ghép chữ\": có thể để trống, máy sẽ tự chọn. Nếu điền, phải là một từ có trong cụm,",
    "   dài 3 đến 6 chữ cái a-z (ví dụ cụm \"school bag\" điền \"school\"); hoặc điền dấu * để ghép cả cụm.",
    "6. Khối, Unit, Bài là số nguyên (ví dụ 3, 1, 2).",
    "7. Xóa các dòng ví dụ trước khi nhập bài của bạn.",
    "",
    "Chạy chuyển đổi: python excel_to_packs.py <file.xlsx> <thư mục ra>",
]


def build(path):
    wb = Workbook()
    ws = wb.active
    ws.title = "Từ vựng"
    ws.append(HEADERS)
    for i, (en, vi) in enumerate(EXAMPLE):
        ws.append([3, 1, 1, "Greetings", "Chào hỏi", en, vi, "school" if en == "school bag" else None])
    for col, w in enumerate(WIDTHS):
        ws.column_dimensions[chr(65 + col)].width = w
    for c in ws[1]:
        c.font = Font(bold=True, color="FFFFFF")
        c.fill = PatternFill("solid", fgColor="2F75B5")
        c.alignment = Alignment(wrap_text=True, vertical="center", horizontal="center")
    ws.row_dimensions[1].height = 36
    ws.freeze_panes = "A2"
    g = wb.create_sheet("Hướng dẫn")
    g.column_dimensions["A"].width = 110
    for line in GUIDE:
        g.append([line])
    g["A1"].font = Font(bold=True, size=14)
    wb.move_sheet("Hướng dẫn", offset=-1)
    wb.active = 1
    wb.save(path)


if __name__ == "__main__":
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name("mau-tu-vung.xlsx")
    build(out)
    print(f"Đã tạo {out}")
