"""Tách nền hình gốc agy và ghép đủ 81 hình V5 (PNG 1024 trong suốt).
Dùng (từ thư mục gốc dự án): python tools/v5/ghep.py   -> design/out/v5-agy/chot/IMxx.png + to-duyet-*.png"""
import math, sys
from functools import lru_cache
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
sys.stdout.reconfigure(encoding='utf-8'); sys.path.insert(0, 'tools/v5')
from tao_agy import J, HONG
G = Path('design/out/v5-agy/goc'); O = Path('design/out/v5-agy/chot'); O.mkdir(exist_ok=True)
FONT = 'game-bong-bong/ui/fonts/Baloo2-ExtraBold.ttf'
DO, XANH, VANG = 'do', 'xanh', 'vang'

@lru_cache(None)
def cat(ma):
    """Tách nền một màu, trả RGBA đã cắt sát."""
    a = np.asarray(Image.open(G/f'{ma}.jpg').convert('RGB')).astype(np.float32)
    hong = a[5, 5, 0] > 128
    k = (np.minimum(a[..., 0], a[..., 2]) - a[..., 1]) if hong else (a[..., 1] - np.maximum(a[..., 0], a[..., 2]))
    nen = Image.fromarray(((k > 190)*255).astype(np.uint8))
    vien = np.asarray(nen.filter(ImageFilter.MaxFilter(9))) > 0      # dải 4 px quanh nền
    if not hong: vien = vien | (np.asarray(Image.fromarray(((k > 85)*255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5))) > 0)      # khe kín còn ám nền
    al = np.where(vien, 1 - np.clip(k, 0, 255)/255, 1.0)
    al = np.where(k > 190, 0, al); al = np.where(vien, np.clip((al-.08)/.84, 0, 1), al)
    bg = np.array([255, 0, 255] if hong else [0, 255, 0], np.float32)
    c = np.where(al[..., None] > 0.02, (a - (1-al[..., None])*bg)/np.maximum(al[..., None], .02), 0).clip(0, 255)
    if hong:                                                        # khử ám màu nền ở viền
        d = np.maximum(np.minimum(c[..., 0], c[..., 2]) - c[..., 1], 0)*vien; c[..., 0] -= d; c[..., 2] -= d
    else: c[..., 1] = np.where(vien, np.minimum(c[..., 1], np.maximum(c[..., 0], c[..., 2])), c[..., 1])
    im = Image.fromarray(np.dstack([c, al*255]).astype(np.uint8), 'RGBA')
    if ma == 'IM86': b = im.getchannel('A').point(lambda v: 255*(v > 20)).getbbox(); im = im.crop((0, 0, im.width, b[3]-round((b[3]-b[1])*.045)))   # mép áo cắt thẳng
    return im.crop(im.getchannel('A').point(lambda v: 255*(v > 20)).getbbox())

def doi_mau(im, tu, sang, lon_nhat=False):
    """Đổi một họ màu, giữ sáng tối. lon_nhat: chỉ đổi áo của hình người đứng."""
    hsv = np.asarray(im.convert('RGB').convert('HSV')).astype(np.int16).copy(); h, s, v = [hsv[..., i] for i in range(3)]
    m = {DO: ((h < 5) | (h > 236)) & (s > 90) if lon_nhat else ((h < 9) | (h > 238)) & (s > 45), XANH: (h > 125) & (h < 182) & (s > 60), VANG: (h > 18) & (h < 50) & (s > 90)}[tu] & (v > 95)
    if lon_nhat:
        m = np.asarray(Image.fromarray((m*255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3))) > 0
        m &= np.arange(m.shape[0])[:, None] > m.shape[0]*.41      # chỉ phần áo, bỏ miệng và má
    h[m] = {DO: 252, XANH: 149, VANG: 32}[sang]
    if sang == XANH: v[m] = np.clip(v[m]*(.98 if tu == DO else .95), 0, 255); s[m] = np.clip(s[m]*1.05, 0, 255)
    rgb = Image.fromarray(hsv.astype(np.uint8), 'HSV').convert('RGB'); rgb.putalpha(im.getchannel('A')); return rgb

def xep(*vat, W=1024):
    """vat: (ảnh, x, y, cao) theo toạ độ tương đối, tâm ảnh."""
    c = Image.new('RGBA', (3000, 3000))
    for im, x, y, cao in vat:
        t = im.resize((round(im.width*cao/im.height), round(cao)), Image.LANCZOS)
        c.alpha_composite(t, (round(1500+x-t.width/2), round(1500+y-t.height/2)))
    return c.crop(c.getchannel('A').getbbox())

def khung(im):
    """Canh giữa vào 1024, vừa trong vòng tròn của bóng."""
    k = min(910/max(im.size), 575/(math.hypot(*im.size)/2))
    t = im.resize((round(im.width*k), round(im.height*k)), Image.LANCZOS)
    c = Image.new('RGBA', (1024, 1024)); c.alpha_composite(t, ((1024-t.width)//2, (1024-t.height)//2)); return c

def vo_tay(im, m):
    """Vạch vỗ tay hai bên người cho IM54, IM71."""
    if m not in ('IM54', 'IM71'): return im
    t = Image.new('RGBA', (2048, 2048)); d = ImageDraw.Draw(t); x = 1000
    for k in (-1, 1):
        for y0, y1 in ((905, 850), (1010, 1010), (1115, 1170)):
            a, b = (x+k*395, y0), (x+k*490, y1); d.line((*a, *b), fill='#47241C', width=20)
            for p in (a, b): d.ellipse((p[0]-10, p[1]-10, p[0]+10, p[1]+10), fill='#47241C')
    im = im.copy(); im.alpha_composite(t.resize((1024, 1024), Image.LANCZOS)); return im

def so(day):
    im = cat('man-so').resize((1500, 920), Image.LANCZOS).copy(); d = ImageDraw.Draw(im); f = ImageFont.truetype(FONT, 520)
    for i, n in enumerate(day): d.text((285+i*465, 480), str(n), font=f, fill='white', anchor='mm')
    for x in (517, 982):
        d.rounded_rectangle((x-62, 446, x+10, 474), 14, fill='#FFC61A'); d.polygon([(x-2, 410), (x+62, 460), (x-2, 510)], fill='#FFC61A')
    return im

def gio_so(gio, ap):
    im = cat('man-so').copy(); d = ImageDraw.Draw(im)
    a = np.asarray(im.convert('RGB')).astype(int); m = (a.sum(2) < 235) & (np.asarray(im)[..., 3] > 200)
    toi_x = np.nonzero(m.mean(0) > .35)[0]; toi_y = np.nonzero(m.mean(1) > .35)[0]
    x0, x1, y0, y1 = toi_x[0], toi_x[-1], toi_y[0], toi_y[-1]; w, h = x1-x0, y1-y0
    c = 900
    while d.textlength(gio, ImageFont.truetype(FONT, c)) > w*.55 or c > h*1.05: c -= 4
    f = ImageFont.truetype(FONT, c); g = ImageFont.truetype(FONT, round(c*.48)); rong = d.textlength(gio, f)+w*.04+d.textlength(ap, g)
    x = x0+(w-rong)/2; y = (y0+y1)/2
    d.text((x, y+c*.08), gio, font=f, fill='#FFFFFF', anchor='lm'); d.text((x+rong, y+c*.08), ap, font=g, fill='#FFC61A', anchor='rm'); return im

def dong_ho(gio, nen=None):
    m = cat('mat-dong-ho'); n = 1200; m = m.resize((n, n), Image.LANCZOS).copy(); d = ImageDraw.Draw(m)
    for goc, dai, day, mau in ((gio % 12*30, 285, 54, '#1D2B5C'), (0, 420, 34, '#1D2B5C')):
        a = math.radians(goc-90); x, y = n/2+math.cos(a)*dai, n/2+math.sin(a)*dai
        d.line((n/2, n/2, x, y), fill=mau, width=day)
        for p in ((x, y), (n/2, n/2)): d.ellipse((p[0]-day/2, p[1]-day/2, p[0]+day/2, p[1]+day/2), fill=mau)
    d.ellipse((n/2-44, n/2-44, n/2+44, n/2+44), fill='#E8413C')
    return m if not nen else xep((cat(nen), 0, 0, 1500), (m, -140, 150, 1020))

def bong(*hang):
    n = cat('IM07'); n = n.crop((0, 0, n.width, round(n.height*.775)))
    b = {'D': n, 'X': doi_mau(n, DO, XANH)}; H = 600; w = H*n.width/n.height*1.05
    return xep(*[(b[c], (i-(len(r)-1)/2)*w, j*H*.96, H) for j, r in enumerate(hang) for i, c in enumerate(r)])

class Kho(dict):
    def __missing__(self, m): self[m] = cat(m); return self[m]

def tach_xa(im, them=90):
    """Đẩy vật rời bên phải ra xa vật bên trái."""
    a = im.getchannel('A').point(lambda v: 255*(v > 250)); x = im.width-1; cot = np.asarray(a)[:, im.width*9//10]; y = int(np.nonzero(cot)[0][len(np.nonzero(cot)[0])//2])
    ImageDraw.floodfill(a, (im.width*9//10, y), 100); m = Image.fromarray(((np.asarray(a) == 100)*255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5))
    trong = Image.new('RGBA', im.size); phai = Image.composite(im, trong, m); trai = Image.composite(trong, im, m)
    c = Image.new('RGBA', (im.width+them, im.height)); c.alpha_composite(trai); c.alpha_composite(phai, (them, 0)); return c

def dung():
    r = Kho(); thieu = []
    for m in [m for m in J if m.startswith('IM')] + ['IM41']:
        try: r[m]
        except FileNotFoundError: thieu.append(m)
    if thieu: print('THIẾU GỐC', thieu)
    if 'IM39' in r: r['IM39'] = tach_xa(r['IM39'], r['IM39'].width//6)
    def dat(ma, f):
        try: r[ma] = f()
        except FileNotFoundError: print('chưa ghép được', ma)
    for ma, m in (('IM25', 'IM04'), ('IM27', 'IM08'), ('IM97', 'IM80')): dat(ma, lambda: doi_mau(r[m], XANH, DO))
    dat('IM26', lambda: doi_mau(r['IM07'], DO, XANH)); dat('IM88', lambda: doi_mau(r['IM78'], VANG, XANH)); dat('IM89', lambda: doi_mau(r['IM79'], DO, XANH))
    for ma, m in (('IM53', 'IM52'), ('IM70', 'IM55')): dat(ma, lambda: doi_mau(r[m], DO, XANH, True))
    def doi(v, cao): w = v.width/v.height*cao*.54; return xep((v, -w, 0, cao), (v, w, 0, cao))
    def mat(): m = r['IM78']; return 700*m.height/m.width
    dat('IM32', lambda: doi(r['IM08'], 900)); dat('IM90', lambda: doi(r['IM79'], 800))
    dat('IM92', lambda: xep((r['IM78'], 0, -mat()*.56, mat()), (r['IM78'], 0, mat()*.56, mat())))
    def ba(v): w = v.width/v.height*800*.53; return xep((v, -w, -430, 800), (v, w, -430, 800), (v, 0, 430, 800))
    dat('IM91', lambda: ba(r['IM79']))
    for ma, a, b in (('IM93', 'IM78', 'IM79'), ('IM94', 'IM88', 'IM79'), ('IM95', 'IM78', 'IM89'), ('IM96', 'IM88', 'IM89')):
        dat(ma, lambda: xep((r[a], -390, 0, mat()), (r[b], 330, 0, 640)))
    for ma, h in {'IM30': ['DD'], 'IM31': ['DD', 'D'], 'IM59': ['DD', 'X'], 'IM72': ['XX', 'D'], 'IM46': ['XX', 'XX'], 'IM56': ['DD', 'DX'], 'IM57': ['XX', 'DX'], 'IM58': ['DD', 'XX'], 'IM75': ['XDX', 'XX']}.items(): dat(ma, lambda: bong(*h))
    for ma, d in {'IM11': '321', 'IM51': '123', 'IM49': '543', 'IM50': '432', 'IM73': '423', 'IM74': '342', 'IM76': '312', 'IM77': '231'}.items(): dat(ma, lambda: so(d))
    for ma, g in {'IM62': ('11:55', 'PM'), 'IM63': ('12:05', 'AM'), 'IM68': ('12:00', 'AM'), 'IM69': ('11:05', 'PM')}.items(): dat(ma, lambda: gio_so(*g))
    for ma, g in {'IM02': (3,), 'IM15': (12, 'nen-dem'), 'IM34': (12, 'nen-ngay'), 'IM35': (9, 'nen-dem'), 'IM36': (6, 'nen-dem')}.items(): dat(ma, lambda: dong_ho(*g))
    return r

def to(ten, ds, o=300, cot=7):
    s = Image.new('RGB', (cot*o, -(-len(ds)//cot)*(o+30)), '#BFE3F7'); d = ImageDraw.Draw(s); f = ImageFont.truetype(FONT, 22)
    for i, m in enumerate(ds):
        x, y = i % cot*o, i//cot*(o+30); d.ellipse((x+4, y+4, x+o-4, y+o-4), fill='white')      # khung tròn như trong bóng
        t = Image.open(O/f'{m}.png').resize((round(o*.833),)*2, Image.LANCZOS); s.paste(t, (x+round(o*.083), y+round(o*.083)), t); d.text((x+o/2, y+o+12), m, font=f, fill='#133D6E', anchor='mm')
    s.save(f'design/out/v5-agy/{ten}.png')

if __name__ == '__main__':
    r = dung()
    for m, im in r.items(): vo_tay(khung(im), m).save(O/f'{m}.png')
    ds = sorted(r); print(len(ds), 'hình')
    for i in range(0, len(ds), 28): to(f'to-duyet-{i//28+1}', ds[i:i+28])
