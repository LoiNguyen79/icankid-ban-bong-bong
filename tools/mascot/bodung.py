"""Bộ dựng hình Spine 3.8 (JSON + atlas + PNG) tự viết bằng numpy + OpenCV.

Chỉ đọc định dạng dữ liệu, không dùng mã Spine Runtime.
Hỗ trợ: xương (mọi chế độ transform, scale, shear), slot, drawOrder, skin,
region + mesh (trọng số, deform), màu slot, timeline attachment, curve
stepped/bezier/tuyến tính, atlas xoay và có offset/orig, transform constraint,
IK 1 và 2 xương, mix timeline của IK/transform.
Chưa hỗ trợ (dữ liệu thực không dùng hoặc không cần): path constraint,
clipping, two color (chỉ lấy màu sáng), blend mode additive/multiply (có bản thô).
"""
import json
import math
import bisect
from pathlib import Path

import numpy as np
import cv2
from PIL import Image

DEG = math.pi / 180.0
RAD = 180.0 / math.pi


# --------------------------------------------------------------- atlas

def doc_atlas(duong_dan):
    """Đọc file atlas.txt, trả về (tên ảnh, {tên vùng: thông tin})."""
    dong = Path(duong_dan).read_text(encoding="utf-8").splitlines()
    ten_anh = None
    vung = {}
    cur = None
    i = 0
    # bỏ dòng trống đầu
    while i < len(dong) and not dong[i].strip():
        i += 1
    ten_anh = dong[i].strip()
    i += 1
    while i < len(dong) and ":" in dong[i]:  # size, format, filter, repeat
        i += 1
    while i < len(dong):
        s = dong[i]
        i += 1
        if not s.strip():
            continue
        if not s.startswith(" ") and ":" not in s:
            cur = {"rotate": False, "xy": (0, 0), "size": (0, 0), "orig": None, "offset": (0, 0)}
            vung[s.strip()] = cur
            continue
        k, v = [x.strip() for x in s.split(":", 1)]
        if k == "rotate":
            cur["rotate"] = v in ("true", "90")
            if v.isdigit() and v != "90" and v != "0":
                cur["rotate"] = False
        elif k in ("xy", "size", "orig", "offset"):
            cur[k] = tuple(int(float(x)) for x in v.split(","))
    for r in vung.values():
        if r["orig"] is None:
            r["orig"] = r["size"]
    return ten_anh, vung


class Atlas:
    """Giữ ảnh atlas và dựng lại ảnh gốc (orig) của từng vùng, nhân sẵn alpha."""

    def __init__(self, thu_muc, ten):
        ten_anh, self.vung = doc_atlas(Path(thu_muc) / f"{ten}.atlas.txt")
        im = Image.open(Path(thu_muc) / ten_anh).convert("RGBA")
        self.anh = np.asarray(im, dtype=np.uint8)
        self._cache = {}
        # nhận biết atlas đã nhân sẵn alpha (premultiplied): ở pixel bán trong suốt, rgb <= alpha
        a = self.anh[..., 3].astype(np.int16)
        bt = (a > 0) & (a < 255)
        mx = self.anh[..., :3].max(-1).astype(np.int16)
        self.pma = bool(bt.sum() > 0 and ((mx[bt] <= a[bt] + 2).mean() > 0.97))

    def lay(self, ten):
        """Trả về (mảng float32 RGBA đã nhân alpha cỡ orig, rộng orig, cao orig) hoặc None."""
        if ten in self._cache:
            return self._cache[ten]
        r = self.vung.get(ten)
        if r is None:
            self._cache[ten] = None
            return None
        x, y = r["xy"]
        w, h = r["size"]
        ow, oh = r["orig"]
        ox, oy = r["offset"]
        if r["rotate"]:
            cat = self.anh[y:y + w, x:x + h]  # chiếm h rộng x w cao trong atlas
            cat = np.rot90(cat, k=-1)  # xoay 90 độ theo chiều kim đồng hồ
        else:
            cat = self.anh[y:y + h, x:x + w]
        cat = cat.astype(np.float32) / 255.0
        if not self.pma:
            cat[..., :3] *= cat[..., 3:4]
        full = np.zeros((oh, ow, 4), np.float32)
        top = oh - oy - h  # offset y tính từ đáy
        full[top:top + h, ox:ox + w] = cat
        kq = (full, ow, oh)
        self._cache[ten] = kq
        return kq


# --------------------------------------------------------------- đường cong

def _bezier_y(x, c):
    c1, c2, c3, c4 = c
    lo, hi = 0.0, 1.0
    for _ in range(24):
        s = (lo + hi) * 0.5
        u = 1 - s
        bx = 3 * u * u * s * c1 + 3 * u * s * s * c3 + s ** 3
        if bx < x:
            lo = s
        else:
            hi = s
    s = (lo + hi) * 0.5
    u = 1 - s
    return 3 * u * u * s * c2 + 3 * u * s * s * c4 + s ** 3


def _doc_curve(f):
    c = f.get("curve")
    if c is None:
        return None
    if c == "stepped":
        return "stepped"
    return (float(c), float(f.get("c2", 0)), float(f.get("c3", 1)), float(f.get("c4", 1)))


class Timeline:
    """Timeline số: mỗi khung có thời gian, vector giá trị và đường cong."""

    def __init__(self, frames, keys, defaults):
        self.t = [float(f.get("time", 0)) for f in frames]
        self.v = [np.array([float(f.get(k, d)) for k, d in zip(keys, defaults)]) for f in frames]
        self.c = [_doc_curve(f) for f in frames]

    def gia_tri(self, t, xoay=False):
        ts = self.t
        if t < ts[0]:
            return None
        if t >= ts[-1]:
            return self.v[-1]
        i = bisect.bisect_right(ts, t) - 1
        c = self.c[i]
        if c == "stepped":
            return self.v[i]
        pct = (t - ts[i]) / (ts[i + 1] - ts[i])
        if c is not None:
            pct = _bezier_y(pct, c)
        a, b = self.v[i], self.v[i + 1]
        if xoay:
            d = b[0] - a[0]
            d -= (16384 - int(16384.499999999996 - d / 360.0)) * 360
            return np.array([a[0] + d * pct])
        return a + (b - a) * pct


def _hex_mau(s):
    s = s or "ffffffff"
    if len(s) == 6:
        s += "ff"
    return np.array([int(s[i:i + 2], 16) / 255.0 for i in (0, 2, 4, 6)])


# --------------------------------------------------------------- xương

class Bone:
    __slots__ = ("idx", "name", "parent", "children", "length", "x", "y", "rot", "sx", "sy",
                 "shx", "shy", "mode", "ax", "ay", "arot", "asx", "asy", "ashx", "ashy",
                 "a", "b", "c", "d", "wx", "wy", "sorted", "applied_ok")


class Skeleton:
    def __init__(self, thu_muc, ten, skins=("skin_default", "default")):
        thu_muc = Path(thu_muc)
        self.data = json.load(open(thu_muc / f"{ten}.json", encoding="utf-8"))
        d = self.data
        self.atlas = Atlas(thu_muc, ten)
        self.skins_dung = [s for s in skins]
        self.bones = []
        self.bone_theo_ten = {}
        for i, b in enumerate(d["bones"]):
            o = Bone()
            o.idx = i
            o.name = b["name"]
            o.parent = self.bone_theo_ten[b["parent"]] if "parent" in b else None
            o.children = []
            o.length = b.get("length", 0.0)
            o.x = b.get("x", 0.0); o.y = b.get("y", 0.0)
            o.rot = b.get("rotation", 0.0)
            o.sx = b.get("scaleX", 1.0); o.sy = b.get("scaleY", 1.0)
            o.shx = b.get("shearX", 0.0); o.shy = b.get("shearY", 0.0)
            o.mode = b.get("transform", "normal")
            o.a = o.b = o.c = o.d = o.wx = o.wy = 0.0
            o.applied_ok = True
            if o.parent is not None:
                o.parent.children.append(o)
            self.bones.append(o)
            self.bone_theo_ten[o.name] = o
        # slot
        self.slots = d["slots"]
        self.slot_idx = {s["name"]: i for i, s in enumerate(self.slots)}
        self.slot_bone = [self.bone_theo_ten[s["bone"]] for s in self.slots]
        self.slot_mau0 = [_hex_mau(s.get("color")) for s in self.slots]
        self.slot_blend = [s.get("blend", "normal") for s in self.slots]
        self.slot_att0 = [s.get("attachment") for s in self.slots]
        # skin
        self.skin = {s["name"]: s["attachments"] for s in d["skins"]}
        self._att = {}
        # constraint
        self.ik = [dict(c) for c in d.get("ik", [])]
        self.tc = [dict(c) for c in d.get("transform", [])]
        self.path = d.get("path", [])
        ds = []
        for i, c in enumerate(self.ik):
            ds.append((c.get("order", 0), 0, i))
        for i, c in enumerate(self.tc):
            ds.append((c.get("order", 0), 1, i))
        # thứ tự: theo trường order (Spine 3.8 dùng order làm chỉ số duy nhất)
        n = len(ds) + len(self.path)
        thutu = []
        for k in range(n):
            for (o, loai, i) in ds:
                if o == k:
                    thutu.append((loai, i))
        # trường hợp order bị trùng hoặc thiếu: thêm phần còn lại theo thứ tự khai báo
        da = set(thutu)
        for (o, loai, i) in sorted(ds):
            if (loai, i) not in da:
                thutu.append((loai, i))
        self.thu_tu_rb = thutu
        self.bo_qua = []
        if self.path:
            self.bo_qua.append("path constraint (%d): %s" % (len(self.path), ",".join(p["name"] for p in self.path)))
        for c in self.ik:
            c["bones_o"] = [self.bone_theo_ten[x] for x in c["bones"]]
            c["target_o"] = self.bone_theo_ten[c["target"]]
            c["mix"] = c.get("mix", 1.0)
            c["bend"] = 1 if c.get("bendPositive", True) else -1
        for c in self.tc:
            c["bones_o"] = [self.bone_theo_ten[x] for x in c["bones"]]
            c["target_o"] = self.bone_theo_ten[c["target"]]
            c["mixes"] = np.array([c.get("rotateMix", 1.0), c.get("translateMix", 1.0),
                                   c.get("scaleMix", 1.0), c.get("shearMix", 1.0)])
        self._xay_cache_cap_nhat()
        self.setup_draw_order = list(range(len(self.slots)))

    # ---- thứ tự cập nhật (thuật toán sắp xếp bộ nhớ đệm của Spine)
    def _xay_cache_cap_nhat(self):
        for b in self.bones:
            b.sorted = False
        cache = []

        def sort_bone(b):
            if b.sorted:
                return
            if b.parent is not None:
                sort_bone(b.parent)
            b.sorted = True
            cache.append(("b", b))

        def sort_reset(ds):
            for b in ds:
                if b.sorted:
                    sort_reset(b.children)
                b.sorted = False

        for loai, i in self.thu_tu_rb:
            if loai == 0:
                c = self.ik[i]
                sort_bone(c["target_o"])
                ds = c["bones_o"]
                sort_bone(ds[0])
                if len(ds) > 1:
                    sort_bone(ds[-1])
                cache.append(("ik", c))
                sort_reset(ds[0].children)
                ds[-1].sorted = True
            else:
                c = self.tc[i]
                sort_bone(c["target_o"])
                for b in c["bones_o"]:
                    sort_bone(b)
                cache.append(("tc", c))
                for b in c["bones_o"]:
                    sort_reset(b.children)
                for b in c["bones_o"]:
                    b.sorted = True
        for b in self.bones:
            sort_bone(b)
        self.cache = cache

    # ---- attachment
    def tim_att(self, slot_i, ten):
        """Tìm attachment theo skin đang dùng (skin trước ưu tiên hơn)."""
        if ten is None:
            return None
        key = (slot_i, ten)
        if key in self._att:
            return self._att[key]
        kq = None
        sname = self.slots[slot_i]["name"]
        for sk in self.skins_dung:
            m = self.skin.get(sk, {}).get(sname, {})
            if ten in m:
                kq = self._tao_att(sk, sname, ten, m[ten])
                break
        self._att[key] = kq
        return kq

    def _tao_att(self, skin, slot, ten, a):
        loai = a.get("type", "region")
        if loai not in ("region", "mesh"):
            return None
        o = {"loai": loai, "skin": skin, "slot": slot, "ten": ten}
        ten_vung = a.get("path", a.get("name", ten))
        tex = self.atlas.lay(ten_vung)
        if tex is None:
            return None
        o["tex"], o["ow"], o["oh"] = tex
        mau = _hex_mau(a.get("color"))
        o["mau"] = mau
        if loai == "region":
            w, h = a["width"], a["height"]
            sx, sy = a.get("scaleX", 1.0), a.get("scaleY", 1.0)
            r = a.get("rotation", 0.0) * DEG
            x, y = a.get("x", 0.0), a.get("y", 0.0)
            goc = np.array([[-w / 2, -h / 2], [-w / 2, h / 2], [w / 2, h / 2], [w / 2, -h / 2]]) * [sx, sy]
            cs, sn = math.cos(r), math.sin(r)
            loc = np.stack([goc[:, 0] * cs - goc[:, 1] * sn + x, goc[:, 0] * sn + goc[:, 1] * cs + y], 1)
            o["vloc"] = loc
            o["uv"] = np.array([[0, o["oh"]], [0, 0], [o["ow"], 0], [o["ow"], o["oh"]]], np.float32)
            o["tri"] = np.array([[0, 1, 2], [2, 3, 0]])
            o["co_trong_so"] = False
            o["nv"] = 4
        else:
            uvs = np.array(a["uvs"], np.float32).reshape(-1, 2)
            uvs[:, 0] *= o["ow"]
            uvs[:, 1] *= o["oh"]
            o["uv"] = uvs
            o["tri"] = np.array(a["triangles"], int).reshape(-1, 3)
            o["nv"] = len(uvs)
            vs = a["vertices"]
            if len(vs) == len(a["uvs"]):
                o["vloc"] = np.array(vs, float).reshape(-1, 2)
                o["co_trong_so"] = False
            else:
                vi, bi, lx, ly, wt = [], [], [], [], []
                i = 0
                v = 0
                while i < len(vs):
                    n = int(vs[i]); i += 1
                    for _ in range(n):
                        vi.append(v); bi.append(int(vs[i]))
                        lx.append(vs[i + 1]); ly.append(vs[i + 2]); wt.append(vs[i + 3])
                        i += 4
                    v += 1
                o["co_trong_so"] = True
                o["vi"] = np.array(vi); o["bi"] = np.array(bi)
                o["loc_w"] = np.stack([lx, ly], 1).astype(float)
                o["wt"] = np.array(wt, float)
        # ô alpha thực của ảnh (để tính khung bao)
        al = o["tex"][..., 3]
        ys, xs = np.nonzero(al > 0.02)
        o["hop_anpha"] = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1) if len(xs) else None
        return o

    # ---- tư thế
    def dat_setup(self):
        for b in self.bones:
            b.ax, b.ay, b.arot, b.asx, b.asy, b.ashx, b.ashy = b.x, b.y, b.rot, b.sx, b.sy, b.shx, b.shy

    def cap_nhat_the_gioi(self, b, x, y, rot, sx, sy, shx, shy):
        b.ax, b.ay, b.arot, b.asx, b.asy, b.ashx, b.ashy = x, y, rot, sx, sy, shx, shy
        b.applied_ok = True
        p = b.parent
        rx = (rot + shx) * DEG
        ry = (rot + 90 + shy) * DEG
        if p is None:
            b.a = math.cos(rx) * sx; b.b = math.cos(ry) * sy
            b.c = math.sin(rx) * sx; b.d = math.sin(ry) * sy
            b.wx = x; b.wy = y
            return
        pa, pb, pc, pd = p.a, p.b, p.c, p.d
        b.wx = pa * x + pb * y + p.wx
        b.wy = pc * x + pd * y + p.wy
        m = b.mode
        if m == "normal":
            la = math.cos(rx) * sx; lb = math.cos(ry) * sy
            lc = math.sin(rx) * sx; ld = math.sin(ry) * sy
            b.a = pa * la + pb * lc; b.b = pa * lb + pb * ld
            b.c = pc * la + pd * lc; b.d = pc * lb + pd * ld
        elif m == "onlyTranslation":
            b.a = math.cos(rx) * sx; b.b = math.cos(ry) * sy
            b.c = math.sin(rx) * sx; b.d = math.sin(ry) * sy
        elif m == "noRotationOrReflection":
            s = pa * pa + pc * pc
            if s > 0.0001:
                s = abs(pa * pd - pb * pc) / s
                pb = pc * s
                pd = pa * s
                prx = math.atan2(pc, pa) * RAD
            else:
                pa = 0.0
                pc = 0.0
                prx = 90 - math.atan2(pd, pb) * RAD
            rxx = (rot + shx - prx) * DEG
            ryy = (rot + shy - prx + 90) * DEG
            la = math.cos(rxx) * sx; lb = math.cos(ryy) * sy
            lc = math.sin(rxx) * sx; ld = math.sin(ryy) * sy
            b.a = pa * la + pb * lc; b.b = pa * lb + pb * ld
            b.c = pc * la + pd * lc; b.d = pc * lb + pd * ld
        else:  # noScale, noScaleOrReflection
            r = rot * DEG
            cs, sn = math.cos(r), math.sin(r)
            za = pa * cs + pb * sn
            zc = pc * cs + pd * sn
            s = math.sqrt(za * za + zc * zc)
            if s > 0.00001:
                s = 1 / s
            za *= s; zc *= s
            s = math.sqrt(za * za + zc * zc)
            if m == "noScale" and (pa * pd - pb * pc < 0):
                s = -s
            r2 = math.pi / 2 + math.atan2(zc, za)
            zb = math.cos(r2) * s
            zd = math.sin(r2) * s
            sxr = shx * DEG
            syr = (90 + shy) * DEG
            la = math.cos(sxr) * sx; lb = math.cos(syr) * sy
            lc = math.sin(sxr) * sx; ld = math.sin(syr) * sy
            b.a = za * la + zb * lc; b.b = za * lb + zb * ld
            b.c = zc * la + zd * lc; b.d = zc * lb + zd * ld

    def cap_nhat_applied(self, b):
        """Tính lại giá trị local (applied) từ ma trận thế giới."""
        b.applied_ok = True
        p = b.parent
        if p is None:
            b.ax = b.wx; b.ay = b.wy
            b.arot = math.atan2(b.c, b.a) * RAD
            b.asx = math.sqrt(b.a * b.a + b.c * b.c)
            b.asy = math.sqrt(b.b * b.b + b.d * b.d)
            b.ashx = 0.0
            b.ashy = math.atan2(b.a * b.b + b.c * b.d, b.a * b.d - b.b * b.c) * RAD
            return
        pid = 1.0 / (p.a * p.d - p.b * p.c)
        dx = b.wx - p.wx; dy = b.wy - p.wy
        b.ax = dx * p.d * pid - dy * p.b * pid
        b.ay = dy * p.a * pid - dx * p.c * pid
        ia = pid * p.d; id_ = pid * p.a; ib = pid * p.b; ic = pid * p.c
        ra = ia * b.a - ib * b.c
        rb = ia * b.b - ib * b.d
        rc = id_ * b.c - ic * b.a
        rd = id_ * b.d - ic * b.b
        b.ashx = 0.0
        b.asx = math.sqrt(ra * ra + rc * rc)
        if b.asx > 0.0001:
            det = ra * rd - rb * rc
            b.asy = det / b.asx
            b.ashy = math.atan2(ra * rb + rc * rd, det) * RAD
            b.arot = math.atan2(rc, ra) * RAD
        else:
            b.asx = 0.0
            b.asy = math.sqrt(rb * rb + rd * rd)
            b.ashy = 0.0
            b.arot = 90 - math.atan2(rd, rb) * RAD

    # ---- IK
    def _ik1(self, b, tx_w, ty_w, nen, gian, deu, alpha):
        if not b.applied_ok:
            self.cap_nhat_applied(b)
        p = b.parent
        pa, pb, pc, pd = p.a, p.b, p.c, p.d
        rik = -b.ashx - b.arot
        if b.mode == "onlyTranslation":
            tx = tx_w - b.wx; ty = ty_w - b.wy
        else:
            if b.mode == "noRotationOrReflection":
                rik += math.atan2(pc, pa) * RAD
                ps = abs(pa * pd - pb * pc) / (pa * pa + pc * pc)
                pb = -pc * ps
                pd = pa * ps
            x = tx_w - p.wx; y = ty_w - p.wy
            det = pa * pd - pb * pc
            tx = (x * pd - y * pb) / det - b.ax
            ty = (y * pa - x * pc) / det - b.ay
        rik += math.atan2(ty, tx) * RAD
        if b.asx < 0:
            rik += 180
        if rik > 180:
            rik -= 360
        elif rik < -180:
            rik += 360
        sx, sy = b.asx, b.asy
        if nen or gian:
            if b.mode in ("noScale", "noScaleOrReflection"):
                tx = tx_w - b.wx; ty = ty_w - b.wy
            bl = b.length * sx
            dd = math.sqrt(tx * tx + ty * ty)
            if ((nen and dd < bl) or (gian and dd > bl)) and bl > 0.0001:
                s = (dd / bl - 1) * alpha + 1
                sx *= s
                if deu:
                    sy *= s
        self.cap_nhat_the_gioi(b, b.ax, b.ay, b.arot + rik * alpha, sx, sy, b.ashx, b.ashy)

    def _ik2(self, par, chi, tx_w, ty_w, bend, gian, alpha):
        if alpha == 0:
            self.cap_nhat_the_gioi(chi, chi.x, chi.y, chi.rot, chi.sx, chi.sy, chi.shx, chi.shy)
            return
        if not par.applied_ok:
            self.cap_nhat_applied(par)
        if not chi.applied_ok:
            self.cap_nhat_applied(chi)
        px, py = par.ax, par.ay
        psx = par.asx; sx = psx
        psy = par.asy
        csx = chi.asx
        if psx < 0:
            psx = -psx; os1 = 180; s2 = -1
        else:
            os1 = 0; s2 = 1
        if psy < 0:
            psy = -psy; s2 = -s2
        if csx < 0:
            csx = -csx; os2 = 180
        else:
            os2 = 0
        cx = chi.ax
        a, b, c, d = par.a, par.b, par.c, par.d
        u = abs(psx - psy) <= 0.0001
        if not u:
            cy = 0.0
            cwx = a * cx + par.wx
            cwy = c * cx + par.wy
        else:
            cy = chi.ay
            cwx = a * cx + b * cy + par.wx
            cwy = c * cx + d * cy + par.wy
        pp = par.parent
        a, b, c, d = pp.a, pp.b, pp.c, pp.d
        id_ = 1.0 / (a * d - b * c)
        x = tx_w - pp.wx; y = ty_w - pp.wy
        tx = (x * d - y * b) * id_ - px
        ty = (y * a - x * c) * id_ - py
        x = cwx - pp.wx; y = cwy - pp.wy
        dx = (x * d - y * b) * id_ - px
        dy = (y * a - x * c) * id_ - py
        l1 = math.sqrt(dx * dx + dy * dy)
        l2 = chi.length * csx
        if l1 < 0.0001:
            self._ik1(par, tx_w, ty_w, False, gian, False, alpha)
            self.cap_nhat_the_gioi(chi, cx, cy, 0, chi.asx, chi.asy, chi.ashx, chi.ashy)
            return
        dd = tx * tx + ty * ty
        ok = False
        if u:
            l2 *= psx
            cs = (dd - l1 * l1 - l2 * l2) / (2 * l1 * l2)
            if cs < -1:
                cs = -1
            elif cs > 1:
                cs = 1
                if gian:
                    sx *= (math.sqrt(dd) / (l1 + l2) - 1) * alpha + 1
            a2 = math.acos(cs) * bend
            a = l1 + l2 * cs
            b = l2 * math.sin(a2)
            a1 = math.atan2(ty * a - tx * b, tx * a + ty * b)
        else:
            a = psx * l2
            b = psy * l2
            aa = a * a; bb = b * b; ll = l1 * l1
            ta = math.atan2(ty, tx)
            c = bb * ll + aa * dd - aa * bb
            c1 = -2 * bb * l1
            c2 = bb - aa
            dsc = c1 * c1 - 4 * c2 * c
            if dsc >= 0:
                q = math.sqrt(dsc)
                if c1 < 0:
                    q = -q
                q = -(c1 + q) / 2
                r0 = q / c2
                r1 = c / q
                r = r0 if abs(r0) < abs(r1) else r1
                if dd - r * r >= 0:
                    y = math.sqrt(dd - r * r) * bend
                    a1 = ta - math.atan2(y, r)
                    a2 = math.atan2(y / psy, (r - l1) / psx)
                    ok = True
            if not ok:
                min_a = math.pi; min_x = l1 - a; min_d = min_x * min_x; min_y = 0.0
                max_a = 0.0; max_x = l1 + a; max_d = max_x * max_x; max_y = 0.0
                c = -a * l1 / (aa - bb)
                if -1 <= c <= 1:
                    c = math.acos(c)
                    x = a * math.cos(c) + l1
                    y = b * math.sin(c)
                    dq = x * x + y * y
                    if dq < min_d:
                        min_a = c; min_d = dq; min_x = x; min_y = y
                    if dq > max_d:
                        max_a = c; max_d = dq; max_x = x; max_y = y
                if dd <= (min_d + max_d) / 2:
                    a1 = ta - math.atan2(min_y * bend, min_x)
                    a2 = min_a * bend
                else:
                    a1 = ta - math.atan2(max_y * bend, max_x)
                    a2 = max_a * bend
        os_ = math.atan2(cy, cx) * s2
        rot = par.arot
        a1 = (a1 - os_) * RAD + os1 - rot
        if a1 > 180:
            a1 -= 360
        elif a1 < -180:
            a1 += 360
        self.cap_nhat_the_gioi(par, px, py, rot + a1 * alpha, sx, par.asy, 0, 0)
        rot = chi.arot
        a2 = ((a2 + os_) * RAD - chi.ashx) * s2 + os2 - rot
        if a2 > 180:
            a2 -= 360
        elif a2 < -180:
            a2 += 360
        self.cap_nhat_the_gioi(chi, cx, cy, rot + a2 * alpha, chi.asx, chi.asy, chi.ashx, chi.ashy)

    def _ap_ik(self, c, mix, bend):
        if mix == 0:
            return
        t = c["target_o"]
        bs = c["bones_o"]
        if len(bs) == 1:
            self._ik1(bs[0], t.wx, t.wy, c.get("compress", False), c.get("stretch", False), c.get("uniform", False), mix)
        else:
            self._ik2(bs[0], bs[1], t.wx, t.wy, bend, c.get("stretch", False), mix)

    # ---- transform constraint (không gian thế giới, tuyệt đối)
    def _ap_tc(self, c, mixes):
        mr, mt, ms, msh = mixes
        if mr == 0 and mt == 0 and ms == 0 and msh == 0:
            return
        t = c["target_o"]
        ta, tb, tc_, td = t.a, t.b, t.c, t.d
        refl = DEG if ta * td - tb * tc_ > 0 else -DEG
        off_rot = c.get("rotation", 0.0) * refl
        off_shy = c.get("shearY", 0.0) * refl
        for b in c["bones_o"]:
            sua = False
            if mr != 0:
                a, bb, cc, d = b.a, b.b, b.c, b.d
                r = math.atan2(tc_, ta) - math.atan2(cc, a) + off_rot
                if r > math.pi:
                    r -= 2 * math.pi
                elif r < -math.pi:
                    r += 2 * math.pi
                r *= mr
                cs, sn = math.cos(r), math.sin(r)
                b.a = cs * a - sn * cc
                b.b = cs * bb - sn * d
                b.c = sn * a + cs * cc
                b.d = sn * bb + cs * d
                sua = True
            if mt != 0:
                ox, oy = c.get("x", 0.0), c.get("y", 0.0)
                tx = ox * ta + oy * tb + t.wx
                ty = ox * tc_ + oy * td + t.wy
                b.wx += (tx - b.wx) * mt
                b.wy += (ty - b.wy) * mt
                sua = True
            if ms > 0:
                s = math.sqrt(b.a * b.a + b.c * b.c)
                ts = math.sqrt(ta * ta + tc_ * tc_)
                if s > 0.00001:
                    s = (s + (ts - s + c.get("scaleX", 0.0)) * ms) / s
                b.a *= s; b.c *= s
                s = math.sqrt(b.b * b.b + b.d * b.d)
                ts = math.sqrt(tb * tb + td * td)
                if s > 0.00001:
                    s = (s + (ts - s + c.get("scaleY", 0.0)) * ms) / s
                b.b *= s; b.d *= s
                sua = True
            if msh > 0:
                bb, d = b.b, b.d
                by = math.atan2(d, bb)
                r = math.atan2(td, tb) - math.atan2(tc_, ta) - (by - math.atan2(b.c, b.a))
                if r > math.pi:
                    r -= 2 * math.pi
                elif r < -math.pi:
                    r += 2 * math.pi
                r = by + (r + off_shy) * msh
                s = math.sqrt(bb * bb + d * d)
                b.b = math.cos(r) * s
                b.d = math.sin(r) * s
                sua = True
            if sua:
                b.applied_ok = False

    # ---- tư thế theo animation
    def thoi_luong(self, ten_anim):
        an = self.data["animations"][ten_anim]
        m = 0.0

        def quet(o):
            nonlocal m
            if isinstance(o, dict):
                if "time" in o:
                    m = max(m, float(o["time"]))
                for v in o.values():
                    quet(v)
            elif isinstance(o, list):
                for v in o:
                    quet(v)
        quet(an)
        return m

    def _nap_anim(self, ten_anim):
        if not hasattr(self, "_anim_cache"):
            self._anim_cache = {}
        if ten_anim in self._anim_cache:
            return self._anim_cache[ten_anim]
        an = self.data["animations"][ten_anim]
        A = {"bone": {}, "slot": {}, "ik": {}, "tc": {}, "deform": {}, "draw": None}
        for ten, tls in an.get("bones", {}).items():
            if ten not in self.bone_theo_ten:
                continue
            d = {}
            if "rotate" in tls:
                d["rotate"] = Timeline(tls["rotate"], ["angle"], [0.0])
            if "translate" in tls:
                d["translate"] = Timeline(tls["translate"], ["x", "y"], [0.0, 0.0])
            if "scale" in tls:
                d["scale"] = Timeline(tls["scale"], ["x", "y"], [1.0, 1.0])
            if "shear" in tls:
                d["shear"] = Timeline(tls["shear"], ["x", "y"], [0.0, 0.0])
            A["bone"][self.bone_theo_ten[ten].idx] = d
        for ten, tls in an.get("slots", {}).items():
            si = self.slot_idx.get(ten)
            if si is None:
                continue
            d = {}
            if "attachment" in tls:
                fr = tls["attachment"]
                d["attachment"] = ([float(f.get("time", 0)) for f in fr], [f.get("name") for f in fr])
            col = tls.get("color")
            if col is None and "twoColor" in tls:
                col = [dict(f, color=f.get("light")) for f in tls["twoColor"]]
            if col:
                tl = Timeline([{"time": f.get("time", 0)} for f in col], [], [])
                tl.v = [_hex_mau(f.get("color")) for f in col]
                tl.c = [_doc_curve(f) for f in col]
                d["color"] = tl
            A["slot"][si] = d
        for ten, fr in an.get("ik", {}).items():
            tl = Timeline(fr, ["mix"], [1.0])
            A["ik"][ten] = (tl, [float(f.get("time", 0)) for f in fr], [1 if f.get("bendPositive", True) else -1 for f in fr])
        for ten, fr in an.get("transform", {}).items():
            A["tc"][ten] = Timeline(fr, ["rotateMix", "translateMix", "scaleMix", "shearMix"], [1.0, 1.0, 1.0, 1.0])
        # deform: {skin: {slot: {att: frames}}}
        for sk, ms in an.get("deform", {}).items():
            for sl, atts in ms.items():
                for at, fr in atts.items():
                    A["deform"][(sk, sl, at)] = fr
        if "drawOrder" in an or "draworder" in an:
            fr = an.get("drawOrder", an.get("draworder"))
            A["draw"] = ([float(f.get("time", 0)) for f in fr], [f.get("offsets") for f in fr])
        self._anim_cache[ten_anim] = A
        return A

    def _deform_gia_tri(self, att, fr, t):
        n = (len(att["vi"]) if att["co_trong_so"] else att["nv"]) * 2
        ts = [float(f.get("time", 0)) for f in fr]
        if t < ts[0]:
            return None

        def mang(f):
            v = np.zeros(n)
            vs = f.get("vertices")
            if vs:
                o = f.get("offset", 0)
                v[o:o + len(vs)] = vs
            return v
        if t >= ts[-1]:
            return mang(fr[-1])
        i = bisect.bisect_right(ts, t) - 1
        c = _doc_curve(fr[i])
        a = mang(fr[i])
        if c == "stepped":
            return a
        pct = (t - ts[i]) / (ts[i + 1] - ts[i])
        if c is not None:
            pct = _bezier_y(pct, c)
        b = mang(fr[i + 1])
        return a + (b - a) * pct

    def tu_the(self, ten_anim, t):
        """Đặt tư thế tại thời điểm t; trả về danh sách vẽ [(slot, att, đỉnh thế giới, màu, blend)]."""
        A = self._nap_anim(ten_anim) if ten_anim else {"bone": {}, "slot": {}, "ik": {}, "tc": {}, "deform": {}, "draw": None}
        # xương: lấy pose gốc rồi áp timeline
        loc = {}
        for b in self.bones:
            x, y, rot, sx, sy, shx, shy = b.x, b.y, b.rot, b.sx, b.sy, b.shx, b.shy
            tl = A["bone"].get(b.idx)
            if tl:
                if "rotate" in tl:
                    v = tl["rotate"].gia_tri(t, xoay=True)
                    if v is not None:
                        rot = b.rot + v[0]
                if "translate" in tl:
                    v = tl["translate"].gia_tri(t)
                    if v is not None:
                        x = b.x + v[0]; y = b.y + v[1]
                if "scale" in tl:
                    v = tl["scale"].gia_tri(t)
                    if v is not None:
                        sx = b.sx * v[0]; sy = b.sy * v[1]
                if "shear" in tl:
                    v = tl["shear"].gia_tri(t)
                    if v is not None:
                        shx = b.shx + v[0]; shy = b.shy + v[1]
            loc[b.idx] = (x, y, rot, sx, sy, shx, shy)
        # mix của constraint
        mix_ik = {}
        for c in self.ik:
            m, bend = c["mix"], c["bend"]
            if c["name"] in A["ik"]:
                tl, ts, bs = A["ik"][c["name"]]
                v = tl.gia_tri(t)
                if v is not None:
                    m = v[0]
                    i = max(0, bisect.bisect_right(ts, t) - 1)
                    bend = bs[i]
            mix_ik[c["name"]] = (m, bend)
        mix_tc = {}
        for c in self.tc:
            m = c["mixes"]
            if c["name"] in A["tc"]:
                v = A["tc"][c["name"]].gia_tri(t)
                if v is not None:
                    m = v
            mix_tc[c["name"]] = m
        for loai, o in self.cache:
            if loai == "b":
                self.cap_nhat_the_gioi(o, *loc[o.idx])
            elif loai == "ik":
                m, bend = mix_ik[o["name"]]
                self._ap_ik(o, m, bend)
            else:
                self._ap_tc(o, mix_tc[o["name"]])
        M = np.array([[b.a, b.b, b.c, b.d, b.wx, b.wy] for b in self.bones])
        # thứ tự vẽ
        thu_tu = list(range(len(self.slots)))
        if A["draw"]:
            ts, ofs = A["draw"]
            if t >= ts[0]:
                i = bisect.bisect_right(ts, t) - 1
                if ofs[i]:
                    n = len(self.slots)
                    dr = [-1] * n
                    unch = []
                    org = 0
                    for o in ofs[i]:
                        si = self.slot_idx[o["slot"]]
                        while org != si:
                            unch.append(org); org += 1
                        dr[org + o.get("offset", 0)] = org
                        org += 1
                    while org < n:
                        unch.append(org); org += 1
                    for k in range(n - 1, -1, -1):
                        if dr[k] == -1:
                            dr[k] = unch.pop()
                    thu_tu = dr
        # attachment + màu của slot
        kq = []
        for si in thu_tu:
            sl = A["slot"].get(si, {})
            ten_att = self.slot_att0[si]
            if "attachment" in sl:
                ts, ns = sl["attachment"]
                if t >= ts[0]:
                    ten_att = ns[bisect.bisect_right(ts, t) - 1]
            mau = self.slot_mau0[si]
            if "color" in sl:
                v = sl["color"].gia_tri(t)
                if v is not None:
                    mau = v
            att = self.tim_att(si, ten_att)
            if att is None or mau[3] <= 0.001:
                continue
            kq.append((si, att, self._dinh_the_gioi(att, M, si, A, t), mau * att["mau"], self.slot_blend[si]))
        return kq

    def _dinh_the_gioi(self, att, M, si, A, t):
        dl = None
        fr = A["deform"].get((att["skin"], att["slot"], att["ten"]))
        if fr and att["loai"] == "mesh":
            dl = self._deform_gia_tri(att, fr, t)
        if att["loai"] == "region" or not att["co_trong_so"]:
            v = att["vloc"]
            if dl is not None:
                v = v + dl.reshape(-1, 2)
            m = M[self.slot_bone[si].idx]
            return np.stack([m[0] * v[:, 0] + m[1] * v[:, 1] + m[4], m[2] * v[:, 0] + m[3] * v[:, 1] + m[5]], 1)
        loc = att["loc_w"]
        if dl is not None:
            loc = loc + dl.reshape(-1, 2)
        m = M[att["bi"]]
        wx = (m[:, 0] * loc[:, 0] + m[:, 1] * loc[:, 1] + m[:, 4]) * att["wt"]
        wy = (m[:, 2] * loc[:, 0] + m[:, 3] * loc[:, 1] + m[:, 5]) * att["wt"]
        out = np.zeros((att["nv"], 2))
        np.add.at(out[:, 0], att["vi"], wx)
        np.add.at(out[:, 1], att["vi"], wy)
        return out


# --------------------------------------------------------------- vẽ

def khung_bao_item(att, dinh):
    """Khung bao (xmin,ymin,xmax,ymax) trong thế giới của một mục vẽ."""
    if att["loai"] == "region" and att["hop_anpha"] is not None:
        x0, y0, x1, y1 = att["hop_anpha"]
        ow, oh = att["ow"], att["oh"]
        # nội suy song tuyến từ 4 góc (BL, UL, UR, BR) theo (u, v)
        BL, UL, UR, BR = dinh
        pts = []
        for (u, v) in ((x0, y0), (x1, y0), (x1, y1), (x0, y1)):
            fu, fv = u / ow, v / oh
            top = UL + (UR - UL) * fu
            bot = BL + (BR - BL) * fu
            pts.append(top + (bot - top) * fv)
        pts = np.array(pts)
        return pts[:, 0].min(), pts[:, 1].min(), pts[:, 0].max(), pts[:, 1].max()
    return dinh[:, 0].min(), dinh[:, 1].min(), dinh[:, 0].max(), dinh[:, 1].max()


def ve_khung(muc, kich_thuoc, ty_le, goc):
    """Dựng danh sách mục vẽ thành ảnh float32 RGBA đã nhân alpha.

    kich_thuoc = (rộng, cao) pixel; ty_le = pixel / đơn vị thế giới;
    goc = (xmin, ymax) thế giới tương ứng pixel (0,0) (trục y thế giới hướng lên).
    """
    W, H = kich_thuoc
    canvas = np.zeros((H, W, 4), np.float32)
    for (si, att, dinh, mau, blend) in muc:
        px = np.empty_like(dinh)
        px[:, 0] = (dinh[:, 0] - goc[0]) * ty_le
        px[:, 1] = (goc[1] - dinh[:, 1]) * ty_le
        x0 = max(int(math.floor(px[:, 0].min())) - 1, 0)
        y0 = max(int(math.floor(px[:, 1].min())) - 1, 0)
        x1 = min(int(math.ceil(px[:, 0].max())) + 2, W)
        y1 = min(int(math.ceil(px[:, 1].max())) + 2, H)
        if x1 <= x0 or y1 <= y0:
            continue
        bw, bh = x1 - x0, y1 - y0
        lop = np.zeros((bh, bw, 4), np.float32)
        tex = att["tex"]
        uv = att["uv"] - 0.5
        pl = px - [x0, y0]
        for tri in att["tri"]:
            d = pl[tri].astype(np.float32)
            s = uv[tri].astype(np.float32)
            bx0 = max(int(math.floor(d[:, 0].min())) - 1, 0)
            by0 = max(int(math.floor(d[:, 1].min())) - 1, 0)
            bx1 = min(int(math.ceil(d[:, 0].max())) + 2, bw)
            by1 = min(int(math.ceil(d[:, 1].max())) + 2, bh)
            if bx1 <= bx0 or by1 <= by0:
                continue
            dd = d - [bx0, by0]
            # kiểm tra tam giác suy biến
            dien_tich = abs((dd[1, 0] - dd[0, 0]) * (dd[2, 1] - dd[0, 1]) - (dd[2, 0] - dd[0, 0]) * (dd[1, 1] - dd[0, 1]))
            if dien_tich < 1e-3:
                continue
            Mt = cv2.getAffineTransform(s, dd.astype(np.float32))
            w = cv2.warpAffine(tex, Mt, (bx1 - bx0, by1 - by0), flags=cv2.INTER_LINEAR,
                               borderMode=cv2.BORDER_CONSTANT, borderValue=0)
            mask = np.zeros((by1 - by0, bx1 - bx0), np.uint8)
            cv2.fillConvexPoly(mask, np.round(dd * 16).astype(np.int32), 255, lineType=cv2.LINE_8, shift=4)
            sub = lop[by0:by1, bx0:bx1]
            m = mask > 0
            sub[m] = w[m]
        # tô màu
        lop[..., :3] *= (mau[:3] * mau[3]).astype(np.float32)
        lop[..., 3] *= np.float32(mau[3])
        dst = canvas[y0:y1, x0:x1]
        if blend == "additive":
            dst[..., :3] += lop[..., :3]
            dst[..., 3] = np.maximum(dst[..., 3], lop[..., 3])
        elif blend == "multiply":
            dst[..., :3] = dst[..., :3] * lop[..., :3] + lop[..., :3] * (1 - dst[..., 3:4]) + dst[..., :3] * (1 - lop[..., 3:4]) * 0
        else:
            dst[:] = lop + dst * (1 - lop[..., 3:4])
    return canvas


def sang_png(canvas):
    """Float premult RGBA -> mảng uint8 RGBA thẳng (không quầng đen)."""
    a = canvas[..., 3:4]
    rgb = np.where(a > 1e-4, canvas[..., :3] / np.maximum(a, 1e-4), 0)
    out = np.concatenate([np.clip(rgb, 0, 1), np.clip(a, 0, 1)], -1)
    return (out * 255 + 0.5).astype(np.uint8)
