# shortlist: python pk.py -> n8/<slug>.txt
import sqlite3,json,pickle,re,sys,os
U=pickle.load(open('si/u.pkl','rb')); Q='/home/user/quiz_master/next/apps/quiz_app/assets/'
P=json.load(open(Q+'quizipedia/guide-photos.json')); A=json.load(open(Q+'study/question-art.json'))['questions']
norm=lambda l:l.replace('http:','https:').rstrip('/')
used={norm(str(x)) for v in P.values() for x in v.values()}|{norm(str(x)) for v in A.values() for x in v}
c=sqlite3.connect('file:m2/f.db?mode=ro',uri=True); print(c.execute("select sql from sqlite_master limit 1").fetchone())
T=json.load(open(sys.argv[1]))
os.makedirs('n8x',exist_ok=True)
for s,qs in T.items():
    out=[];ids=set()
    for q,lim in qs:
        n=0;seen=set()
        for i,t in c.execute("select id,t from f where f match ? order by bm25(f,0,8,1,1,1) limit 1500",(q,)):
            if i[0]!='u' or i in ids: continue
            x=U[int(i[1:])]
            if norm(x['link']) in used or not x['media'] or x['u'] in('SIL','NPM') and s not in('trains','ships'): continue
            m=' '.join(x['media'][:1]) if isinstance(x['media'],list) else str(x['media'])
            if any(z in used for z in(m,)): continue
            k=t.lower()[:30]
            if k in seen: continue
            seen.add(k); ids.add(i); out.append(f"{i}|{t[:70]}|{x['date'][:16]}|{x['place'][:16]}|{x['type'][:22]}|{x['phys'][:24] if x.get('phys') else ''}|{x['names'][:22]}".replace('\n',' ')); n+=1
            if n>=lim: break
        out.append(f'-- {q}: {n}')
    open(f'n8x/{s}.txt','w').write('\n'.join(out)+'\n'); print(s,len(out))
