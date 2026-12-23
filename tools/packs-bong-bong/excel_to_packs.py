"""Chuyển bảng Excel sang 1 file ngân hàng từ ngoài (ngan-hang-tu.json) cho Bong Bóng Giải Cứu.
Cách dùng:
  python excel_to_packs.py <file.xlsx> <file_ra.json>
"""
import base64
import io
import json
import re
import sys
import unicodedata
from pathlib import Path

MIN_ITEMS = 6
STOP = {"a", "an", "the"}
COLS = ["Khối", "Unit", "Bài", "Tên bài (Anh)", "Tên bài (Việt)", "Từ/cụm từ", "Nghĩa tiếng Việt"]
IMAGE_COL = "Hình ảnh"
SPELL_COL = "Từ để ghép chữ"
ROUNDS_COL = "Vòng chơi"
DISTRACT_COL = "Đáp án nhiễu"


def resolve_image(val, xlsx_dir: Path, default_id: str) -> str:
    s = cell(val)
    if not s:
        return default_id
    if s.startswith(("http://", "https://", "data:image/")):
        return s
    # Nếu là đường dẫn ảnh cục bộ (tuyệt đối hoặc tương đối cạnh file Excel) -> nén gọn 220x220 PNG & nhúng base64 trực tiếp vào JSON!
    p = Path(s)
    if not p.is_absolute():
        cand = xlsx_dir / p
        if cand.exists():
            p = cand
    if p.exists() and p.is_file() and p.suffix.lower() in {".png", ".jpg", ".jpeg", ".webp"}:
        try:
            from PIL import Image
            im = Image.open(p).convert("RGBA")
            im.thumbnail((220, 220), Image.Resampling.LANCZOS)
            buf = io.BytesIO()
            im.save(buf, format="PNG", optimize=True)
            b64 = base64.b64encode(buf.getvalue()).decode("ascii")
            return f"data:image/png;base64,{b64}"
        except Exception:
            raw = p.read_bytes()
            mime = "image/png" if p.suffix.lower() == ".png" else ("image/webp" if p.suffix.lower() == ".webp" else "image/jpeg")
            return f"data:{mime};base64,{base64.b64encode(raw).decode('ascii')}"
    return s


def slug(text):
    t = unicodedata.normalize("NFKD", text.replace("đ", "d").replace("Đ", "D"))
    t = "".join(c for c in t if not unicodedata.combining(c)).lower()
    return re.sub(r"[^a-z0-9]+", "-", t).strip("-")


def auto_spell(text):
    words = text.split()
    if len(words) >= 3:
        return "*"
    for w in words:
        clean = re.sub(r"[^a-z]", "", w.lower())
        if clean not in STOP and 3 <= len(clean) <= 6:
            return clean
    return None


def parse_rounds(val):
    s = str(val or "").strip()
    if not s:
        return [1, 2, 3, 4]
    nums = sorted({int(x) for x in re.findall(r"[1-4]", s)})
    return nums if nums else [1, 2, 3, 4]


def parse_distractors(val):
    s = str(val or "").strip()
    if not s:
        return []
    return [slug(p) for p in s.split(",") if slug(p)]


def cell(v):
    return "" if v is None else str(v).strip()


def to_int(v):
    s = cell(v)
    return int(float(s)) if re.fullmatch(r"\d+(\.0+)?", s) else None


def convert(xlsx, out_target):
    from openpyxl import load_workbook
    wb = load_workbook(xlsx, read_only=True, data_only=True)
    ws = wb["Từ vựng"] if "Từ vựng" in wb.sheetnames else wb.worksheets[-1]
    rows = list(ws.iter_rows(values_only=True))
    wb.close()
    head = [cell(h) for h in (rows[0] if rows else [])]
    idx = {}
    for name in COLS:
        if name not in head:
            return [f'Không thấy cột "{name}" ở hàng tiêu đề.']
        idx[name] = head.index(name)
    for opt in (IMAGE_COL, SPELL_COL, ROUNDS_COL, DISTRACT_COL):
        idx[opt] = next((i for i, h in enumerate(head) if h.startswith(opt)), None)
    xlsx_dir = Path(xlsx).resolve().parent

    lessons, errors = {}, []
    for n, r in enumerate(rows[1:], start=2):
        if not any(cell(v) for v in r):
            continue
        g = lambda k: r[idx[k]] if idx[k] is not None and idx[k] < len(r) else None
        nums = [to_int(g(k)) for k in ("Khối", "Unit", "Bài")]
        if None in nums:
            errors.append(f"Dòng {n}: Khối, Unit, Bài phải là số nguyên.")
            continue
        lessons.setdefault(tuple(nums), []).append((n, {k: g(k) for k in idx}))

    pack_list = []
    for (gr, un, le), lrows in sorted(lessons.items()):
        title = next((cell(r["Tên bài (Anh)"]) for _, r in lrows if cell(r["Tên bài (Anh)"])), f"Unit {un}")
        title_vi = next((cell(r["Tên bài (Việt)"]) for _, r in lrows if cell(r["Tên bài (Việt)"])), f"Bài {le}")
        items, seen = [], {}
        for n, r in lrows:
            text, vi = cell(r["Từ/cụm từ"]), cell(r["Nghĩa tiếng Việt"])
            iid = slug(text)
            if not iid or iid in seen:
                errors.append(f'Dòng {n}: từ "{text}" rỗng hoặc bị trùng.')
                continue
            seen[iid] = n
            sp = cell(r[SPELL_COL]) or auto_spell(text)
            img_ref = resolve_image(r.get(IMAGE_COL), xlsx_dir, iid)
            item = {
                "id": iid, "text": text, "vi": vi, "image": img_ref, "audio": iid,
                "spell": sp, "rounds": parse_rounds(r[ROUNDS_COL]),
            }
            dists = parse_distractors(r[DISTRACT_COL])
            if dists:
                item["distractors"] = dists
            items.append(item)
        if len(items) < MIN_ITEMS:
            errors.append(f"Khối {gr} Unit {un} Bài {le}: chỉ có {len(items)} từ (cần >= {MIN_ITEMS}).")
            continue
        pid = f"g{gr}-u{un:02d}-l{le:02d}"
        pack_list.append({
            "id": pid, "grade": gr, "unit": un, "lesson": le,
            "title": title, "title_vi": title_vi, "items": items,
        })

    if errors:
        return errors

    out = Path(out_target)
    if out.suffix.lower() == ".json":
        out.parent.mkdir(parents=True, exist_ok=True)
        bundle = {
            "version": 1,
            "huong_dan": "Xuất tự động từ file Excel giáo viên. Tải lại trang web (F5) để game dùng ngay.",
            "packs": pack_list,
        }
        out.write_text(json.dumps(bundle, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    else:
        out.mkdir(parents=True, exist_ok=True)
        index = []
        for pack in pack_list:
            (out / f"{pack['id']}.json").write_text(json.dumps(pack, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            index.append({k: pack[k] for k in ("id", "grade", "unit", "lesson", "title", "title_vi")})
        (out / "index.json").write_text(json.dumps({"packs": index}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return []


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("Cách dùng: python excel_to_packs.py <file.xlsx> <file_ra.json>", file=sys.stderr)
        sys.exit(2)
    errs = convert(sys.argv[1], sys.argv[2])
    if errs:
        print("\n".join(errs), file=sys.stderr)
        sys.exit(1)
    print(f"Đã cập nhật ngân hàng từ vào {sys.argv[2]}")
