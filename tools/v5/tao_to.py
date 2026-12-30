"""Tạo tờ nhiều hình bằng agy (model ảnh pro) rồi cắt từng ô thành design/out/v5-agy/goc/<mã>.jpg.
Dùng (từ thư mục gốc dự án): python tools/v5/tao_to.py <số luồng> [tên tờ...]"""
import json, shutil, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import numpy as np
from PIL import Image
sys.stdout.reconfigure(encoding='utf-8'); sys.path.insert(0, 'tools/v5')
from tao_agy import J, XANH, HONG, BRAIN
T, G = Path('design/out/v5-agy/to'), Path('design/out/v5-agy/goc')
O4 = ('Trên trái', 'Trên phải', 'Dưới trái', 'Dưới phải'); O2 = ('Bên trái', 'Bên phải')
# tên: (mở đầu, [mã theo ô], màu nền)
TO = {
'hop': ('', ['IM37', 'IM38', 'IM39', 'IM40'], XANH),
'vat1': ('', ['IM78', 'IM79', 'IM18', 'IM17'], XANH),
'vat2': ('', ['man-so', 'dong-ho-so', 'mat-dong-ho', 'IM60'], XANH),
'troi': ('Bốn hình tròn cùng cỡ', ['nen-dem', 'nen-ngay', 'IM10', 'IM82'], XANH),
'giay': ('', ['IM14', 'IM81', 'IM83'], HONG),
'gai': ('Cùng một bé gái ở cả bốn ô, đúng bé trong ảnh mẫu, cùng cỡ người', ['IM42', 'IM19', 'IM20', 'IM48'], XANH),
'trai': ('Cùng một bé trai ở cả hai ô', ['IM43', 'IM44'], HONG),
'hat': ('Hàng trên cùng một bé gái, hàng dưới cùng một bé trai, cả bốn ô cùng cỡ người, cùng khung hình. Áo đỏ trơn', ['IM52', 'IM54', 'IM55', 'IM71'], XANH),
'canh1': ('', ['IM61', 'IM85', 'IM86', 'IM09'], XANH),
'canh2': ('', ['IM84', 'IM87'], XANH),
}
def cat_to(ten):
    _, ds, nen = TO[ten]; im = Image.open(T/f'{ten}.jpg').convert('RGB'); a = np.asarray(im).astype(int)
    k = (np.minimum(a[..., 0], a[..., 2])-a[..., 1]) if nen == HONG else (a[..., 1]-np.maximum(a[..., 0], a[..., 2]))
    v = k < 150; W, H = im.size
    def chia(p, n):          # khe trống gần giữa nhất
        d = np.array([abs(i-n/2) + 5*p[i] for i in range(int(n*.35), int(n*.65))]); i = int(d.argmin())+int(n*.35); return i, int(p[i])
    if len(ds) == 2: x, s = chia(v.sum(0), W); hop = [(0, 0, x, H), (x, 0, W, H)]; su = [s]
    else:
        y, s = chia(v.sum(1), H); hop = []; su = [s]
        for t, b in ((0, y), (y, H)):
            x, s = chia(v[t:b].sum(0), W); su.append(s); hop += [(0, t, x, b), (x, t, W, b)]
    for m, h in zip(ds, hop): im.crop(h).save(G/f'{m}.jpg', quality=97)
    return f'khe {su}'
def lam(ten):
    f = T/f'{ten}.jpg'
    if f.exists(): return ten, 'có sẵn', cat_to(ten)
    mo, ds, nen = TO[ten]; o = O2 if len(ds) == 2 else O4
    luoi = 'chia hai ô trái phải, tỉ lệ ngang 16:9' if len(ds) == 2 else 'vuông 1:1, chia lưới 2x2'
    o_ = '\n'.join(f'- {a}: {J[m][0]}.' for a, m in zip(o, ds)) + ('\n- Dưới phải: để trống.' if len(ds) == 3 else '')
    loi = f'''Dùng công cụ tạo ảnh với model ảnh pro. Không mua hay bật thêm tín dụng, không dùng công cụ ngoài agy.
Tạo đúng một ảnh {luoi}, các hình tách rời nhau, không vật nào chạm vật ở ô khác hay chạm mép ảnh. Đọc design/out/v5-agy/goc/IM41.jpg làm ảnh tham chiếu nét vẽ.
{mo + '.' if mo else ''}
{o_}
Minh họa 2D phẳng, viền đậm gọn, màu tươi, nhìn rõ khi thu nhỏ. Mỗi hình chiếm khoảng 80% ô của nó. Mỗi bàn tay đủ 5 ngón. Nền đúng một màu {nen}, phẳng, không bóng đổ, không đường kẻ chia ô. Không có chữ, số hay vật nào ngoài những gì ghi ở trên.
Tạo xong một ảnh thì dừng và ghi đường dẫn ảnh. Nếu không được thì ghi nguyên văn lỗi, không hỏi lại.'''
    t = time.time()
    try:
        r = subprocess.run(['agy','--mode','accept-edits','--model','gemini-4-neon-low','--output-format','json','-p',loi], capture_output=True, text=True, encoding='utf-8', stdin=subprocess.DEVNULL, timeout=280)
        d = json.loads(r.stdout[r.stdout.index('{'):]); anh = sorted((BRAIN/d['conversation_id']).glob('*.*g'), key=lambda p: p.stat().st_mtime)
        if anh: shutil.copy(anh[-1], f); return ten, f'xong {time.time()-t:.0f}s', cat_to(ten)
        return ten, 'LỖI', d.get('response', '')[-300:]
    except Exception as e: return ten, 'LỖI', repr(e)[:200]
if __name__ == '__main__':
    with ThreadPoolExecutor(int(sys.argv[1])) as ex:
        for kq in ex.map(lam, sys.argv[2:] or list(TO)): print(*kq, flush=True)
