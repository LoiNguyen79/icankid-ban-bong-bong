"""Tạo file Excel mẫu cho Bong Bóng Giải Cứu (có cột Vòng chơi & Đáp án nhiễu)."""
from pathlib import Path
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill

wb = Workbook()
ws = wb.active
ws.title = "Từ vựng"

headers = [
    "Khối", "Unit", "Bài", "Tên bài (Anh)", "Tên bài (Việt)",
    "Từ/cụm từ", "Nghĩa tiếng Việt", "Hình ảnh (link https / đường dẫn file .png / tên sẵn)",
    "Từ để ghép chữ", "Vòng chơi", "Đáp án nhiễu",
]
ws.append(headers)
for c in range(1, len(headers) + 1):
    cell = ws.cell(1, c)
    cell.font = Font(bold=True, color="FFFFFF")
    cell.fill = PatternFill("solid", fgColor="0058A4")

sample_rows = [
    [1, 1, 1, "New Year Festival", "Lễ hội Năm mới", "gift", "món quà", "gift", "gift", "1,2,3,4", "cake, party"],
    [1, 1, 1, "New Year Festival", "Lễ hội Năm mới", "cake", "bánh kem", "cake", "cake", "1,2,3,4", "gift, party"],
    [1, 1, 1, "New Year Festival", "Lễ hội Năm mới", "party", "bữa tiệc", "party", "party", "1,2,3,4", "family, gift"],
    [1, 1, 1, "New Year Festival", "Lễ hội Năm mới", "family", "gia đình", "family", "family", "1,2,3,4", "party, lantern"],
    [1, 1, 1, "New Year Festival", "Lễ hội Năm mới", "lantern", "đèn lồng", "lantern", "", "1,2,4", "fireworks, gift"],
    [1, 1, 1, "New Year Festival", "Lễ hội Năm mới", "fireworks", "pháo hoa", "fireworks", "", "1,2,4", "lantern, party"],
    [1, 1, 1, "New Year Festival", "Lễ hội Năm mới", "lion dance", "múa lân", "lion-dance", "lion", "1,2,3,4", "lucky money"],
    [1, 1, 1, "New Year Festival", "Lễ hội Năm mới", "lucky money", "lì xì", "lucky-money", "lucky", "1,2,3,4", "lion dance"],
    [1, 1, 1, "New Year Festival", "Lễ hội Năm mới", "peach blossom", "hoa đào", "peach-blossom", "peach", "1,2,3,4", "lantern"],
    [1, 1, 1, "New Year Festival", "Lễ hội Năm mới", "Happy New Year", "Chúc mừng năm mới", "happy-new-year", "*", "1,2,4", ""],
]
for r in sample_rows:
    ws.append(r)

out = Path(__file__).resolve().parent / "mau-tu-vung-bong-bong.xlsx"
wb.save(out)
print("Saved:", out)
