"""Tạo hình gốc V5 bằng agy (công cụ tạo ảnh), lưu design/out/v5-agy/goc/<mã>.jpg. Bỏ qua mã đã có.
Dùng (từ thư mục gốc dự án): python tools/v5/tao_agy.py <số luồng> [mã...]"""
import json, shutil, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
sys.stdout.reconfigure(encoding='utf-8')
G = Path('design/out/v5-agy/goc'); BRAIN = Path.home()/'.gemini/antigravity-cli/brain'
XANH, HONG = 'xanh lá thuần #00FF00', 'hồng cánh sen thuần #FF00FF'
GAI, TRAI = 'Đúng bé gái trong ảnh mẫu: cùng mặt, tóc, áo tím', 'Đúng bé trai trong ảnh mẫu: cùng mặt, tóc, áo xanh lá'
# mã: (mô tả, ảnh mẫu, màu nền)
J = {
'IM04': ('Một cái trống xanh dương và đúng hai dùi trống', 'IM41', XANH),
'IM07': ('Đúng một quả bóng bay đỏ đã buộc, có dây ngắn, không người', 'IM41', XANH),
'IM08': ('Một mũ tiệc hình nón sọc xanh dương đậm và xanh dương nhạt, có cục bông xanh dương trên đỉnh, đứng thẳng, không người, không vàng, không đỏ', 'IM41', XANH),
'IM12': ('Một cặp nốt nhạc nối nhau và một nốt móc đơn riêng bên cạnh, màu tím', 'IM41', XANH),
'IM16': ('Một dải ruy băng lụa đỏ thắt nơ, hai đuôi dài, không có hộp', 'IM41', XANH),
'IM78': ('Một mặt nạ dạ hội che mắt màu vàng, nhìn thẳng, hai lỗ mắt to nhìn xuyên qua thấy nền, không lông vũ, không que cầm, không dây, không người', 'IM41', XANH),
'IM79': ('Một lá cờ đỏ trơn hình chữ nhật bay sang phải trên một cán gỗ ngắn đặt thẳng đứng bên trái, không biểu tượng', 'IM41', XANH),
'IM80': ('Một kèn giấy tiệc hình nón màu xanh dương đặt chéo, đầu thổi nhỏ bên dưới, miệng loe rộng phía trên, thân trơn xanh dương, không van, không cục bông, không dây tua, không vàng, không đỏ', 'IM41', XANH),
'IM22': ('Một máy ảnh nhỏ, ống kính tròn to', 'IM41', XANH),
'IM13': ('Lịch để bàn có hai vòng gáy, trang lịch ghi đúng chữ JAN ở trên và số 1 thật to ở dưới, không có gì khác trên trang', 'IM41', XANH),
'IM18': ('Một kèn trumpet vàng nằm ngang, đúng ba van, ống cuộn, miệng loe', 'IM41', XANH),
'IM10': ('Pháo hoa nhiều màu nổ tỏa tròn, vệt sáng dài, trên một mảng trời đêm xanh navy hình tròn phẳng, viền tròn gọn, không có đất hay nhà', 'IM41', XANH),
'IM14': ('Nhiều mảnh giấy màu hình chữ nhật nhỏ (đỏ, vàng, xanh dương, cam, xanh lá) đang rơi, mảnh to dễ thấy, có viền, không dây giấy, không tia sáng, không có màu hồng hay tím', 'IM41', HONG),
'IM17': ('Một băng rôn vải đỏ rộng treo ngang, hai đầu buộc dây, ghi đúng số 2027 màu trắng thật to', 'IM41', XANH),
'IM60': ("Một phong bì mở, tấm thiệp mời ló ra ghi đúng chữ YOU'RE INVITED thật to trên hai dòng, kèm một mũ tiệc nhỏ vẽ trên thiệp", 'IM41', XANH),
'IM81': ('Một dải giấy xanh lá sáng, dài, hẹp, xoắn lò xo buông thẳng xuống, một dải duy nhất, không nơ, không mảnh vụn', 'IM41', HONG),
'IM82': ('Một que pháo sáng cầm tay mảnh đặt chéo, đầu que tóe một chùm tia sáng vàng nhỏ, nằm trên một mảng xanh navy hình tròn phẳng, viền tròn gọn, không có tay người', 'IM41', XANH),
'IM83': ('Một mảng tường màu kem hình vuông bo góc, trên tường treo quạt giấy tròn nhiều màu, dây hoa giấy và dây đèn tròn, không có người, cờ, đồng hồ', 'IM41', HONG),
'man-so': ('Một màn hình điện tử nằm ngang tỉ lệ 2:1, bo góc, khung xanh dương, mặt màn hình màu navy #14295C phẳng và trống hoàn toàn, nhìn thẳng chính diện, không chân, không nút', 'IM41', XANH),
'dong-ho-so': ('Một đồng hồ điện tử để bàn nằm ngang tỉ lệ 2:1, vỏ cam, mặt kính màu navy rất tối phẳng và trống hoàn toàn chiếm gần hết mặt trước, nhìn thẳng chính diện', 'IM41', XANH),
'mat-dong-ho': ('Một mặt đồng hồ treo tường tròn đều, viền xanh dương, mặt trắng, đúng 12 vạch chia giờ, không có kim, không có số, nhìn thẳng chính diện, nằm chính giữa ảnh', 'IM41', XANH),
'nen-dem': ('Một hình tròn phẳng màu trời đêm xanh navy, viền tròn gọn, bên trong ở góc trên phải có trăng khuyết vàng to và vài ngôi sao nhỏ, phần còn lại trống', 'IM41', XANH),
'nen-ngay': ('Một hình tròn phẳng màu trời xanh sáng ban ngày, viền tròn gọn, bên trong ở góc trên phải có mặt trời vàng to và một đám mây trắng nhỏ bên trái, phần còn lại trống', 'IM41', HONG),
'IM42': (GAI+'. Bé đứng thấy cả người, một tay giơ cầm đầu dây dài của một quả bóng bay đỏ đã buộc, bóng ở trên cao xa mặt, miệng khép cười', 'IM41', XANH),
'IM19': (GAI+'. Bé nhảy múa, thấy cả người, một gối nhấc cao, hai tay dang rộng, không micro, không bóng', 'IM41', XANH),
'IM20': (GAI+'. Bé vỗ tay, hai lòng bàn tay chạm nhau trước ngực, vài nét rung nhỏ quanh tay, không bóng', 'IM41', XANH),
'IM48': (GAI+'. Bé đứng yên thấy cả người, vẫy một tay, tay kia buông xuôi, miệng khép, không bóng', 'IM41', XANH),
'IM61': (GAI+'. Bé đưa máy ảnh lên trước mắt chụp ảnh bằng hai tay, ống kính hướng ra trước, không bóng', 'IM41', XANH),
'IM43': ('Một bé trai tóc ngắn nâu, áo xanh lá, đang thổi một quả bóng bay đỏ, bố cục, tư thế, kiểu vẽ giống hệt ảnh mẫu, má phồng, môi chạm miệng bóng', 'IM41', HONG),
'IM52': ('Một bé gái tóc nâu buộc hai bên, áo thun đỏ trơn, váy xanh navy, đứng thấy cả người, hai chân khép, cầm micro hát, miệng mở', 'IM41', XANH),
'IM55': ('Một bé trai tóc ngắn nâu, áo thun đỏ trơn, quần xanh navy, đứng thấy cả người, hai chân khép, cầm micro hát, miệng mở', 'IM41', XANH),
'IM37': ('Một hộp giấy màu cam đóng kín nắp phẳng, và một mũ tiệc hình nón sọc xanh dương có cục bông đứng trên nắp hộp', 'IM41', XANH),
'IM09': ('Ba bạn nhỏ cười vui đứng sau một bàn đồ ăn nhẹ (bánh quy, trái cây, nước ép), phía trên có dây cờ tam giác nhiều màu; không có mũ, bóng bay, đồng hồ, bánh kem, kèn, giấy vụn', 'IM41', XANH),
'IM84': ('Ba bạn nhỏ trong đội diễu hành mặc đồng phục đỏ có mũ, đi thành hàng trên một đoạn đường phố, bạn đi đầu cầm cờ, hai bạn sau đánh trống, chân nhấc đều', 'IM41', XANH),
'IM85': ('Một bạn nhỏ nhắm mắt, hai tay chắp trước ngực trước một ngọn nến đang cháy, cười nhẹ, không có bánh hay đồ ăn', 'IM41', XANH),
'IM86': ('Một bạn nhỏ hào hứng nhìn nghiêng, khum hai tay quanh miệng đang mở to để cổ vũ, có nét âm thanh cong, phía xa nhỏ hơn có một bạn đang chạy đua', 'IM41', XANH),
'IM87': ('Ba bạn nhỏ cùng ăn mừng năm mới, giơ cao tay, cười tươi, phía sau có bảng to ghi đúng số 2027, không có máy ảnh, không mũ, không bóng bay', 'IM41', XANH),
# lượt 2: cần hình lượt 1 làm mẫu
'IM44': (TRAI+'. Bé đứng thấy cả người, một tay giơ cầm đầu dây dài của một quả bóng bay đỏ đã buộc, bóng ở trên cao xa mặt, miệng khép cười', 'IM43', HONG),
'IM54': ('Đúng bé gái trong ảnh mẫu, cùng áo đỏ, cỡ người, vị trí. Bé vỗ tay, hai lòng bàn tay chạm nhau trước ngực, không có micro', 'IM52', XANH),
'IM71': ('Đúng bé trai trong ảnh mẫu, cùng áo đỏ, cỡ người, vị trí. Bé vỗ tay, hai lòng bàn tay chạm nhau trước ngực, không có micro', 'IM55', XANH),
'IM38': ('Đúng chiếc hộp cam và chiếc mũ trong ảnh mẫu, cùng góc nhìn, cùng cỡ. Hộp mở nắp, mũ nằm trong hộp, nửa dưới của mũ bị thành trước của hộp che', 'IM37', XANH),
'IM39': ('Đúng chiếc hộp cam và chiếc mũ trong ảnh mẫu, cùng góc nhìn. Hộp đóng kín bên trái, trên nắp không có gì; mũ đứng trên mặt đất bên phải hộp, cách hộp một khoảng rõ, hộp và mũ không chạm nhau', 'IM37', XANH),
'IM40': ('Đúng chiếc hộp cam và chiếc mũ trong ảnh mẫu, cùng góc nhìn. Hộp đóng kín ở phía trước; mũ đứng ở phía sau hộp, chỉ thấy nửa trên của mũ nhô lên phía sau mép trên bên trái của hộp, nửa dưới bị hộp che', 'IM37', XANH),
}
def lam(ma):
    dich = G/f'{ma}.jpg'
    if dich.exists(): return ma, 'có sẵn'
    mo_ta, mau, nen = J[ma]
    loi = f'''Dùng công cụ tạo ảnh, tạo đúng một ảnh vuông 1:1 tên {ma}. Đọc ảnh mẫu design/out/v5-agy/goc/{mau}.jpg và đưa vào làm ảnh tham chiếu phong cách nét vẽ.

{mo_ta}.{' Mỗi bàn tay đủ 5 ngón.' if any(k in mo_ta for k in ('Bé','bé','bạn')) else ''}

Minh họa 2D phẳng, viền đậm gọn, màu tươi, nhìn rõ khi thu nhỏ còn 90 px. Hình nằm giữa, trọn trong khung, chiếm khoảng 80% khung. Nền đúng một màu {nen}, phẳng tuyệt đối, không bóng đổ, không khung. Không có chữ, số hay vật nào ngoài những gì ghi ở trên.
Tạo xong một ảnh thì dừng và ghi đường dẫn ảnh, không hỏi lại.'''
    for lan in range(2):
        t = time.time()
        try:
            r = subprocess.run(['agy','--mode','accept-edits','--model','gemini-4-neon-low','--output-format','json','-p',loi], capture_output=True, text=True, encoding='utf-8', stdin=subprocess.DEVNULL, timeout=240)
            d = json.loads(r.stdout[r.stdout.index('{'):])
            anh = sorted((BRAIN/d['conversation_id']).glob('*.*g'), key=lambda p: p.stat().st_mtime)
            if anh: shutil.copy(anh[-1], dich); return ma, f'xong {time.time()-t:.0f}s'
            err = d.get('response','')[-200:]
        except Exception as e: err = repr(e)[:200]
    return ma, 'LỖI ' + err
if __name__ == '__main__':
    ds = sys.argv[2:] or list(J)
    dot = [[m for m in ds if J[m][1] == 'IM41'], [m for m in ds if J[m][1] != 'IM41']]
    with ThreadPoolExecutor(int(sys.argv[1])) as ex:
        for nhom in dot:
            for kq in ex.map(lam, nhom): print(*kq, flush=True)
