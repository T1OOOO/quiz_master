import json
T=json.load(open('nx/T14.json'))
import re,json,subprocess
src=open('mk9.py').read()
a=src.index("T={'writing'"); b=src.index("OKK=")
pre=src[:a]; 
ns={}
exec(pre,ns); globals().update({k:v for k,v in ns.items() if k not in('__name__','__builtins__','T')})
OKK={'hair/u89673','hair/u131089','kitchenware/u52132','amulets/u297538','coins/u276971','netsuke/u150297','netsuke/u150458','netsuke/u140073','spacecraft/u60270','spacecraft/u60673','spacecraft/u60403','teaware/u64698'}; SK=[2,13,33,36,37,39,42,45,50,52,54,56,58,62,65,78,79,98,99,130,150,158,168,193,239,258]
CR={37:(.18,.38,.48,.80),98:(.13,.36,.53,.82),58:(.28,.38,.64,.95),65:(.3,.55,.66,.96)}
if __name__=='__main__':
    U=pickle.load(open('si/u.pkl','rb')); RN=[json.loads(l) for l in open('si/red_nmah.jsonl')]; RE={}
    for l in open('si/red_nmnheducation.jsonl'):
        r=json.loads(l); RE.setdefault(r['t'].lower(),r)
    H={}
    for d,(sl,ids) in enumerate(T.items(),140):
        D=f'{S}b{d}/'; os.makedirs(D+'f',exist_ok=True); H[D]=[]
        for k in ids.split(','):
            n=k.startswith('nmah'); k2=k if n else 'u'+k; p=D+f'f/{k2}.jpg'
            if not os.path.exists(S+f'm2/im/{k2}.jpg'): print('nopic',k2); continue
            shutil.copy(S+f'm2/im/{k2}.jpg',p)
            if n:
                x=RN[int(k[4:])]; m=dict(title=x['t'],date=x['date'],place=x['place'],materials='',type=x['type'],notes=str(x['notes'])[:1500],people=x['names'],museum='National Museum of American History, Smithsonian'); link=x['guid']
            else:
                x=U[int(k)]; m=dict(title=x['t'],date=x['date'],place=x['place'],materials=x.get('phys',''),type=x.get('type',''),notes=str(x.get('notes',''))[:1500],people=x['names'],museum=M.get(x['u'],x['u'])); link=x['link']
            H[D].append(dict(key=f'{sl}/{k2}',picture=p,museum_record=m,link=link.replace('http:','https:')))
    names=set()
    for f in glob.glob(Q+'guide-*.json'):
        g=json.load(open(f))
        if isinstance(g,dict):
            for rs in g.values():
                if isinstance(rs,list):
                    for r in rs:
                        if isinstance(r,dict) and 'en' in r: names|={r['en'].lower(),r['ru'].lower()}
    json.dump(sorted(names),open('b70/taken.json','w'),ensure_ascii=False)
    with Pool(4) as pp: R=[r for r in pp.imap_unordered(dh8.w,dh8.P,64) if r[1] is not None]
    A=np.array([r[1] for r in R]); links={v.get('source','').replace('http:','https:') for v in dh8.P.values()}; sh={}
    for D,o in H.items():
        keep=[]
        for e in o:
            x=dh8.h(Image.open(e['picture'])); q=(A!=x).sum(1); i=q.argmin(); bad=e['link'] in links
            if q[i]<32 or bad: print(q[i],e['key'],e['museum_record']['title'][:40],'~',R[i][0],'LINK' if bad else '')
            for k2,y in sh.items():
                if (y!=x).sum()<30: print('inner',e['key'],k2)
            sh[e['key']]=x
            if (q[i]>24 or e['key'] in OKK) and not bad: keep.append(e)
        json.dump(keep,open(D+'in0.json','w'),ensure_ascii=False,indent=1); print(D[-5:],len(o),len(keep),{e['museum_record']['museum'] for e in keep})
