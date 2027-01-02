import json,io,numpy as np
from PIL import Image
from multiprocessing import Pool
A='/home/user/quiz_master/next/apps/quiz_app/'
P=json.load(open(A+'assets/quizipedia/guide-photos.json'))
def h(im): a=np.asarray(im.convert('L').resize((17,16),Image.BILINEAR),int); return (a[:,1:]>a[:,:-1]).ravel()
def w(k):
    v=P[k]
    try:
        f=open(A+v['asset'],'rb'); 
        if 'offset' in v: f.seek(v['offset']); d=f.read(v['size'])
        else: d=f.read()
        im=Image.open(io.BytesIO(d)); im.draft('L',(64,64)); return k,h(im)
    except Exception as e: return k,None
if __name__=="__main__":
    with Pool(3) as p: R=[r for r in p.imap_unordered(w,P,64)]
    R=[r for r in R if r[1] is not None]; M=np.array([r[1] for r in R]); print(len(P),len(R))
    for b in range(100,109):
        for e in json.load(open(f'b{b}/all.json')):
            d=(M!=h(Image.open(e['picture']))).sum(1); i=d.argmin()
            if d[i]<30: print(d[i],e['key'],'~',R[i][0])
