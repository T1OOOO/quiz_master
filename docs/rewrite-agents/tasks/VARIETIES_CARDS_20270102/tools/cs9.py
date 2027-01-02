import os,sys
from PIL import Image,ImageDraw,ImageFont
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',11)
s=sys.argv[1]; L=[l.rstrip('\n').split('|',1) for l in open(f'n8x/{s}.k')]; ok=[(k,c) for k,c in L if os.path.exists(f'm2/im/{k}.jpg')]; print(s,len(L),len(ok))
for q in range(0,len(ok),88):
    W=Image.new('RGB',(11*145,8*178),'white'); d=ImageDraw.Draw(W)
    for j,(k,c) in enumerate(ok[q:q+88]):
        im=Image.open(f'm2/im/{k}.jpg'); im.thumbnail((142,140)); x,y=j%11*145,j//11*178; W.paste(im,(x,y)); d.text((x,y+141),k,fill='red',font=F); d.text((x,y+153),c[:23],fill='black',font=F); d.text((x,y+165),c[23:46],fill='black',font=F)
    W.save(f'n8x/{s}{q//88}.jpg',quality=82)
