"""Bộ từ Bắn Bong Bóng trong một file Excel.
  bo_tu.py tao   : tạo bo-tu-bong-bong/bo-tu-ban-bong-bong.xlsx từ các bài đang có trong game (không ghi đè file đã có)
  bo_tu.py doc   : đọc Excel, kiểm tra, ghi web-bong-bong/ngan-hang-tu.json và web-bong-bong/images/
Bài có dòng trong sheet "Câu hỏi" thì dùng đúng các câu đó; bài không có thì tự soạn 4 vòng như V5 từ sheet "Từ vựng"."""
import io, json, random, re, sys, unicodedata
from pathlib import Path
from openpyxl import Workbook, load_workbook
GOC = Path(__file__).resolve().parents[2]
GAME, WEB, THU = GOC / 'game-bong-bong', GOC / 'web-bong-bong', GOC / 'bo-tu-bong-bong'
XLSX, KHO = THU / 'bo-tu-ban-bong-bong.xlsx', Path(__file__).with_name('kho.json')
DANG = {'Nghe chọn hình': 'LISTEN_IMAGE', 'Nhìn hình chọn chữ': 'IMAGE_WORD', 'Ghép chữ': 'SPELL_LETTERS'}
C_BAI = ['Mã bài', 'Lớp', 'Tên bài', 'Bộ từ', 'Số bóng', 'Hiện trong game', 'Số từ', 'Câu hỏi']
C_TU = ['Bộ từ', 'Từ tiếng Anh', 'Nghĩa tiếng Việt', 'Hình']
C_CAU = ['Mã bài', 'Mã câu', 'Vòng', 'Dạng', 'Câu hỏi', 'Hình đề', 'A', 'B', 'C', 'D', 'Đáp án', 'Câu đọc lại', 'Ô chữ', 'Chữ từng bước']
VONG = [(1, 'hedgehog', 'LISTEN_IMAGE', 'Vòng 1: Giải cứu Nhím', 'Nghe và bắn bong bóng có hình đúng!'),
        (2, 'fox', 'IMAGE_WORD', 'Vòng 2: Giải cứu Cáo', 'Nhìn hình và bắn bong bóng có chữ đúng!'),
        (3, 'hippo', 'SPELL_LETTERS', 'Vòng 3: Giải cứu Hà Mã', 'Bắn chữ cái còn thiếu để ghép từ!'),
        (4, 'monkey', 'MIXED_ORDER', 'Vòng 4: Giải cứu Khỉ', 'Lúc nghe chọn hình, lúc nhìn hình chọn chữ!')]
MIN_TU = 6


def slug(t):
    t = unicodedata.normalize('NFKD', t.replace('đ', 'd').replace('Đ', 'D'))
    return re.sub(r'[^a-z0-9]+', '-', ''.join(c for c in t if not unicodedata.combining(c)).lower()).strip('-')


def o(v):
    if isinstance(v, float) and v.is_integer(): v = int(v)
    return '' if v is None else re.sub(r'\s+', ' ', str(v)).strip()


khoa = lambda t: re.sub(r'[^a-z0-9 ]', '', t.lower().replace('’', "'")).strip()
cau_mau = lambda t: t[:1].upper() + t[1:] + ('' if t[-1:] in '.!?' else '.')


class Loi(list):
    def them(self, sheet, dong, y): self.append(f'Sheet "{sheet}", dòng {dong}: {y}')


def bang(wb, ten, cot, loi):
    if ten not in wb.sheetnames:
        loi.append(f'Thiếu sheet "{ten}".'); return []
    rows = list(wb[ten].iter_rows(values_only=True))
    dau = next((i for i, r in enumerate(rows) if o(r[0]) == cot[0]), None)
    if dau is None:
        loi.append(f'Sheet "{ten}": không thấy hàng tiêu đề bắt đầu bằng "{cot[0]}".'); return []
    head = [o(x) for x in rows[dau]]
    thieu = [c for c in cot if c not in head]
    if thieu:
        loi.append(f'Sheet "{ten}": thiếu cột {", ".join(thieu)}.'); return []
    vt = {c: head.index(c) for c in cot}
    return [(n, {c: o(r[i]) for c, i in vt.items()}) for n, r in enumerate(rows[dau + 1:], dau + 2) if any(o(r[i]) for c, i in vt.items() if c not in ('Số từ', 'Câu hỏi') or ten != 'Bài học')]


class Kho:
    def __init__(self, ghi):
        k = json.loads(KHO.read_text(encoding='utf-8'))
        self.hinh, self.tu, self.ghi, self.moi = k['hinh'], k['tu'], ghi, {}
        self.tieng = {khoa(t): m for m, t in reversed(list(k['tieng'].items()))}

    def tieng_cua(self, t): return self.tieng.get(khoa(t), '')

    def hinh_cua(self, v):
        """Mã hình có sẵn, hoặc tên file trong bo-tu-bong-bong/hinh. Trả '' nếu không tìm thấy."""
        if v in self.hinh: return v
        if v.startswith('https://'): return v
        if v in self.moi: return self.moi[v]
        f = next((p for p in (THU / 'hinh').glob('*') if p.name.lower() == v.lower() or (p.stem.lower() == v.lower() and p.suffix.lower() in ('.png', '.jpg', '.jpeg', '.webp'))), None)
        if not f: return ''
        from PIL import Image
        im = Image.open(f).convert('RGBA'); im.thumbnail((512, 512), Image.LANCZOS)
        nen = Image.new('RGBA', (max(im.size),) * 2); nen.paste(im, ((nen.width - im.width) // 2, (nen.height - im.height) // 2))
        b = io.BytesIO(); nen.save(b, 'WEBP', quality=88)
        self.moi[v] = f'images/{slug(f.stem)}.webp'; self.ghi[self.moi[v]] = b.getvalue()
        return self.moi[v]


def tu_soan(pid, items, muc, kho):
    """Tự ra 8 + 8 + 4 + 8 câu từ bộ từ; cùng mã bài thì luôn ra cùng bộ câu."""
    rd = random.Random(pid); so = 3 if muc == 1 else 4; ds = []
    def vong_quanh(n, truoc=()):
        kq = []
        while len(kq) < n:
            x = items[:]; rd.shuffle(x); x.sort(key=lambda i: i['id'] in truoc and not kq); kq += x
        return kq[:n]
    loi = lambda t: {'text': cau_mau(t), 'audio': kho.tieng_cua(t)}
    HOI, GHEP = ({'text': t, 'audio': kho.tieng_cua(t)} for t in ('What can you see?', 'Spell the word.'))
    def them(v, kind, it, **kw):
        ds.append({'id': f'{pid}-{len(ds) + 1:02d}', 'round': v, 'kind': kind, 'prompt': loi(it['text']) if kind == 'LISTEN_IMAGE' else HOI if kind == 'IMAGE_WORD' else GHEP, 'model': loi(it['text']), 'image': it['image'], **kw, 'item': it['id']})
    def chon(v, kind, it):
        f = 'image' if kind == 'LISTEN_IMAGE' else 'text'
        khac = list({i[f]: 1 for i in items if i[f] != it[f] and i['image'] != it['image']}); ch = rd.sample(khac, so - 1) + [it[f]]; rd.shuffle(ch)
        them(v, kind, it, steps=[{'choices': ch, 'answer': ch.index(it[f])}])
    v1 = vong_quanh(8)
    for it in v1: chon(1, 'LISTEN_IMAGE', it)
    v2 = vong_quanh(8, {i['id'] for i in v1})
    for it in v2: chon(2, 'IMAGE_WORD', it)
    ghep = [i for i in items if re.fullmatch('[a-z]{3,8}', i['text'])]; rd.shuffle(ghep); ghep.sort(key=lambda i: len(i['text']) > 6)
    for it in ghep[:4]:
        w = it['text']; blanks = list(range(len(w))) if muc == 2 else sorted(rd.sample(range(len(w)), 2)); steps = []
        for b in blanks:
            nhom = 'aeiou' if w[b] in 'aeiou' else 'bcdfghklmnprstw'
            ch = rd.sample([c for c in nhom if c != w[b]], so - 1) + [w[b]]; rd.shuffle(ch); steps.append({'choices': ch, 'answer': ch.index(w[b])})
        them(3, 'SPELL_LETTERS', it, word=w, blanks=blanks, steps=steps)
    for n, it in enumerate(vong_quanh(8, {i['id'] for i in v2[4:]})): chon(4, 'IMAGE_WORD' if n % 2 else 'LISTEN_IMAGE', it)
    return ds


def doc_cau(pid, rows, items, so, kho, loi):
    S, ds = 'Câu hỏi', []
    theo_tieng, theo_chu = {i['audio']: i['id'] for i in items if i['audio']}, {khoa(i['text']): i['id'] for i in items}
    for n, r in rows:
        kind = DANG.get(r['Dạng'])
        if not kind: loi.them(S, n, f'cột Dạng phải là một trong: {", ".join(DANG)}.'); continue
        if r['Vòng'] not in ('1', '2', '3', '4'): loi.them(S, n, 'cột Vòng phải là 1, 2, 3 hoặc 4.'); continue
        thieu = [c for c in ('Câu hỏi', 'Hình đề', 'Đáp án', 'Câu đọc lại') if not r[c]]
        if thieu: loi.them(S, n, f'còn trống: {", ".join(thieu)}.'); continue
        hinh = kho.hinh_cua(r['Hình đề'])
        if not hinh: loi.them(S, n, f'không tìm thấy hình "{r["Hình đề"]}".'); continue
        q = {'id': r['Mã câu'] or f'{pid}-{len(ds) + 1:02d}', 'round': int(r['Vòng']), 'kind': kind, 'prompt': {'text': r['Câu hỏi'], 'audio': kho.tieng_cua(r['Câu hỏi'])},
             'model': {'text': r['Câu đọc lại'], 'audio': kho.tieng_cua(r['Câu đọc lại'])}, 'image': hinh}
        if kind == 'SPELL_LETTERS':
            w, mau = r['Đáp án'].lower(), r['Ô chữ'].lower().replace(' ', ''); buoc = [x.split() for x in r['Chữ từng bước'].lower().split('|') if x.strip()]
            if len(mau) != len(w) or any(a != '_' and a != b for a, b in zip(mau, w)): loi.them(S, n, f'Ô chữ "{r["Ô chữ"]}" không khớp với từ "{w}".'); continue
            blanks = [i for i, c in enumerate(mau) if c == '_']
            if not blanks or len(buoc) != len(blanks) or any(w[b] not in x or len(set(x)) != len(x) or not 2 <= len(x) <= 4 for b, x in zip(blanks, buoc)):
                loi.them(S, n, 'Chữ từng bước phải có một nhóm cho mỗi ô trống, cách nhau bằng dấu |, mỗi nhóm 2–4 chữ khác nhau và có chữ đúng.'); continue
            q.update(word=w, blanks=blanks, steps=[{'choices': x, 'answer': x.index(w[b])} for b, x in zip(blanks, buoc)])
        else:
            ch = [r[c] for c in 'ABCD' if r[c]]; dung = r['Đáp án'].upper()
            if len(ch) != so or any(not r[c] for c in 'ABCD'[:so]): loi.them(S, n, f'bài này có {so} bóng nên cần điền đúng {so} lựa chọn, từ cột A.'); continue
            if dung not in 'ABCD'[:so] or len(dung) != 1: loi.them(S, n, f'Đáp án phải là một chữ trong {", ".join("ABCD"[:so])}.'); continue
            if len(set(ch)) != len(ch): loi.them(S, n, 'có hai lựa chọn giống nhau.'); continue
            a = 'ABCD'.index(dung)
            if kind == 'LISTEN_IMAGE':
                ma = [kho.hinh_cua(c) for c in ch]
                if '' in ma: loi.them(S, n, f'không tìm thấy hình "{ch[ma.index("")]}".'); continue
                if ma[a] != hinh: loi.them(S, n, 'Hình đề phải trùng với hình của đáp án đúng.'); continue
                ch = ma
            q['steps'] = [{'choices': ch, 'answer': a}]
        chu = r['Đáp án'] if kind == 'SPELL_LETTERS' else ch[a] if kind == 'IMAGE_WORD' else ''
        q['item'] = theo_tieng.get(q['model']['audio']) or theo_chu.get(khoa(chu)) or theo_chu.get(khoa(r['Câu đọc lại'])) or ''
        ds.append(q)
    ma = [q['id'] for q in ds]
    for x in {x for x in ma if ma.count(x) > 1}: loi.append(f'Sheet "{S}": mã câu "{x}" bị trùng.')
    for v in range(1, 5):
        if len(ds) == len(rows) and not any(q['round'] == v for q in ds): loi.append(f'Sheet "{S}": bài "{pid}" chưa có câu nào ở Vòng {v}.')
    return ds


def doc(xlsx=XLSX):
    loi, nhac, ghi = Loi(), [], {}; kho = Kho(ghi)
    wb = load_workbook(xlsx, read_only=True, data_only=True)
    bai, tu, cau = (bang(wb, t, c, loi) for t, c in (('Bài học', C_BAI), ('Từ vựng', C_TU), ('Câu hỏi', C_CAU))); wb.close()
    packs, dem = [], {}; ma_bai = [b['Mã bài'] for _, b in bai]; bo = {b['Bộ từ'] for _, b in bai}
    for n, r in tu:
        if r['Bộ từ'] not in bo: loi.them('Từ vựng', n, f'bộ từ "{r["Bộ từ"]}" chưa có bài nào dùng ở sheet "Bài học".')
    for n, r in cau:
        if r['Mã bài'] not in ma_bai: loi.them('Câu hỏi', n, f'mã bài "{r["Mã bài"]}" không có ở sheet "Bài học".')
    for n, b in bai:
        pid = b['Mã bài']; S = 'Bài học'
        if not re.fullmatch(r'[a-z0-9][a-z0-9-]*', pid): loi.them(S, n, f'Mã bài "{pid}" chỉ gồm chữ thường không dấu, số và dấu gạch ngang.'); continue
        if ma_bai.count(pid) > 1: loi.them(S, n, f'Mã bài "{pid}" bị trùng.'); continue
        if khoa(b['Hiện trong game']) in ('khong', 'không', 'khng', 'no'): nhac.append(f'Bỏ qua bài đang ẩn: {pid}'); continue
        if b['Hiện trong game'].lower() not in ('có', 'co'): loi.them(S, n, 'cột Hiện trong game phải là Có hoặc Không.'); continue
        if not b['Lớp'] or not b['Tên bài']: loi.them(S, n, 'cần điền Lớp và Tên bài.'); continue
        if b['Số bóng'] not in ('3', '4'): loi.them(S, n, 'Số bóng phải là 3 hoặc 4.'); continue
        so = int(b['Số bóng']); muc = so - 2; items, truoc = [], len(loi)
        for m, r in (x for x in tu if x[1]['Bộ từ'] == b['Bộ từ']):
            t = r['Từ tiếng Anh']; co = kho.tu.get(t.lower(), {}); hinh = kho.hinh_cua(r['Hình']) if r['Hình'] else kho.hinh_cua(co.get('image') or slug(t) or '-')
            if not t or not r['Nghĩa tiếng Việt']: loi.them('Từ vựng', m, 'cần có cả từ tiếng Anh và nghĩa.'); continue
            if not hinh: loi.them('Từ vựng', m, f'từ "{t}" chưa có hình. Bỏ file hình vào thư mục hinh rồi ghi tên file, hoặc chọn mã trong sheet "Kho hình".'); continue
            if any(i['id'] == 'v5-' + slug(t) for i in items): loi.them('Từ vựng', m, f'từ "{t}" bị lặp trong bộ "{b["Bộ từ"]}".'); continue
            items.append({'id': 'v5-' + slug(t), 'text': t, 'vi': r['Nghĩa tiếng Việt'], 'image': hinh, 'audio': kho.tieng_cua(t)})
        rows = [x for x in cau if x[1]['Mã bài'] == pid]; qs = doc_cau(pid, rows, items, so, kho, loi) if rows else []
        if len(loi) > truoc: continue
        if len(items) < MIN_TU: loi.them(S, n, f'bộ từ "{b["Bộ từ"]}" có {len(items)} từ, cần ít nhất {MIN_TU}.'); continue
        if not rows and len({i['image'] for i in items}) < so + 1: loi.them(S, n, 'các từ dùng trùng hình nên không ra câu được.'); continue
        if not rows and not any(re.fullmatch('[a-z]{3,8}', i['text']) for i in items): loi.them(S, n, 'Vòng 3 cần ít nhất một từ đơn viết thường, dài 3–8 chữ cái.'); continue
        qs = qs or tu_soan(pid, items, muc, kho)
        lop = int((re.findall(r'\d+', b['Lớp']) or ['0'])[0]); luot = int((re.findall(r'Lượt (\d+)', b['Tên bài']) or ['1'])[0])
        packs.append({'id': pid, 'grade': lop, 'unit': 0, 'lesson': luot, 'level': muc, 'turn': luot, 'label': b['Lớp'], 'title': 'Hello 2027!' if pid.startswith('hello-2027') else pid, 'title_vi': b['Tên bài'], 'items': items,
                      'rounds': [{'round_id': v, 'mascot': m, 'mode': k, 'count': sum(q['round'] == v for q in qs), 'title': t, 'hint': h} for v, m, k, t, h in VONG], 'questions': qs})
        may = sorted({x['text'] for q in qs for x in (q['prompt'], q['model']) if not x['audio']})
        nhac.append(f'{b["Lớp"]} · {b["Tên bài"]}: {len(items)} từ, {len(qs)} câu ({"theo sheet Câu hỏi" if rows else "tự soạn"})' + (f', {len(may)} lời đọc bằng giọng máy vì chưa có bản thu' if may else ''))
    if not packs and not loi: loi.append('Không có bài nào đang để Hiện trong game là Có.')
    return packs, list(dict.fromkeys(loi)), nhac, ghi


def lenh_doc():
    packs, loi, nhac, ghi = doc()
    if loi:
        print(f'CHƯA CẬP NHẬT. Cần sửa {len(loi)} chỗ trong Excel:'); [print(' -', x) for x in loi]; return 1
    for ten, b in ghi.items():
        (WEB / ten).parent.mkdir(exist_ok=True); (WEB / ten).write_bytes(b)
    t = json.dumps({'version': 3, 'huong_dan': 'Tạo tự động từ bo-tu-bong-bong/bo-tu-ban-bong-bong.xlsx, đừng sửa tay file này.', 'packs': packs}, ensure_ascii=False, indent=1)
    (WEB / 'ngan-hang-tu.json').write_text(t + '\n', encoding='utf-8', newline='\n')
    [print(' -', x) for x in nhac]; print(f'Đã cập nhật {len(packs)} bài.'); return 0


def lenh_tao():
    if XLSX.exists(): print(f'Đã có {XLSX}, không ghi đè.'); return 1
    from tao_excel import tao
    tao(sys.modules[__name__]); print('Đã tạo', XLSX); return 0


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    if len(sys.argv) != 2 or sys.argv[1] not in ('tao', 'doc'): sys.exit(__doc__)
    try: sys.exit(lenh_doc() if sys.argv[1] == 'doc' else lenh_tao())
    except PermissionError as e: sys.exit(f'Không mở được {e.filename}. Hãy lưu và đóng file Excel rồi chạy lại.')
