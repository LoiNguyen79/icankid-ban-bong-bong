"""Khử răng cưa mép mascot (khung hình lấy từ GIF nên mép cứng). Ảnh gốc lấy từ git nên chạy lại không bị làm mờ thêm."""
import io, subprocess, sys
import numpy as np, cv2
from PIL import Image
from concurrent.futures import ThreadPoolExecutor
GOC, D = 'f918c1b', 'game-bong-bong/mascots/'
def lam(n):
    im = np.asarray(Image.open(io.BytesIO(subprocess.check_output(['git', 'show', f'{GOC}:{D}{n}.png']))).convert('RGBA'))
    a = im[..., 3].astype(np.float32); core = (a > 200).astype(np.float32); rgb = im[..., :3].astype(np.float32)
    # màu mép lấy từ phần đặc bên trong, tránh viền sáng/tối của GIF
    w = cv2.blur(core, (5, 5)); b = cv2.blur(rgb * core[..., None], (5, 5)) / np.maximum(w, 1e-3)[..., None]
    out = np.where(((core == 0) & (w > 1e-3))[..., None], b, rgb)
    big = cv2.GaussianBlur(cv2.resize(a, None, fx=4, fy=4, interpolation=cv2.INTER_NEAREST), (0, 0), 4.2)
    big = np.clip((big - 127.5) * 2.6 + 127.5, 0, 255)
    alpha = cv2.resize(big, (a.shape[1], a.shape[0]), interpolation=cv2.INTER_AREA)
    Image.fromarray(np.dstack([out, alpha]).round().astype(np.uint8)).save(f'{D}{n}.png', optimize=False, compress_level=7)
with ThreadPoolExecutor(3) as ex:
    list(ex.map(lam, [f'{c}_{k}' for c in ('fox', 'hedgehog', 'hippo', 'monkey', 'owl') for k in ('float', 'happy') if (c, k) != ('owl', 'float')]))
