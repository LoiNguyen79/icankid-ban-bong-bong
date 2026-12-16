"""Chuyển Excel thành gói từ: python excel_to_packs.py <file.xlsx> <thư mục ra>"""
import json
import re
import sys
import unicodedata
from pathlib import Path

PACK_SIZE = 10
MIN_SPELL = 4
STOP = {"a", "an", "the"}
COLS = ["Khối", "Unit", "Bài", "Tên bài (Anh)", "Tên bài (Việt)", "Từ/cụm từ", "Nghĩa tiếng Việt"]
SPELL_COL = "Từ để ghép chữ"


def slug(text):
    t = unicodedata.normalize("NFKD", text.replace("đ", "d").replace("Đ", "D"))
    t = "".join(c for c in t if not unicodedata.combining(c)).lower()
    return re.sub(r"[^a-z0-9]+", "-", t).strip("-")


def auto_spell(text):
    words = text.split()
    if len(words) >= 3:
        return "*"
    for w in words:
        if w.lower() not in STOP and re.fullmatch(r"[a-z]{3,6}", w):
            return w
    return None


def check_spell(spell, text):
    if spell == "*":
        return True
    return bool(re.fullmatch(r"[a-z]{3,6}", spell)) and spell in [w.lower() for w in text.split()]


def cell(v):
    return "" if v is None else str(v).strip()


def to_int(v):
    s = cell(v)
    if re.fullmatch(r"\d+(\.0+)?", s):
        return int(float(s))
    return None


def read_rows(path):
    from openpyxl import load_workbook
    wb = load_workbook(path, read_only=True, data_only=True)
    ws = wb["Từ vựng"] if "Từ vựng" in wb.sheetnames else wb.worksheets[-1]
    rows = list(ws.iter_rows(values_only=True))
    wb.close()
    head = [cell(h) for h in (rows[0] if rows else [])]
    idx = {}
    for name in COLS:
        if name not in head:
            return None, [f"Không thấy cột \"{name}\" ở hàng tiêu đề."]
        idx[name] = head.index(name)
    idx[SPELL_COL] = next((i for i, h in enumerate(head) if h.startswith(SPELL_COL)), None)
    out = []
    for n, r in enumerate(rows[1:], start=2):
        if not any(cell(v) for v in r):
            continue
        g = lambda k: r[idx[k]] if idx[k] is not None and idx[k] < len(r) else None
        out.append((n, {k: g(k) for k in idx}))
    return out, []


def build(rows):
    """rows: [(số dòng, dict)] -> (danh sách lỗi, {id: gói}, index)."""
    errors, lessons, skipped = [], {}, set()
    for n, r in rows:
        miss = [k for k in COLS if k not in ("Tên bài (Anh)", "Tên bài (Việt)") and not cell(r[k])]
        if miss:
            errors.append(f"Dòng {n}: thiếu ô " + ", ".join(f"\"{m}\"" for m in miss) + ".")
            skipped.add(tuple(to_int(r[k]) for k in ("Khối", "Unit", "Bài")))
            continue
        nums = [to_int(r[k]) for k in ("Khối", "Unit", "Bài")]
        if None in nums:
            errors.append(f"Dòng {n}: Khối, Unit, Bài phải là số nguyên.")
            continue
        lessons.setdefault(tuple(nums), []).append((n, r))
    packs, index = {}, []
    for (g, u, l), lrows in sorted(lessons.items()):
        where = f"Khối {g} Unit {u} Bài {l}"
        title = next((cell(r["Tên bài (Anh)"]) for _, r in lrows if cell(r["Tên bài (Anh)"])), "")
        title_vi = next((cell(r["Tên bài (Việt)"]) for _, r in lrows if cell(r["Tên bài (Việt)"])), "")
        if not title or not title_vi:
            errors.append(f"{where}: thiếu Tên bài (Anh) hoặc Tên bài (Việt) (dòng {lrows[0][0]}).")
        items, seen, bad = [], {}, False
        for n, r in lrows:
            text, vi = cell(r["Từ/cụm từ"]), cell(r["Nghĩa tiếng Việt"])
            iid = slug(text)
            if not iid:
                errors.append(f"Dòng {n}: từ \"{text}\" không có chữ cái hoặc chữ số.")
                bad = True
                continue
            if iid in seen:
                errors.append(f"Dòng {n}: trùng từ \"{text}\" với dòng {seen[iid]} trong {where}.")
                bad = True
                continue
            seen[iid] = n
            sp = cell(r[SPELL_COL])
            if sp:
                sp = sp.lower() if sp != "*" else sp
                if not check_spell(sp, text):
                    errors.append(f"Dòng {n}: \"{sp}\" không hợp lệ làm từ ghép chữ cho \"{text}\" "
                                  "(phải là một từ trong cụm, dài 3-6 chữ cái a-z, hoặc dấu *).")
                    bad = True
                    continue
            else:
                sp = auto_spell(text)
            items.append((n, {"id": iid, "text": text, "vi": vi, "image": iid, "audio": iid, "spell": sp}))
        if (g, u, l) in skipped:
            bad = True
        if len(lrows) < PACK_SIZE and not bad:
            errors.append(f"{where}: chỉ có {len(lrows)} từ, cần ít nhất {PACK_SIZE} (dòng {lrows[0][0]}-{lrows[-1][0]}).")
            continue
        if bad or len(lrows) < PACK_SIZE:
            continue
        chunks = [items[i:i + PACK_SIZE] for i in range(0, len(items), PACK_SIZE)]
        if len(chunks[-1]) < PACK_SIZE:
            chunks[-1] = chunks[-1] + items[:PACK_SIZE - len(chunks[-1])]
        for p, chunk in enumerate(chunks, 1):
            pid = f"g{g}-u{u:02d}-l{l:02d}" + (f"-p{p}" if len(chunks) > 1 else "")
            if sum(1 for _, it in chunk if it["spell"]) < MIN_SPELL:
                errors.append(f"Gói {pid} ({where}, dòng {chunk[0][0]}-{chunk[-1][0]}): "
                              f"có dưới {MIN_SPELL} mục dùng được cho ghép chữ.")
                continue
            packs[pid] = {"id": pid, "grade": g, "unit": u, "lesson": l, "title": title,
                          "title_vi": title_vi, "items": [it for _, it in chunk]}
            index.append({"id": pid, "grade": g, "unit": u, "lesson": l, "title": title, "title_vi": title_vi})
    return errors, packs, {"packs": index}


def dump(obj, path):
    path.write_text(json.dumps(obj, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def convert(xlsx, out_dir):
    rows, errors = read_rows(xlsx)
    if rows is not None:
        errors, packs, index = build(rows)
    if errors:
        return errors
    out_dir = Path(out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    for pid, pack in packs.items():
        dump(pack, out_dir / f"{pid}.json")
    dump(index, out_dir / "index.json")
    return []


def main(argv):
    for s in (sys.stdout, sys.stderr):
        s.reconfigure(encoding="utf-8")
    if len(argv) != 3:
        print("Cách dùng: python excel_to_packs.py <file.xlsx> <thư mục ra>", file=sys.stderr)
        return 2
    try:
        errors = convert(argv[1], argv[2])
    except FileNotFoundError:
        errors = [f"Không tìm thấy file {argv[1]}."]
    if errors:
        print(f"Có {len(errors)} lỗi, chưa ghi file nào:", file=sys.stderr)
        for e in errors:
            print(" - " + e, file=sys.stderr)
        return 1
    print(f"Đã ghi các gói vào {argv[2]}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
