import json
import tempfile
import unittest
from pathlib import Path

from openpyxl import Workbook

import excel_to_packs as e2p
import make_template

H = e2p.COLS + ["Từ để ghép chữ"]


def make_xlsx(path, rows):
    wb = Workbook()
    ws = wb.active
    ws.title = "Từ vựng"
    ws.append(H)
    for r in rows:
        ws.append(r)
    wb.save(path)


def lesson(g, u, l, words, title=("Greetings", "Chào hỏi")):
    return [[g, u, l, title[0], title[1], w, "nghĩa " + w, None] for w in words]


WORDS = ["apple", "banana", "cat", "dog", "egg", "fish", "goat", "hat", "ice", "jam",
         "kite", "lion", "milk", "nose", "owl"]


class Base(unittest.TestCase):
    def setUp(self):
        self._t = tempfile.TemporaryDirectory()
        self.addCleanup(self._t.cleanup)
        self.dir = Path(self._t.name)
        self.x = self.dir / "a.xlsx"
        self.out = self.dir / "out"

    def run_rows(self, rows):
        make_xlsx(self.x, rows)
        return e2p.convert(self.x, self.out)

    def pack(self, pid):
        return json.loads((self.out / f"{pid}.json").read_text(encoding="utf-8"))


class TestConvert(Base):
    def test_ten_words(self):
        self.assertEqual(self.run_rows(lesson(3, 1, 2, WORDS[:10])), [])
        p = self.pack("g3-u01-l02")
        self.assertEqual(len(p["items"]), 10)
        self.assertEqual(p["items"][0], {"id": "apple", "text": "apple", "vi": "nghĩa apple",
                                         "image": "apple", "audio": "apple", "spell": "apple"})
        idx = json.loads((self.out / "index.json").read_text(encoding="utf-8"))
        self.assertEqual(idx["packs"], [{"id": "g3-u01-l02", "grade": 3, "unit": 1, "lesson": 2,
                                         "title": "Greetings", "title_vi": "Chào hỏi"}])
        self.assertIn("  \"id\"", (self.out / "g3-u01-l02.json").read_text(encoding="utf-8"))
        self.assertIn("Chào hỏi", (self.out / "index.json").read_text(encoding="utf-8"))

    def test_split_and_pad(self):
        self.assertEqual(self.run_rows(lesson(3, 1, 1, WORDS)), [])
        self.assertEqual(sorted(p.name for p in self.out.iterdir()), ["g3-u01-l01-p1.json", "g3-u01-l01-p2.json", "index.json"])
        p2 = self.pack("g3-u01-l01-p2")
        self.assertEqual([i["id"] for i in p2["items"]], WORDS[10:] + WORDS[:5])
        self.assertEqual(len({i["id"] for i in p2["items"]}), 10)

    def test_under_ten_is_error(self):
        errs = self.run_rows(lesson(3, 1, 1, WORDS[:9]))
        self.assertTrue(any("chỉ có 9 từ" in m and "dòng 2-10" in m for m in errs))
        self.assertFalse(self.out.exists())

    def test_two_lessons_index_order(self):
        self.run_rows(lesson(3, 1, 2, WORDS[:10]) + lesson(3, 1, 1, WORDS[:10]))
        idx = json.loads((self.out / "index.json").read_text(encoding="utf-8"))
        self.assertEqual([p["id"] for p in idx["packs"]], ["g3-u01-l01", "g3-u01-l02"])


class TestSpell(Base):
    def test_auto_spell_rules(self):
        self.assertEqual(e2p.auto_spell("Happy New Year"), "*")
        self.assertEqual(e2p.auto_spell("a cat"), "cat")
        self.assertEqual(e2p.auto_spell("the big dog"), "*")
        self.assertEqual(e2p.auto_spell("lion dance"), "lion")
        self.assertEqual(e2p.auto_spell("an elephant"), None)
        self.assertEqual(e2p.auto_spell("it"), None)
        self.assertEqual(e2p.auto_spell("Don't"), None)

    def test_user_spell_kept(self):
        rows = lesson(3, 1, 1, WORDS[:10])
        rows[0][5], rows[0][7] = "lion dance", "dance"
        self.assertEqual(self.run_rows(rows), [])
        self.assertEqual(self.pack("g3-u01-l01")["items"][0]["spell"], "dance")

    def test_invalid_spell(self):
        for bad in ("tiger", "ab", "elephantine"):
            rows = lesson(3, 1, 1, WORDS[:10])
            rows[2][7] = bad
            errs = self.run_rows(rows)
            self.assertTrue(any(m.startswith("Dòng 4:") and "ghép chữ" in m for m in errs), bad)

    def test_too_few_spell_items(self):
        words = ["it", "is", "an", "ox"] * 0 + ["it", "is", "as", "at", "in", "on", "up", "no", "so", "do"]
        errs = self.run_rows(lesson(3, 1, 1, words))
        self.assertTrue(any("dưới 4 mục" in m for m in errs))


class TestErrors(Base):
    def test_collects_all_errors_and_writes_nothing(self):
        rows = lesson(3, 1, 1, WORDS[:10])
        rows[1][5] = "apple"          # trùng dòng 2
        rows[3][6] = None             # thiếu nghĩa
        rows[5][7] = "zzzzzzzz"       # spell sai
        errs = self.run_rows(rows)
        self.assertEqual(len(errs), 3)
        self.assertTrue(any(m.startswith("Dòng 3:") and "trùng" in m for m in errs))
        self.assertTrue(any(m.startswith("Dòng 5:") and "thiếu ô" in m for m in errs))
        self.assertTrue(any(m.startswith("Dòng 7:") for m in errs))
        self.assertFalse(self.out.exists())

    def test_non_integer(self):
        rows = lesson(3, 1, 1, WORDS[:10])
        rows[0][0] = "ba"
        self.assertTrue(any(m.startswith("Dòng 2:") and "số nguyên" in m for m in self.run_rows(rows)))

    def test_cli_exit_code(self):
        make_xlsx(self.x, lesson(3, 1, 1, WORDS[:3]))
        self.assertEqual(e2p.main(["x", str(self.x), str(self.out)]), 1)
        make_xlsx(self.x, lesson(3, 1, 1, WORDS[:10]))
        self.assertEqual(e2p.main(["x", str(self.x), str(self.out)]), 0)


class TestTemplate(Base):
    def test_template_converts(self):
        make_template.build(self.x)
        self.assertEqual(e2p.convert(self.x, self.out), [])
        self.assertEqual(len(self.pack("g3-u01-l01")["items"]), 10)


if __name__ == "__main__":
    unittest.main()
