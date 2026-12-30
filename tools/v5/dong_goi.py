"""Đóng gói học liệu V5 vào game: 4 gói JSON, hình cắt sát 512px, tiếng. Chạy từ thư mục gốc dự án."""
import json, re, shutil, glob, os
from PIL import Image
G = 'game-bong-bong'
d = json.load(open('design/out/v5-audio/v5.json', encoding='utf-8'))
rows = lambda s, ok: [r for _, r in d[s] if ok(r)]
Q = rows('Question Bank', lambda r: re.fullmatch(r'L\dT\d-\d\d', str(r.get('B', ''))))
V = rows('Vocabulary Bank', lambda r: r.get('B') in ('L1', 'L2'))
S = rows('Spelling', lambda r: re.fullmatch(r'L\dT\d-\d\d', str(r.get('B', ''))))
assert (len(Q), len(V), len(S)) == (112, 28, 72)
slug = lambda t: 'v5-' + re.sub(r'[^a-z0-9]+', '-', t.lower()).strip('-')
KIND = {'Chọn hình': 'LISTEN_IMAGE', 'Chọn chữ': 'IMAGE_WORD', 'Ghép chữ': 'SPELL_LETTERS'}
ROUNDS = [
    {'round_id': 1, 'mascot': 'hedgehog', 'mode': 'LISTEN_IMAGE', 'count': 8, 'title': 'Vòng 1: Giải cứu Nhím', 'hint': 'Nghe và bắn bong bóng có hình đúng!'},
    {'round_id': 2, 'mascot': 'fox', 'mode': 'IMAGE_WORD', 'count': 8, 'title': 'Vòng 2: Giải cứu Cáo', 'hint': 'Nhìn hình và bắn bong bóng có chữ đúng!'},
    {'round_id': 3, 'mascot': 'hippo', 'mode': 'SPELL_LETTERS', 'count': 4, 'title': 'Vòng 3: Giải cứu Hà Mã', 'hint': 'Bắn chữ cái còn thiếu để ghép từ!'},
    {'round_id': 4, 'mascot': 'monkey', 'mode': 'MIXED_ORDER', 'count': 8, 'title': 'Vòng 4: Giải cứu Khỉ', 'hint': 'Lúc nghe chọn hình, lúc nhìn hình chọn chữ!'},
]
CHU_DE = {1: 'New Year Party', 2: 'Let’s Celebrate!'}  # tên chủ đề từng level trong sheet QC
imgs, auds = set(), set()
for lv in (1, 2):
    items = [{'id': slug(r['C']), 'text': r['C'], 'vi': r['D'], 'image': r['F'], 'audio': r['G']} for r in V if r['B'] == f'L{lv}']
    for it in items: imgs.add(it['image']); auds.add(it['audio'])
    by_audio = {it['audio']: it for it in items}
    by_text = {it['text']: it for it in items}
    for lt in (1, 2):
        qs = []
        for r in Q:
            if r['C'] != f'L{lv}' or str(r['D']) != str(lt): continue
            kind = KIND[r['F']]
            q = {'id': r['B'], 'round': int(r['E'][0]), 'kind': kind,
                 'prompt': {'text': r['M'], 'audio': r['O']}, 'model': {'text': r['N'], 'audio': r['P']}, 'image': r['Q']}
            ch = [r[c] for c in 'HIJK' if r.get(c) not in (None, '', '—')]
            if kind == 'SPELL_LETTERS':
                word, steps, blanks = r['R'].strip(), [], []
                for s in [s for s in S if s['B'] == r['B']]:
                    tiles = s['D'].split()
                    pos = tiles.index('_')
                    opts = [s[c] for c in 'EFGH' if s.get(c) not in (None, '', '—')]
                    a = 'ABCD'.index(s['I'])
                    assert opts[a] == s['J'] == word[pos], (r['B'], s)
                    assert len(tiles) == len(word), (r['B'], word, tiles)
                    blanks.append(pos); steps.append({'choices': opts, 'answer': a})
                q.update(word=word, blanks=blanks, steps=steps)
            else:
                a = 'ABCD'.index(r['L'])
                q['steps'] = [{'choices': ch, 'answer': a}]
                if kind == 'LISTEN_IMAGE': assert ch[a] == r['Q'], r['B']; imgs.update(ch)
            # Từ cần ôn: gắn về mục từ vựng nếu trùng, còn lại dùng chính lời mẫu
            it = by_audio.get(r['P']) or by_text.get(r['R'].strip())
            q['item'] = it['id'] if it else ''
            imgs.add(r['Q']); auds.update((r['O'], r['P']))
            qs.append(q)
        assert [sum(q['round'] == n for q in qs) for n in (1, 2, 3, 4)] == [8, 8, 4, 8]
        pid = f'hello-2027-l{lv}-{lt}'
        pack = {'id': pid, 'grade': 1 if lv == 1 else 3, 'unit': 0, 'lesson': lt, 'level': lv, 'turn': lt,
                'title': 'Hello 2027!', 'title_vi': f'{CHU_DE[lv]} · Lượt {lt}',
                'items': items, 'rounds': ROUNDS, 'questions': qs}
        json.dump(pack, open(f'{G}/packs/{pid}.json', 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
print('hình', len(imgs), 'tiếng', len(auds))
for m in sorted(imgs):
    im = Image.open(f'design/out/v5-agy/chot/{m}.png').convert('RGBA')
    x0, y0, x1, y1 = im.getchannel('A').point(lambda a: 255 if a > 12 else 0).getbbox()
    side = int(max(x1 - x0, y1 - y0) * 1.03)
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    im.crop((cx - side // 2, cy - side // 2, cx - side // 2 + side, cy - side // 2 + side)).resize((512, 512), Image.LANCZOS).save(f'{G}/packs/images/{m}.png', optimize=True)
for a in sorted(auds): shutil.copy2(f'design/out/v5-audio/chot/{a}.mp3', f'{G}/audio/words/{a}.mp3')
# index
p = f'{G}/packs/index.json'
idx = json.load(open(p, encoding='utf-8'))
idx['packs'] = [{'id': f'hello-2027-l{l}-{t}', 'grade': 1 if l == 1 else 3, 'unit': 0, 'lesson': t, 'level': l, 'turn': t, 'title': 'Hello 2027!', 'title_vi': f'{CHU_DE[l]} · Lượt {t}'} for l in (1, 2) for t in (1, 2)] + [x for x in idx['packs'] if not x['id'].startswith('hello-2027')]
json.dump(idx, open(p, 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=2)
have = {os.path.basename(f)[:-4] for f in glob.glob('design/out/v5-agy/chot/*.png')}; print('hình không dùng', sorted(have - imgs))
have = {os.path.basename(f)[:-4] for f in glob.glob('design/out/v5-audio/chot/*.mp3')}; print('tiếng không dùng', sorted(have - auds))
