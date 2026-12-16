"""Cắt một file đọc nhiều từ (cách nhau bằng khoảng lặng) thành từng file, cân độ to, rồi nghe lại bằng Whisper.
Dùng: python cat_giong.py <file.mp3> <thư mục ra> <id1> <id2> ..."""
import subprocess, sys, os, numpy as np
src, out, ids = sys.argv[1], sys.argv[2], sys.argv[3:]
SR = 44100
def dec(f, sr):
    return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f,'-f','f32le','-ac','1','-ar',str(sr),'-'],capture_output=True,check=True).stdout, np.float32)
a = dec(src, SR); w = SR//100
rms = np.array([np.sqrt((a[i:i+w]**2).mean()) for i in range(0, len(a)-w, w)])
on = rms > 0.006
segs = []
for i in np.flatnonzero(on):
    if segs and i - segs[-1][1] <= 35: segs[-1][1] = i
    else: segs.append([i, i])
segs = [s for s in segs if s[1]-s[0] >= 12]
print([(round(s/100,2), round(e/100,2)) for s, e in segs])
if len(segs) != len(ids): sys.exit(f'{len(segs)} doan, can {len(ids)}')
from faster_whisper import WhisperModel
m = WhisperModel('large-v3-turbo', device='cpu', compute_type='int8')
os.makedirs(out, exist_ok=True)
for (s, e), name in zip(segs, ids):
    x = a[max(0,(s-5)*w):(e+14)*w].copy()
    f = SR//50; x[:f//2] *= np.linspace(0,1,f//2); x[-f*3:] *= np.linspace(1,0,f*3)
    voiced = x[np.abs(x) > 0.02]
    x *= min(0.16/np.sqrt((voiced**2).mean()), 0.95/np.abs(x).max())
    p = f'{out}/{name}.mp3'
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ac','1','-ar',str(SR),'-i','-','-b:a','128k',p], input=x.astype(np.float32).tobytes(), check=True)
    r, _ = m.transcribe(np.pad(dec(p,16000),8000), language='en')
    print(name, round(len(x)/SR,2), '|', ' '.join(t.text.strip() for t in r), flush=True)
