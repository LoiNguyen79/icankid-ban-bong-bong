"""Gom chuỗi PNG của mascot thành một tấm lưới cho game (game/mascots/<tên>.png + .json)."""
import glob, json, math, os
from PIL import Image
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
SETS = {'fox': 'cao/anim_voice_cao_idle_02', 'owl': 'cu/mainmenu_cu_bay_idle', 'monkey': 'khi/mainmenu_khi_ngoi_cuoi',
        'hedgehog': 'nhim/anim_nhim_idle', 'hippo': 'hama/anim_talking_hama_vo_tay'}
for name, src in SETS.items():
    d = f'{R}/design/out/mascot/{src}'
    meta = json.load(open(d + '.json'))
    fr = [Image.open(f).convert('RGBA') for f in sorted(glob.glob(d + '/*.png'))]
    k = min(1, 320 / fr[0].height); w, h = round(fr[0].width * k), round(fr[0].height * k)
    cols = math.ceil(math.sqrt(len(fr) * h / w)); rows = math.ceil(len(fr) / cols)
    s = Image.new('RGBA', (cols * w, rows * h))
    for i, f in enumerate(fr): s.paste(f.resize((w, h), Image.LANCZOS), (i % cols * w, i // cols * h))
    s.save(f'{R}/game/mascots/{name}.png')
    json.dump({'fps': meta['fps'], 'frames': len(fr), 'cols': cols, 'width': w, 'height': h}, open(f'{R}/game/mascots/{name}.json', 'w'))
    print(name, len(fr), s.size)
