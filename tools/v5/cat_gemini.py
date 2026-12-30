"""Cắt tờ 2x2 của Gemini (design/out/v5-gemini/to) thành design/out/v5-agy/goc/<mã>.jpg."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter
T, G = Path('design/out/v5-gemini/to'), Path('design/out/v5-agy/goc')
TO = {'vat1': ['IM78', 'IM79', 'IM18', 'IM17'], 'so-gio': ['man-so', 'mat-dong-ho', 'nen-dem', 'IM10'], 'troi': ['IM82', 'IM60', 'IM61', 'nen-ngay'],
      'giay': ['IM14', 'IM81', 'IM83', 'IM85'], 'canh': ['IM09', 'IM86', 'IM19', 'IM20'], 'hop': ['IM37', 'IM38', 'IM39', 'IM40'],
      'bong': ['IM43', 'IM44', 'IM42', 'IM48'], 'hat': ['IM52', 'IM54', 'IM55', 'IM71']}
for t, ds in TO.items():
    im = Image.open(T/f'{t}.png').convert('RGB'); a = np.asarray(im).astype(int).copy()
    hong = a[5, 5, 0] > 128; a[1850:2000, 1850:2000] = a[5, 5]        # vùng nền ở góc, ngoài hình
    k = (np.minimum(a[..., 0], a[..., 2])-a[..., 1]) if hong else (a[..., 1]-np.maximum(a[..., 0], a[..., 2])); v = k < 150
    def khe(p): i = min(range(700, 1350), key=lambda i: (p[i] > 0, abs(i-1024))); return i, int(p[i])
    y, s = khe(v.sum(1)); bao = [s]; i = 0; im = Image.fromarray(a.astype(np.uint8))
    for r in ((0, y), (y, 2048)):
        x, s = khe(v[r[0]:r[1]].sum(0)); bao.append(s)
        for c in ((0, x), (x, 2048)): im.crop((c[0], r[0], c[1], r[1])).save(G/f'{ds[i]}.jpg', quality=97, subsampling=0); i += 1
    print(t, 'điểm hình nằm trên đường cắt:', bao)
# trăng nhỏ lại, dồn lên góc phải để không bị mặt đồng hồ che
im = Image.open(G/'nen-dem.jpg'); a = np.asarray(im).astype(int); v = (a[..., 1]-np.maximum(a[..., 0], a[..., 2])) < 150
ys, xs = np.nonzero(v); x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max(); D = x1-x0; navy = a[(y0+y1)//2+int(D*.4), (x0+x1)//2]
sang = (np.abs(a-navy).sum(2) > 40); yy, xx = np.ogrid[:a.shape[0], :a.shape[1]]; trong = (xx-(x0+x1)/2)**2+(yy-(y0+y1)/2)**2 < (D*.465)**2
m = sang & trong; ys, xs = np.nonzero(m); b = (xs.min()-4, ys.min()-4, xs.max()+5, ys.max()+5); tr = im.crop(b); mt = Image.fromarray((m*255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)).crop(b)
o = a.copy(); o[trong] = navy; im = Image.fromarray(o.astype(np.uint8)); c = (round(tr.width*.4), round(tr.height*.4)); tr = tr.resize(c, Image.LANCZOS); mt = mt.resize(c, Image.LANCZOS)
im.paste(tr, (round((x0+x1)/2+D*.2-tr.width/2), round((y0+y1)/2-D*.27-tr.height/2)), mt); im.save(G/'nen-dem.jpg', quality=97, subsampling=0)
# trời ngày: bỏ mây, vẽ mặt trời trọn vẹn ở góc phải
from PIL import ImageDraw
import math
im = Image.open(G/'nen-ngay.jpg'); a = np.asarray(im).astype(int).copy(); v = (a[..., 1]-np.maximum(a[..., 0], a[..., 2])) < 150
ys, xs = np.nonzero(v); D = xs.max()-xs.min(); cx, cy = (xs.max()+xs.min())/2, (ys.max()+ys.min())/2; yy, xx = np.ogrid[:a.shape[0], :a.shape[1]]
trong = (xx-cx)**2+(yy-cy)**2 < (D*.478)**2; a[trong] = a[round(cy), round(cx)]
im = Image.fromarray(a.astype(np.uint8)).resize((im.width*3, im.height*3), Image.LANCZOS); d = ImageDraw.Draw(im); x, y, r = (cx+D*.215)*3, (cy-D*.27)*3, D*.06*3; w = round(D*.012*3)
for i in range(8):
    g = math.radians(i*45); p = (x+math.cos(g)*r*1.35, y+math.sin(g)*r*1.35, x+math.cos(g)*r*1.75, y+math.sin(g)*r*1.75)
    for mau, day in (('#47241C', w*3), ('#FBB315', w)):
        d.line(p, fill=mau, width=day)
        for q in (p[:2], p[2:]): d.ellipse((q[0]-day/2, q[1]-day/2, q[0]+day/2, q[1]+day/2), fill=mau)
d.ellipse((x-r, y-r, x+r, y+r), fill='#FBB315', outline='#47241C', width=w)
im.resize((im.width//3, im.height//3), Image.LANCZOS).save(G/'nen-ngay.jpg', quality=97, subsampling=0)
