"""Làm nét lớp nền Vườn Trên Mây: phóng gấp đôi và khử răng cưa mép. Ảnh gốc lấy từ git nên chạy lại không bị phóng chồng.
Game vẽ các lớp này ở nửa kích thước (SkyBg.ART_SCALE)."""
import io, subprocess
import numpy as np, cv2
from PIL import Image
GOC = 'e4e54cd'
D = 'game-bong-bong/themes/vuon-may/'
def doc(n):
    return np.asarray(Image.open(io.BytesIO(subprocess.check_output(['git', 'show', f'{GOC}:{D}{n}.png']))).convert('RGBA'))
def phu_mau(rgb, a):
    """Trải màu ra vùng trong suốt để mép không bị viền tối."""
    m = (a > 127).astype(np.float32); out = rgb.astype(np.float32).copy(); cur = out * m[..., None]; w = m.copy()
    for k in (3, 7, 15, 31):
        b, bw = cv2.blur(cur, (k, k)), cv2.blur(w, (k, k))
        fill = (m == 0) & (bw > 1e-3); out[fill] = (b / np.maximum(bw, 1e-3)[..., None])[fill]; m = np.where(fill, 1, m)
    return out
for n in ('layer-clouds-back', 'layer-clouds-mid', 'layer-clouds-front', 'layer-castle', 'layer-ferris', 'puff-left', 'puff-right', 'cloud-float-1', 'cloud-float-2'):
    im = doc(n); h, w = im.shape[:2]; a = im[..., 3]; day = 'clouds' in n
    rgb = cv2.resize(phu_mau(im[..., :3], a), (w * 2, h * 2), interpolation=cv2.INTER_CUBIC if day else cv2.INTER_LANCZOS4)
    if day:
        # mép 1-bit: làm mịn đường biên rồi thu về, nối vòng hai đầu vì dải mây lặp ngang
        p = 8; aa = np.concatenate([a[:, -p:], a, a[:, :p]], 1); aa = np.concatenate([aa, aa[-1:].repeat(p, 0)], 0)
        big = cv2.GaussianBlur(cv2.resize(aa.astype(np.float32), None, fx=8, fy=8, interpolation=cv2.INTER_NEAREST), (0, 0), 11)
        big = np.clip((big - 127.5) / 14 * 127.5 + 127.5, 0, 255)
        alpha = cv2.resize(big, None, fx=.25, fy=.25, interpolation=cv2.INTER_AREA)[:h * 2, p * 2:p * 2 + w * 2]
    else:
        alpha = cv2.resize(a.astype(np.float32), (w * 2, h * 2), interpolation=cv2.INTER_CUBIC)
        rgb = rgb + .9 * (rgb - cv2.GaussianBlur(rgb, (0, 0), 1.6))
    Image.fromarray(np.dstack([np.clip(rgb, 0, 255), np.clip(alpha, 0, 255)]).round().astype(np.uint8)).save(f'{D}{n}.png', optimize=True)
    print(n, (w, h), '->', (w * 2, h * 2))
