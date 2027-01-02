"""sheet.py outname keyfile : download and build contact sheets 42 per page"""
import sys,os,json,pickle,subprocess,urllib.parse
from concurrent.futures import ThreadPoolExecutor as T
from PIL import Image,ImageDraw
Image.MAX_IMAGE_PIXELS=None
os.makedirs('m2/im',exist_ok=True)
L=[l.rstrip('\n').split('|',1) for l in open(sys.argv[2])]
U=pickle.load(open('si/u.pkl','rb')); R={u:[json.loads(l) for l in open(f'si/red_{u}.jsonl')] for u in('nmah','nmnheducation')}
def urls(k):
    if k[0]=='u':
        x=U[int(k[1:])]
        if x['k']=='met': return ['https://storage.googleapis.com/gcs-public-data--met/'+m for m in x['media'][:2]]
        M=x['media']; f=lambda m:m.split('-')[0].lower()
    else:
        u='nmah' if k.startswith('nmah') else 'nmnheducation'; M=R[u][int(k[len(u):])]['m']; f=lambda m:u
    return [f'https://smithsonian-open-access.s3.amazonaws.com/media/{f(m)}/'+urllib.parse.quote(m)+'.jpg' for m in M[:2]]
def g(k):
    p=f'm2/im/{k}.jpg'
    if os.path.exists(p): return
    for u in urls(k):
        r=subprocess.run(['curl','-sf','-m','150','-o',p+'.t',u],capture_output=True)
        if r.returncode: continue
        try:
            im=Image.open(p+'.t'); im.draft('RGB',(1400,1400)); im=im.convert('RGB'); im.thumbnail((1000,1000),Image.LANCZOS); im.save(p,quality=90); os.remove(p+'.t'); return
        except Exception as e: print(k,e)
    print('fail',k)
if __name__=='__main__':
    with T(8) as t: list(t.map(g,[k for k,_ in L]))
    ok=[(k,c) for k,c in L if os.path.exists(f'm2/im/{k}.jpg')]; print(len(L),len(ok))
    F=__import__('PIL.ImageFont',fromlist=['x']).truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',11)
    for q in range(0,len(ok),42):
        W=Image.new('RGB',(1610,1380),'white'); d=ImageDraw.Draw(W)
        for j,(k,c) in enumerate(ok[q:q+42]):
            im=Image.open(f'm2/im/{k}.jpg'); im.thumbnail((224,184)); x,y=j%7*230,j//7*230; W.paste(im,(x,y)); d.text((x,y+185),k,fill='red',font=F)
            for n in range(2): d.text((x,y+198+n*13),c[n*33:n*33+33],fill='black',font=F)
        W.save(f'm2/{sys.argv[1]}{q//42}.jpg',quality=85)
