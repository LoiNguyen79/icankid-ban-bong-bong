"""In câu lệnh Gemini cho từng tờ 2x2, dùng chung khối PHONG CÁCH. python tools/v5/loi_gemini.py [tên tờ...]"""
import json, re, sys
sys.stdout.reconfigure(encoding='utf-8')
P = re.findall(r'```\n(.*?)```', open('design/briefs/v5-phong-cach.md', encoding='utf-8').read(), re.S)[0].strip()
D = json.load(open('design/out/v5-audio/v5.json', encoding='utf-8'))
G = {r['B']: r['G'].split(' Square transparent PNG')[0] for _, r in D['Image Bank'] if re.fullmatch(r'IM\d+', r.get('B', ''))}
G['IM10'] = 'A flat navy disc with a clean outline; inside it, multicoloured fireworks bursting radially with long trails, no ground, no buildings.'
G['IM82'] = 'A flat navy disc with a clean outline; inside it, one thin handheld sparkler stick placed diagonally, its tip throwing a small burst of yellow sparks, no hand.'
G['IM83'] = 'A cream wall panel (rounded square) decorated with multicoloured round paper fans, a paper garland and a string of round lights, no people, flags or clock.'
G['man-so'] = 'One blank electronic display, landscape 2:1, rounded corners, blue frame, completely empty flat navy #14295C screen, straight front view, no stand, no buttons.'
G['mat-dong-ho'] = 'One perfectly round wall clock face, blue rim, white dial, exactly 12 tick marks, NO hands, NO numbers, straight front view.'
G['nen-dem'] = 'A flat navy night-sky disc with a clean outline; a big yellow crescent moon and a few small stars at the upper right, the rest empty.'
G['nen-ngay'] = 'A flat light-blue daytime-sky disc with a clean outline; a big yellow sun at the upper right and one small white cloud at the left, the rest empty.'
MU = 'the same light-and-dark-blue striped cone party hat with a blue pompom and dark brown outline, and the same orange box, same view and size in all four cells'
TO = {
 'vat1': (['IM78', 'IM79', 'IM18', 'IM17'], 'green', ''),
 'vat2': (['man-so', 'mat-dong-ho', 'nen-dem', 'nen-ngay'], 'green', ''),
 'troi': (['IM10', 'IM82', 'IM60', 'IM61'], 'green', 'The girl is the same girl as in the reference image.'),
 'giay': (['IM14', 'IM81', 'IM83', ''], 'magenta', ''),
 'canh': (['IM09', 'IM85', 'IM86', ''], 'green', ''),
}
def loi(t):
    ds, nen, them = TO[t]; o = ('Top left', 'Top right', 'Bottom left', 'Bottom right')
    bg = 'pure green #00FF00' if nen == 'green' else 'pure magenta #FF00FF'
    s = P.replace('{BACKGROUND}', bg)
    return (f'Create one square 1:1 image: a 2x2 grid of four separate icons on one continuous background. {s}\n\nLAYOUT: each icon fills about 75% of its cell, wide clear gaps, nothing crosses between cells, no dividing lines.\nSUBJECTS:\n'
            + '\n'.join(f'- {a}: {G[m] if m else "leave empty, background only."}' for a, m in zip(o, ds)) + (f'\n{them}' if them else ''))
if __name__ == '__main__':
    for t in sys.argv[1:] or TO: print(f'## {t}\n{loi(t)}\n')
