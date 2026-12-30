"""Trang duyệt một file: nghe 114 lời đọc và xem hình đã có. Ra design/out/v5-duyet.html"""
import base64, io, json, re
from pathlib import Path
from PIL import Image
D = json.load(open('design/out/v5-audio/v5.json', encoding='utf-8')); b = lambda x: base64.b64encode(x).decode()
au = [(r['B'], r['C'].strip()) for _, r in D['Audio Script'] if re.fullmatch(r'AU\d+', r.get('B', ''))]
im = [(r['B'], r['C'].strip()) for _, r in D['Image Bank'] if re.fullmatch(r'IM\d+', r.get('B', ''))]
A = ''.join(f'<button data-a="{b(Path(f"design/out/v5-audio/chot/{c}.mp3").read_bytes())}"><b>{c}</b> {t}</button>' for c, t in au); H = ''; co = 0
for c, t in im:
    p = Path(f'design/out/v5-agy/chot/{c}.png'); o = '<i>chưa có</i>'
    if p.exists():
        co += 1; f = io.BytesIO(); g = Image.open(p); g.thumbnail((260, 260)); g.save(f, 'WEBP', quality=88); o = f'<img alt="{t}" src="data:image/webp;base64,{b(f.getvalue())}">'
    H += f'<figure><div>{o}</div><figcaption><b>{c}</b> {t}</figcaption></figure>'
Path('design/out/v5-duyet.html').write_text(f'''<!DOCTYPE html><html lang="vi"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Duyệt hình và tiếng V5</title>
<style>body{{margin:0;padding:24px 16px;max-width:1100px;margin:auto;font:16px/1.45 system-ui;background:#eef8fe;color:#0e3a6c}}h2{{margin:28px 0 10px}}.a{{display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:8px}}button{{font:inherit;text-align:left;padding:10px 12px;border:2px solid #cfe6f6;border-radius:12px;background:#fff;color:inherit;cursor:pointer}}button.on{{background:#fbb315;border-color:#fbb315}}button:focus-visible{{outline:3px solid #0058a4}}.h{{display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:14px}}figure{{margin:0;text-align:center}}figure div{{aspect-ratio:1;border-radius:50%;background:#fff;display:grid;place-items:center}}img{{width:83%}}i{{color:#6d87a3}}figcaption{{margin-top:6px;font-size:14px}}</style>
<h1>Duyệt hình và tiếng V5</h1><h2>Hình ({co}/{len(im)})</h2><div class="h">{H}</div><h2>Tiếng ({len(au)}): bấm để nghe</h2><div class="a">{A}</div>
<script>let p=new Audio,o;document.querySelectorAll("button").forEach(e=>e.onclick=()=>{{o&&o.classList.remove("on");o=e;e.classList.add("on");p.src="data:audio/mpeg;base64,"+e.dataset.a;p.play();p.onended=()=>e.classList.remove("on")}})</script></html>''', encoding='utf-8')
print(co, len(au))
