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
Image.open(O+'bieu-tuong/avatar-fox.png').save(R+'/game/icon.png')
