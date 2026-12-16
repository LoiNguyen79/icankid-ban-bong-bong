"""Xuất chuỗi ảnh PNG nền trong suốt cho mascot từ dữ liệu Spine 3.8.

Cách chạy (từ thư mục tools/mascot):
  .venv\\Scripts\\python xuat.py tho              # 5 ảnh mẫu đứng 1024px
  .venv\\Scripts\\python xuat.py anim [con ...]    # chuỗi khung của các animation mẫu
  .venv\\Scripts\\python xuat.py sheet            # sheet.png
  .venv\\Scripts\\python xuat.py tatca            # tất cả các bước trên
Tùy chọn: --nguon <thư mục chứa anim_*>, --ra <thư mục ra>, --bong (vẽ cả bóng đổ).
"""
import sys
import json
import math
import time
import argparse
from pathlib import Path

import numpy as np
import cv2
from PIL import Image, ImageDraw, ImageFont

from bodung import Skeleton, khung_bao_item, ve_khung, sang_png

GOC = Path(__file__).resolve().parent
RA_MAC_DINH = GOC.parents[1] / "design" / "out" / "mascot"
NGUON_MAC_DINH = Path(r"E:\Ican kid")

# tên con -> (thư mục nguồn, danh sách animation mẫu, animation + thời điểm cho ảnh mẫu)
CON = {
    "cao": ("anim_fox", "anim_fox", ["anim_voice_cao_idle_02", "anim_loading_cao_chay", "anim_running_cao_bay"],
            ("anim_voice_cao_idle_03", 0.0)),
    "cu": ("anim_owl", "anim_owl", ["mainmenu_cu_bay_idle", "anim_cu_idle"], ("anim_cu_idle", 1.0)),
    "khi": ("anim_monkey", "anim_monkey", ["anim_khi_dung_binh_thuong", "mainmenu_khi_ngoi_cuoi"],
            ("anim_khi_dung_binh_thuong", 0.0)),
    "nhim": ("anim_hodgehog", "anim_hodgehog", ["anim_nhim_idle"], ("anim_nhim_idle", 0.0)),
    "hama": ("anim_hippo", "anim_hippo", ["anim_talking_hama_vo_tay"], ("anim_talking_hama_vo_tay", 0.0)),
}
FPS = 15
CAO_TOI_DA = 384
LE = 3.0  # lề (đơn vị thế giới) khi tính khung vẽ


def nap(con, nguon):
    thu_muc_con, ten, _, _ = CON[con]
    # Cú của iCanKid luôn đội mũ; mũ nằm ở skin riêng nên phải bật.
    them = ("non/skin0_non",) if con == "cu" else ()
    return Skeleton(Path(nguon) / thu_muc_con / "export", ten, skins=them + ("skin_default", "default"))


def loc_bong(muc, sk, bong):
    if bong:
        return muc
    return [m for m in muc if sk.slots[m[0]]["name"] != "shadow"]


def khung_bao_muc(muc):
    b = None
    for (_si, att, dinh, mau, _bl) in muc:
        x0, y0, x1, y1 = khung_bao_item(att, dinh)
        b = (x0, y0, x1, y1) if b is None else (min(b[0], x0), min(b[1], y0), max(b[2], x1), max(b[3], y1))
    return b


def hop(a, b):
    if a is None:
        return b
    if b is None:
        return a
    return (min(a[0], b[0]), min(a[1], b[1]), max(a[2], b[2]), max(a[3], b[3]))


def tinh_khung(sk, ten, bong):
    dur = sk.thoi_luong(ten)
    n = max(1, int(round(dur * FPS)))
    muc_ds = [loc_bong(sk.tu_the(ten, i / FPS), sk, bong) for i in range(n)]
    b = None
    for m in muc_ds:
        b = hop(b, khung_bao_muc(m))
    return muc_ds, b


def _sang_u8_premult(canvas):
    return np.clip(canvas * 255 + 0.5, 0, 255).astype(np.uint8)


def hop_alpha_u8(a):
    ys, xs = np.nonzero(a[..., 3] > 3)
    if len(xs) == 0:
        return None
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def thu_nho_2x(p):
    """Thu nhỏ 2x trên ảnh đã nhân alpha rồi trả về RGBA thẳng uint8."""
    h, w = p.shape[:2]
    pf = p.astype(np.float32) / 255.0
    nho = cv2.resize(pf, (w // 2, h // 2), interpolation=cv2.INTER_AREA)
    return sang_png(nho)


def dung_chuoi(sk, ten, S, bong, ra_thumuc):
    muc_ds, b = tinh_khung(sk, ten, bong)
    n = len(muc_ds)
    S2 = 2 * S
    xmin, ymin, xmax, ymax = b[0] - LE, b[1] - LE, b[2] + LE, b[3] + LE
    W = int(math.ceil((xmax - xmin) * S2))
    H = int(math.ceil((ymax - ymin) * S2))
    W += W % 2
    H += H % 2
    goc = (xmin, ymax)
    anh = []
    hb = None
    for muc in muc_ds:
        c = ve_khung(muc, (W, H), S2, goc)
        u = _sang_u8_premult(c)
        anh.append(u)
        hb = hop(hb, hop_alpha_u8(u))
    x0, y0, x1, y1 = hb
    x0 = max(0, x0 - 2); y0 = max(0, y0 - 2)
    x1 = min(W, x1 + 2); y1 = min(H, y1 + 2)
    x0 -= x0 % 2; y0 -= y0 % 2
    if (x1 - x0) % 2:
        x1 += 1
    if (y1 - y0) % 2:
        y1 += 1
    x1 = min(x1, W - (W % 2)); y1 = min(y1, H - (H % 2))
    thu_muc = Path(ra_thumuc) / ten
    thu_muc.mkdir(parents=True, exist_ok=True)
    for f in thu_muc.glob("*.png"):
        f.unlink()
    for i, u in enumerate(anh):
        png = thu_nho_2x(u[y0:y1, x0:x1])
        Image.fromarray(png, "RGBA").save(thu_muc / f"{i:03d}.png", optimize=True)
    w, h = (x1 - x0) // 2, (y1 - y0) // 2
    # điểm neo = gốc thế giới (0,0) trong ảnh
    neo = [round((-goc[0] * S2 - x0) / 2, 2), round((goc[1] * S2 - y0) / 2, 2)]
    info = {"fps": FPS, "frames": int(n), "width": int(w), "height": int(h), "anchor": neo, "scale": round(S, 5)}
    (Path(ra_thumuc) / f"{ten}.json").write_text(json.dumps(info, ensure_ascii=False), encoding="utf-8")
    return info


def ty_le_con(sk, ds_anim, bong):
    hmax = 0
    for ten in ds_anim:
        _, b = tinh_khung(sk, ten, bong)
        hmax = max(hmax, b[3] - b[1] + 2 * LE)
    return min(1.0, CAO_TOI_DA / hmax), hmax


def lam_tho(con, nguon, ra, bong):
    sk = nap(con, nguon)
    ten, t = CON[con][3]
    muc = loc_bong(sk.tu_the(ten, t), sk, bong)
    muc = [m for m in muc if not sk.slots[m[0]]["name"].startswith("heart")]  # tim bay chỉ có trong animation
    b = khung_bao_muc(muc)
    cao = 1024.0
    S = cao / (b[3] - b[1])
    for _ in range(2):  # lần 2 hiệu chỉnh theo khung alpha thật
        S2 = 2 * S
        xmin, ymin, xmax, ymax = b[0] - LE, b[1] - LE, b[2] + LE, b[3] + LE
        W = int(math.ceil((xmax - xmin) * S2)); H = int(math.ceil((ymax - ymin) * S2))
        W += W % 2; H += H % 2
        c = ve_khung(muc, (W, H), S2, (xmin, ymax))
        u = _sang_u8_premult(c)
        hb = hop_alpha_u8(u)
        h_that = (hb[3] - hb[1]) / 2.0
        if abs(h_that - cao) <= 1:
            break
        S *= cao / h_that
    x0, y0, x1, y1 = hb
    x0 -= x0 % 2; y0 -= y0 % 2
    if (x1 - x0) % 2:
        x1 += 1
    if (y1 - y0) % 2:
        y1 += 1
    png = thu_nho_2x(u[y0:y1, x0:x1])
    d = Path(ra) / "tho"
    d.mkdir(parents=True, exist_ok=True)
    Image.fromarray(png, "RGBA").save(d / f"{con}.png", optimize=True)
    return png.shape[1], png.shape[0]


def lam_sheet(ra, so_khung=8, cao_hang=150):
    ra = Path(ra)
    hang = []
    for con in CON:
        for ten in CON[con][2]:
            info = json.loads((ra / con / f"{ten}.json").read_text(encoding="utf-8")) if (ra / con / f"{ten}.json").exists() else None
            if info is None:
                info = json.loads((ra / f"{ten}.json").read_text(encoding="utf-8"))
            hang.append((con, ten, info))
    try:
        font = ImageFont.truetype("arial.ttf", 15)
    except OSError:
        font = ImageFont.load_default()
    cells = []
    max_w = 0
    for con, ten, info in hang:
        n = info["frames"]
        idx = [int(round(i * n / so_khung)) % n for i in range(so_khung)]
        thu = ra / con / ten if (ra / con / ten).exists() else ra / ten
        ims = []
        for i in idx:
            im = Image.open(thu / f"{i:03d}.png").convert("RGBA")
            r = cao_hang / im.height
            ims.append(im.resize((max(1, int(im.width * r)), cao_hang), Image.LANCZOS))
        cells.append(ims)
        max_w = max(max_w, sum(i.width for i in ims) + 10 * (len(ims) + 1))
    lh = cao_hang + 30
    sheet = Image.new("RGBA", (max_w, lh * len(hang) + 10), (0x10, 0x30, 0x5E, 255))
    dr = ImageDraw.Draw(sheet)
    for r, ((con, ten, info), ims) in enumerate(zip(hang, cells)):
        y = 5 + r * lh
        dr.text((10, y + 2), f"{con}/{ten}  ({info['frames']} khung, {info['width']}x{info['height']})", fill=(255, 255, 255, 255), font=font)
        x = 10
        for im in ims:
            sheet.alpha_composite(im, (x, y + 24))
            x += im.width + 10
    sheet.convert("RGB").save(ra / "sheet.png", optimize=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("lenh", choices=["tho", "anim", "sheet", "tatca"])
    ap.add_argument("con", nargs="*")
    ap.add_argument("--nguon", default=str(NGUON_MAC_DINH))
    ap.add_argument("--ra", default=str(RA_MAC_DINH))
    ap.add_argument("--bong", action="store_true")
    a = ap.parse_args()
    ds = a.con or list(CON)
    if a.lenh in ("tho", "tatca"):
        for con in ds:
            t0 = time.time()
            w, h = lam_tho(con, a.nguon, a.ra, a.bong)
            print(f"tho/{con}.png {w}x{h} ({time.time() - t0:.1f}s)", flush=True)
    if a.lenh in ("anim", "tatca"):
        for con in ds:
            sk = nap(con, a.nguon)
            S, hmax = ty_le_con(sk, CON[con][2], a.bong)
            for ten in CON[con][2]:
                t0 = time.time()
                info = dung_chuoi(sk, ten, S, a.bong, Path(a.ra) / con)
                print(f"{con}/{ten} {info} ({time.time() - t0:.1f}s)", flush=True)
            for g in sk.bo_qua:
                print("  bo qua:", g)
    if a.lenh in ("sheet", "tatca"):
        lam_sheet(a.ra)
        print("sheet.png xong")


if __name__ == "__main__":
    main()


