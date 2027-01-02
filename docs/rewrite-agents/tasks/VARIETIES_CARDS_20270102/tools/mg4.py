import json,subprocess as sp,hashlib,os
B=sp.check_output(['git','merge-base','HEAD','MERGE_HEAD'],text=True).strip(); M='MERGE_HEAD'
cache={}
def show(r,p):
    if (r,p) not in cache: cache[r,p]=sp.check_output(['git','show',f'{r}:{p}'])
    return cache[r,p]
J=lambda r,p: json.loads(show(r,p))
A='next/apps/quiz_app/'; Q=A+'assets/quizipedia/'; W=lambda p,s: open(p,'w',encoding='utf8').write(s)
X={'Soda inermis','Mesembryanthemum crystallinum','Dracaena trifasciata','Crassula ovata','Sarcoscypha coccinea','Cerioporus squamosus','Fistulina hepatica','Dysphania ambrosioides','Ruta graveolens','Stevia rebaudiana','Rime ice','Vermouth','Prague Castle'}; REN={}
skip=set(); n=c=0
for f in('guide-food','guide-nature','guide-tasting','guide-world'):
    b,o,t=(J(r,Q+f+'.json') for r in(B,'HEAD',M))
    for s,rows in t.items():
        names={x.lower() for r in o[s] for x in(r['en'],r['ru'])}; was={r['en']:r for r in b[s]}; at={r['en']:i for i,r in enumerate(o[s])}
        for r in rows:
            e=r['en']
            if e in was:
                if r!=was[e]:
                    cur=o[s][at[e]]; new=dict(cur); new.update({k:v for k,v in r.items() if v!=was[e].get(k)})
                    for k in was[e]:
                        if k not in r: new.pop(k,None)
                    o[s][at[e]]=new; c+=1
                continue
            old=[a for a,z in REN.items() if z==e and a in at]
            if old: o[s][at[old[0]]]=r; c+=1; continue
            if e in X or e.lower() in names or r['ru'].lower() in names: skip.add((s,e,r['ru'])); continue
            o[s].append(r); n+=1
        gone=[e for e in was if e not in {r['en'] for r in rows} and e not in REN]; assert not gone,gone
    W(Q+f+'.json',json.dumps(o,ensure_ascii=False,indent=2)+'\n')
drop={f'{s}/{e}' for s,e,r in skip}; print('skipped',sorted(drop))
LOC=('asset','offset','size')
b,o,t=(J(r,Q+'guide-photos.json') for r in(B,'HEAD',M))
def cut(r,v): return show(r,A+v['asset'])[v['offset']:v['offset']+v['size']]
meta=lambda v:{k:x for k,x in v.items() if k not in LOC}
NEW='assets/quizipedia/guide-photos/add-229.bin'; data={}; m=g=0; have={k.lower() for k in o}
holes={o.pop(k)['asset'] for k in b if k not in t and k in o}
for k,v in t.items():
    if k in b:
        d=cut(M,v)
        if meta(v)==meta(b[k]) and d==cut(B,b[k]): continue
        if k not in o: print('ours lacks',k); continue
        x=dict(meta(o[k]))
        for y in set(v)|set(b[k]):
            if y in LOC or v.get(y)==b[k].get(y): continue
            if y in v: x[y]=v[y]
            else: x.pop(y,None)
        o[k]={**{y:o[k][y] for y in LOC},**x}; data[k]=d; g+=1
    elif k in drop: continue
    else:
        assert k not in o,k
        o[k]=dict(v,asset=NEW); data[k]=cut(M,v); m+=1
packs={o[k]['asset'] for k in data}|holes
raw={k:data.get(k) or cut('HEAD',o[k]) for k in o if o[k]['asset'] in packs}
for p in packs:
    ks=sorted((k for k in raw if o[k]['asset']==p),key=lambda k:(o[k]['offset'],k)) if p!=NEW else [k for k in raw if o[k]['asset']==p]; blob=b''
    for k in ks:
        d=raw[k]; 
        if 'sha256' in o[k] or 'sha256' in t.get(k,{}): o[k]['sha256']=hashlib.sha256(d).hexdigest()
        o[k]['offset']=len(blob); o[k]['size']=len(d); blob+=d
    open(A+p,'wb').write(blob)
# packs the base rewrote although our rows there did not change
for p in sp.check_output(['git','diff','--name-only',B,M],text=True).split():
    if 'guide-photos/' in p and p[len(A):] not in packs: open(p,'wb').write(show('HEAD',p)); print('keep ours',p)
seen={}
for k,v in o.items():
    h=v.get('sha256')
    if h in seen: print('SAME IMAGE',k,seen[h])
    if h: seen[h]=k
W(Q+'guide-photos.json',json.dumps(o,ensure_ascii=False,indent=2)+'\n')
b,o,t=(J(r,Q+'card-copy.json') for r in(B,'HEAD',M)); a=u=0; o.pop('whisky/Octomore 15.1',None); t.pop('whisky/Octomore 15.1',None)
for k in b:
    if k not in t: o.pop(k,None)
for k,v in t.items():
    if k in drop or b.get(k)==v or (k in o and k not in b): continue
    if k in b and o.get(k)!=b[k]: print('copy both',k)
    a+=k not in b; u+=k in b; o[k]=v
j=lambda x:json.dumps(x,ensure_ascii=False)
for k,v in J('HEAD',Q+'card-copy.json').items():
    if 'Octomore' in k and k not in o: o[k]=v
W(Q+'card-copy.json','{\n'+',\n'.join(f'{j(k)}: {j(v)}' for k,v in o.items())+'\n}\n')
print('new',n,'changed',c,'photos new',m,'changed',g,'copy',a,u,'skip',len(skip),'packs',len(packs))
# catalog
P=A+'assets/study/catalog.json'; b,O,t=(J(r,P) for r in(B,'HEAD',M)); om={x['id']:x for x in O['modules']}; bm={x['id']:x for x in b['modules']}; ap=0; moot=[]
key=lambda q:q.get('question') or q.get('text')
for md in t['modules']:
    bq=bm[md['id']]['questions']; oq=om[md['id']]['questions']; pos={}
    for i,q in enumerate(oq): pos.setdefault(key(q),i)
    for i,q in enumerate(md['questions']):
        if q==bq[i]: continue
        h=pos.get(key(bq[i]))
        if h is None or oq[h]!=bq[i]: moot.append((md['id'],i,h)); continue
        oq[h]=q; ap+=1
    ids={s['id'] for s in om[md['id']].get('sources',[])}; used={x for q in oq for x in q.get('source_refs',[])}
    for s in md.get('sources',[]):
        if s['id'] not in ids and s['id'] in used: om[md['id']]['sources'].append(s); print('source',md['id'],s['id'])
print('catalog applied',ap,'moot',moot)
txt=show('HEAD',P).decode(); ind=2 if txt.startswith('{\n  "') else 1 if txt.startswith('{\n "') else None
W(P,json.dumps(O,ensure_ascii=False,indent=ind,separators=None if ind else ((',',':') if '": ' not in txt[:200] else None))+('\n' if txt.endswith('\n') else ''))
# study pictures
P=A+'assets/study/question-art.json'; b,O,t=(J(r,P) for r in(B,'HEAD',M)); o=O['questions'];t=t['questions']
for r in(B,M):
    for i in range(8): show(r,Q+f'qa{i}.bin')
cq=lambda r,v:show(r,A+v[1])[int(v[2]):int(v[2])+int(v[3])]
qa=lambda v:v[0]=='picture' and 'quizipedia/qa' in v[1]
new={hashlib.sha256(cq(M,v)).hexdigest():v for v in t.values() if qa(v)}
for k in o:
    if k in t: o[k]=t[k]
cards=J('HEAD','tool/content/question_cards.json'); p12=A+'assets/study/museum-12.bin'; blob=show('HEAD',p12); mv=kp=0; at={}
for k,v in cards.items():
    if isinstance(v,list) and 'quizipedia/qa' in v[1]:
        d=cq(B,v); h=hashlib.sha256(d).hexdigest()
        if h in new: v[1:4]=new[h][1:4]; mv+=1
        else:
            if h not in at: at[h]=len(blob); blob+=d; kp+=1
            v[1:4]=['assets/study/museum-12.bin',str(at[h]),str(len(d))]
        o[k]=v
    elif isinstance(v,str) and v.split('/',1)[1] in REN: cards[k]=v.split('/')[0]+'/'+REN[v.split('/',1)[1]]; print('card renamed',k)
for i in range(8): open(Q+f'qa{i}.bin','wb').write(show(M,Q+f'qa{i}.bin'))
open(p12,'wb').write(blob); print('qa moved',mv,'kept',kp)
W('tool/content/question_cards.json',json.dumps(cards,ensure_ascii=False,indent=1)+'\n'); W(P,json.dumps(O,ensure_ascii=False,indent=1)+'\n')
