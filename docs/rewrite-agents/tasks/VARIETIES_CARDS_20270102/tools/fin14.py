import json,glob,os,shutil
Q='/home/user/quiz_master/next/apps/quiz_app/assets/quizipedia/'
NM='hair explorers composers scent netsuke vases kitchenware amulets coins aristocracy'.split()
names={}
for f in glob.glob(Q+'guide-*.json'):
    g=json.load(open(f))
    if isinstance(g,dict):
        for sl,rs in g.items():
            if isinstance(rs,list):
                for r in rs:
                    if isinstance(r,dict) and 'en' in r: names[r['en'].lower()]=sl; names[r['ru'].lower()]=sl
DROP=set(open('nx/drop14.txt').read().split())
MINE=json.load(open('nx/mine14.json')) if os.path.exists('nx/mine14.json') else []  # [key,field,old,new]
used=set()
for i,nm in enumerate(NM):
    D=f'b{140+i}/'; F=f'fc/p_{nm}.out.json'
    if not os.path.exists(F): print('no fc',nm); continue
    os.makedirs(D+'orig',exist_ok=True); o=D+'orig/out0.txt'
    if not os.path.exists(o): shutil.copy(D+'out0.txt',o)
    N=json.load(open(D+'names.json')); R=open(o).read().strip().split('\n'); T={R[j]:R[j+1:j+4] for j in range(0,len(R),4)}
    fc=json.load(open(F)); O=[];X=[];ne=0
    for e in json.load(open(D+'in0.json')):
        k=e['key']; sl=k.split('/')[0]
        if k in DROP: used.add(k); continue
        v=dict(N[k]); t=T[k]; c=[x.strip() for x in t[2].split('|')]
        r=dict(ru=v['ru'],en=v['en'],text=t[0],english=t[1],clue=c[0],clueEn=c[1],about=v['about']); q=fc[k]
        if q.get('wiki_fix'): r['about']=q['wiki_fix'].replace('_',' ')
        ed=[(x['field'],x['old'],x['new']) for x in q.get('edits') or []]+[tuple(x[1:]) for x in MINE if x[0]==k]
        for f,a,b in ed:
            if r[f].count(a)!=1: print('BAD',k,f,a[:90]); continue
            r[f]=r[f].replace(a,b); ne+=1
        v['about']=r['about']; v['ru']=r['ru']; v['en']=r['en']
        for f in('clue','clueEn'):
            if r[f][-1] not in '.!?': r[f]+='.'
        for f in('text','english'):
            if len(r[f])<350: print('SHORT',k,f,len(r[f]))
        e.update(v)
        for x in {e['en'],e['ru']}:
            if x.lower() in names: print('NAME',k,x,names[x.lower()])
            names[x.lower()]=sl
        e['key']=sl+'/'+e['en']; O.append(e); X+=[e['key'],r['text'],r['english'],' | '.join([r['clue'],r['clueEn']]+c[2:])]
    json.dump(O,open(D+'all.json','w'),ensure_ascii=False,indent=1); open(D+'out0.txt','w').write('\n'.join(X)+'\n'); print(nm,len(O),'edits',ne)
print('unused drop',DROP-used)
