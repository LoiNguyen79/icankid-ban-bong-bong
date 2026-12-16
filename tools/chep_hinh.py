"""Chép hình đã duyệt từ design/out sang game."""
import os
from PIL import Image
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
O, T, I = R+'/design/out/', R+'/game/themes/tet/', R+'/game/ui/icons/'
for n in ['home','listen','read','spell','mix']: Image.open(f'{O}nen/{n}.png').convert('RGB').save(f'{T}bg-{n}.png', optimize=True)
for s in ['ten-game/title','ten-game/boat-all','do-choi/envelope','do-choi/boat'] + [f'do-choi/candy-{i}' for i in range(1,5)]:
    Image.open(f'{O}{s}.png').convert('RGBA').save(T+s.split('/')[1]+'.png', optimize=True)
for f in os.listdir(O+'bieu-tuong'):
    if f.endswith('.png'): Image.open(O+'bieu-tuong/'+f).convert('RGBA').save(I+f, optimize=True)
for s, w in [('banner/banner', 1280), ('hieu-ung/big-star', 512), ('hieu-ung/rays', 1024), ('hieu-ung/glow', 512), ('hieu-ung/sparkle', 128), ('hieu-ung/petal', 128)]:
    i = Image.open(f'{O}{s}.png').convert('RGBA')
    i.thumbnail((w, w), Image.LANCZOS)
    i.save(T+s.split('/')[1]+'.png', optimize=True)
