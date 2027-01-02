import json,hashlib,io,sys,re,glob
from pathlib import Path
from PIL import Image
D,num=Path(sys.argv[1]),sys.argv[2]
Q=Path('/home/user/quiz_master/next/apps/quiz_app/assets/quizipedia'); T={}
for g in sorted(D.glob('out?.txt')):
    R=g.read_text('utf8').strip().split('\n')
    for i in range(0,len(R),4): T[R[i]]=R[i+1:i+4]
G=json.load(open(Q/'guide-nature.json')); ph=json.load(open(Q/'guide-photos.json')); raw=(Q/'card-copy.json').read_text('utf8'); cc=json.loads(raw)
f=Q/f'guide-photos/{num}.bin'; assert not f.exists(); blob=b''
for e in json.load(open(D/'all.json')):
    k=e['key']; sl,en=k.split('/',1); m=e['museum_record']; rows=G.setdefault(sl,[]); assert k not in ph and all(r['en']!=en and r['ru']!=e['ru'] for r in rows),k
    im=Image.open(e['picture']).convert('RGB'); im.thumbnail((640,640),Image.LANCZOS); b=io.BytesIO(); im.save(b,'WEBP',quality=80,method=6); d=b.getvalue()
    n=[re.sub(r'\s*\(.*?\)|,? (born |c\. |ca\. )?\d{4}.*|, (active|born|American|French|English|British|Italian|German|Dutch|Japanese|Russian|Spanish|Flemish)\b.*','',x).strip(' ,') for x in re.split(r'[|;]',m['people'])]
    n=[x for x in dict.fromkeys(n) if x and not x.startswith('Anonymous') and x not in('Unidentified','Unidentified Artist','24 Jul','n.d.','I','the elder','David Garrick')][:3] or ['Unknown author']
    ph[k]=dict(asset=f'assets/quizipedia/guide-photos/{num}.bin',author=(', '.join(n)+', '+m['museum']).replace('SMITH, ','').replace('Unknown author, National Museum of','National Museum of'),license='CC0 1.0',source=e['link'],licenseUrl='https://creativecommons.org/publicdomain/zero/1.0/',offset=len(blob),size=len(d),sha256=hashlib.sha256(d).hexdigest()); blob+=d
    assert e['link'].startswith('https://'),k; print(en,'|',ph[k]['author'])
    tr,te,cap=T[k]; cp=[x.strip() for x in cap.split('|')]
    rows.append(dict(ru=e['ru'],en=en,text=tr,english=te,source='https://en.wikipedia.org/wiki/'+e['about'].replace(' ','_'),clue=cp[0],clueEn=cp[1]))
    for q in {e['ru'],en}: assert f'{sl}/{q}' not in cc,q; cc[f'{sl}/{q}']=cp
f.write_bytes(blob); J=lambda x:json.dumps(x,ensure_ascii=False)
(Q/'guide-nature.json').write_text(json.dumps(G,ensure_ascii=False,indent=2)+'\n','utf8')
(Q/'guide-photos.json').write_text(json.dumps(ph,ensure_ascii=False,indent=2)+'\n','utf8')
(Q/'card-copy.json').write_text('{\n'+',\n'.join(f'{J(k)}: {J(v)}' for k,v in cc.items())+'\n}'+('\n' if raw.endswith('\n') else ''),'utf8')
print(len(blob),sl,len(G[sl]),sum(map(len,G.values())))
