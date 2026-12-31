"""Dựng file Excel bộ từ (được bo_tu.py gọi)."""
import io, json
from openpyxl import Workbook
from openpyxl.drawing.image import Image as Anh
from openpyxl.formatting.rule import FormulaRule
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter as L
from openpyxl.worksheet.datavalidation import DataValidation
from PIL import Image
XANH, NHAT, XAM = '0058A4', 'FFF7E0', 'EEF2F6'
chu = lambda **k: Font(name='Calibri', size=k.pop('size', 11), **k)
vien = Border(bottom=Side(style='thin', color='D5DCE4'))


def dau(ws, ten, ghi_chu, cot, rong, rows, nhap):
    ws['A1'], ws['A2'] = ten, ghi_chu
    ws['A1'].font = chu(size=15, bold=True, color=XANH); ws['A2'].font = chu(color='5A6675')
    for i, (c, r) in enumerate(zip(cot, rong), 1):
        x = ws.cell(4, i, c); x.font = chu(bold=True, color='FFFFFF'); x.fill = PatternFill('solid', fgColor=XANH)
        x.alignment = Alignment(vertical='center', wrap_text=True); ws.column_dimensions[L(i)].width = r
    ws.row_dimensions[4].height = 34; ws.freeze_panes = 'A5'; ws.sheet_view.showGridLines = False
    for n, r in enumerate(rows, 5):
        for i, v in enumerate(r, 1):
            x = ws.cell(n, i, v); x.font = chu(); x.border = vien; x.alignment = Alignment(vertical='center', wrap_text=True)
    ws.auto_filter.ref = f'A4:{L(len(cot))}{4 + len(rows) + nhap}'
    for n in range(5 + len(rows), 5 + len(rows) + nhap):
        for i in range(1, len(cot) + 1):
            x = ws.cell(n, i); x.fill = PatternFill('solid', fgColor=NHAT); x.border = vien; x.font = chu(); x.alignment = Alignment(vertical='center', wrap_text=True)
    return 4 + len(rows) + nhap


def chon(ws, vung, ds, tb):
    d = DataValidation(type='list', formula1=ds if ds.startswith('=') else f'"{ds}"', allow_blank=True, showErrorMessage=True, errorTitle='Chưa đúng', error=tb); ws.add_data_validation(d); d.add(vung)


def tao(B):
    kho = json.loads(B.KHO.read_text(encoding='utf-8')); G = B.GAME / 'packs'
    nap = lambda i: json.loads((G / f'{i}.json').read_text(encoding='utf-8'))
    v5 = [nap(f'hello-2027-l{l}-{t}') for l in (1, 2) for t in (1, 2)]; cu = [nap('demo-new-year'), nap('demo-school-fun')]
    nguoc = {v: k for k, v in B.DANG.items()}; bai, tu, cau = [], [], []
    for p in v5:
        bo = 'New Year Party' if p['level'] == 1 else 'Lets Celebrate'
        bai.append([p['id'], 'Lớp 1–2' if p['level'] == 1 else 'Lớp 3–5', p['title_vi'], bo, p['level'] + 2, 'Có'])
        if p['turn'] == 1: tu += [[bo, i['text'], i['vi'], i['image']] for i in p['items']]
        for q in p['questions']:
            r = [p['id'], q['id'], q['round'], nguoc[q['kind']], q['prompt']['text'], q['image']]; m = q['model']['text']
            if q['kind'] == 'SPELL_LETTERS':
                r += ['', '', '', '', q['word'], m, ' '.join('_' if i in q['blanks'] else c for i, c in enumerate(q['word'])), ' | '.join(' '.join(s['choices']) for s in q['steps'])]
            else:
                s = q['steps'][0]; r += (s['choices'] + ['', ''])[:4] + ['ABCD'[s['answer']], m, '', '']
            cau.append(r)
    for p, ma, lop, ten, bo in ((cu[0], 'nam-moi-cu', 'Lớp 1', 'Năm mới (bài cũ)', 'Nam moi cu'), (cu[1], 'lop-hoc-vui-ve', 'Lớp 2', 'Lớp học vui vẻ (thiếu hình)', 'Lop hoc vui ve')):
        items = p.get('items') or p['word_bank']; bai.append([ma, lop, ten, bo, 3, 'Không'])
        tu += [[bo, i['text'], i['vi'], i['id'] if i['id'] in kho['hinh'] else ''] for i in items]
    wb = Workbook(); hd = wb.active; hd.title = 'Hướng dẫn'
    ws1, ws2, ws3, ws4 = (wb.create_sheet(t) for t in ('Bài học', 'Từ vựng', 'Câu hỏi', 'Kho hình'))
    c1 = dau(ws1, 'Bài học', 'Mỗi dòng là một bài trong "Chọn bài học". Thêm bài mới ở các dòng nền vàng.', B.C_BAI, [24, 12, 34, 20, 10, 14, 9, 16], bai, 30)
    c2 = dau(ws2, 'Từ vựng', 'Mỗi bộ cần ít nhất 6 từ. Để trống cột Hình nếu từ đã có trong kho; hình mới thì bỏ file vào thư mục hinh rồi ghi tên file.', B.C_TU, [20, 24, 32, 24], tu, 300)
    c3 = dau(ws3, 'Câu hỏi', 'Không bắt buộc. Bài không có dòng nào ở đây thì game tự soạn 28 câu từ bộ từ. Cột Hình đề và A–D của dạng "Nghe chọn hình" ghi mã hình.', B.C_CAU, [18, 12, 8, 20, 38, 11, 14, 14, 14, 14, 11, 34, 20, 50], cau, 300)
    for n in range(5, c1 + 1):
        ws1.cell(n, 7, f'=IF(D{n}="","",COUNTIF(\'Từ vựng\'!$A$5:$A${c2},D{n}))'); ws1.cell(n, 8, f'=IF(A{n}="","",IF(COUNTIF(\'Câu hỏi\'!$A$5:$A${c3},A{n})=0,"Tự soạn",COUNTIF(\'Câu hỏi\'!$A$5:$A${c3},A{n})&" câu"))')
        for k in (7, 8): ws1.cell(n, k).fill = PatternFill('solid', fgColor=XAM); ws1.cell(n, k).font = chu(color='5A6675')
        for k in (5, 6, 7): ws1.cell(n, k).alignment = Alignment(horizontal='center', vertical='center')
    ws1.conditional_formatting.add(f'G5:G{c1}', FormulaRule(formula=['AND(ISNUMBER($G5),$G5<6)'], font=Font(color='C00000', bold=True), fill=PatternFill('solid', bgColor='FBE3E3')))
    chon(ws1, f'E5:E{c1}', '3,4', 'Chọn 3 (dễ) hoặc 4 (khó).'); chon(ws1, f'F5:F{c1}', 'Có,Không', 'Chọn Có hoặc Không.')
    chon(ws2, f'A5:A{c2}', f"='Bài học'!$D$5:$D${c1}", 'Tên bộ từ phải có ở cột Bộ từ của sheet Bài học.')
    chon(ws3, f'A5:A{c3}', f"='Bài học'!$A$5:$A${c1}", 'Mã bài phải có ở sheet Bài học.'); chon(ws3, f'C5:C{c3}', '1,2,3,4', 'Vòng 1 đến 4.'); chon(ws3, f'D5:D{c3}', ','.join(B.DANG), 'Chọn một trong ba dạng.')
    ds = list(kho['hinh'].items())
    dau(ws4, 'Kho hình', 'Hình có sẵn trong game. Dùng mã ở cột A cho cột Hình.', ['Mã hình', 'Nội dung', 'Hình'], [18, 44, 13], [[m, t] for m, t in ds], 0)
    for n, (m, _) in enumerate(ds, 5):
        im = Image.open(G / 'images' / f'{m}.png').convert('RGBA'); im.thumbnail((112, 112), Image.LANCZOS); b = io.BytesIO(); im.save(b, 'PNG', optimize=True); b.seek(0)
        a = Anh(b); a.width, a.height = im.width // 2, im.height // 2; ws4.add_image(a, f'C{n}'); ws4.row_dimensions[n].height = 46
    hd.sheet_view.showGridLines = False; hd.column_dimensions['A'].width = 5; hd.column_dimensions['B'].width = 105
    dong = [('T', 'Bộ từ game Bắn Bong Bóng'), ('', 'File này chứa toàn bộ bài học đang có trong game. Sửa ở đây rồi chạy CAP-NHAT-TU-VUNG.bat.'), None,
            ('H', 'Thêm bộ từ cho lớp mới'),
            (1, 'Sheet "Bài học": thêm một dòng. Mã bài viết không dấu, ví dụ lop6-dong-vat. Đặt tên Bộ từ tùy ý, ví dụ Dong vat 6.'),
            (2, 'Sheet "Từ vựng": thêm từ 6 từ trở lên, cột Bộ từ chọn đúng tên vừa đặt. Nên có 12–16 từ để câu hỏi ít lặp.'),
            (3, 'Hình: từ đã có trong "Kho hình" thì để trống. Từ mới thì bỏ file PNG/JPG vào thư mục hinh (cạnh file Excel này) và ghi tên file vào cột Hình.'),
            (4, 'Lưu, đóng Excel, chạy CAP-NHAT-TU-VUNG.bat ở thư mục dự án. Nếu có lỗi, cửa sổ sẽ báo rõ sheet và dòng cần sửa; game giữ nguyên bản cũ.'),
            (5, 'Chạy CHOI-WEB-BONG-BONG.bat để chơi thử. Trang trên mạng chỉ đổi sau khi đăng lại.'), None,
            ('H', 'Sửa bài đang có'),
            ('•', 'Đổi nghĩa, thêm từ hoặc đổi hình: sửa ở "Từ vựng". Hai lượt cùng lớp dùng chung một bộ từ.'),
            ('•', 'Sửa câu hỏi, đáp án, bóng nhiễu của 4 bài Hello 2027: sửa ở "Câu hỏi". Từ mới thêm vào bộ từ chỉ hiện ở phần Làm quen cho tới khi có câu hỏi cho từ đó.'),
            ('•', 'Tạm ẩn một bài: chọn Không ở cột "Hiện trong game".'), None,
            ('H', 'Cần biết'),
            ('•', 'Số bóng: 3 cho lớp nhỏ (ghép 2 chữ cái còn thiếu), 4 cho lớp lớn (ghép cả từ).'),
            ('•', 'Vòng 3 chỉ dùng từ đơn viết thường dài 3–8 chữ cái; nên có ít nhất 4 từ như vậy trong mỗi bộ.'),
            ('•', 'Từ mới chưa có bản thu sẽ được trình duyệt đọc bằng giọng máy.'),
            ('•', 'Ghép chữ: cột "Ô chữ" ghi dạng _ _ s k; cột "Chữ từng bước" ghi m n w | o a i, mỗi nhóm là các bóng của một ô trống.')]
    for n, d in enumerate(dong, 1):
        if not d: continue
        k, t = d; x = hd.cell(n, 1 if k in ('T', 'H') else 2, t); x.font = chu(size=18 if k == 'T' else 13 if k == 'H' else 11, bold=k in ('T', 'H'), color=XANH if k in ('T', 'H') else '222B36')
        if k not in ('T', 'H'):
            x.alignment = Alignment(wrap_text=True, vertical='top'); hd.row_dimensions[n].height = 32 if len(t) > 108 else 17
            y = hd.cell(n, 1, k or None); y.alignment = Alignment(horizontal='center', vertical='top'); y.font = chu(bold=True, color=XANH)
    for ws, mau in zip(wb, ('5A6675', XANH, '8DC540', 'FBB315', '5A6675')): ws.sheet_properties.tabColor = mau
    wb.active = 0; wb.save(B.XLSX)
