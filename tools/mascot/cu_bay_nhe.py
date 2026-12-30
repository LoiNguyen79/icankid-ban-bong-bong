"""Cú bay nhẹ nhàng cho game Bắn Bong Bóng: nhịp vỗ cánh chậm, nhiều khung hình để vẫn mượt.
Dựng lại từ Spine rồi ghi game-bong-bong/mascots/owl_float.png + .json. Chạy: .venv\\Scripts\\python cu_bay_nhe.py"""
import json, math
import numpy as np
from PIL import Image
import xuat as X
FPS, GIAY_MOI_NHIP, NHIP, DAI_GOC, CAO = 20, 0.9, 3, 0.8, 262   # vòng gốc 0,8 giây có 3 nhịp vỗ
N = round(FPS * GIAY_MOI_NHIP * NHIP)
sk = X.nap('cu', X.NGUON_MAC_DINH); ten = 'mainmenu_cu_bay_idle'
muc = [X.loc_bong(sk.tu_the(ten, i / N * DAI_GOC), sk, False) for i in range(N + 1)]
b = None
for m in muc: b = X.hop(b, X.khung_bao_muc(m))
S2 = 2 * (CAO - 4) / (b[3] - b[1] + 2 * X.LE)
W = math.ceil((b[2] - b[0] + 2 * X.LE) * S2 / 2) * 2; H = CAO * 2
ve = lambda m: X.thu_nho_2x(X._sang_u8_premult(X.ve_khung(m, (W, H), S2, (b[0] - X.LE, b[3] + X.LE))))
anh = [ve(m) for m in muc]
dau, cuoi = anh[0].astype(int), anh.pop().astype(int)
print('lệch khi nối vòng', np.abs(dau * (dau[..., 3:] > 0) - cuoi * (cuoi[..., 3:] > 0)).mean(), 'giữa 2 khung liền', np.abs(dau - anh[1]).mean())
h, w = anh[0].shape[:2]; cols = math.ceil(math.sqrt(N * h / w)); rows = math.ceil(N / cols)
s = Image.new('RGBA', (cols * w, rows * h))
for i, a in enumerate(anh): s.paste(Image.fromarray(a, 'RGBA'), (i % cols * w, i // cols * h))
ra = X.GOC.parents[1] / 'game-bong-bong' / 'mascots'
s.save(ra / 'owl_float.png'); (ra / 'owl_float.json').write_text(json.dumps({'fps': FPS, 'frames': N, 'cols': cols, 'width': w, 'height': h}))
print(N, 'khung', (w, h), s.size)
