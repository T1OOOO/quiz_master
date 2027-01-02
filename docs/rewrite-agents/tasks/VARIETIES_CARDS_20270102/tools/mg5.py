import json,subprocess as sp,re,unicodedata
B=sp.check_output(['git','merge-base','HEAD','MERGE_HEAD'],text=True).strip(); M='MERGE_HEAD'
show=lambda r,p: sp.check_output(['git','show',f'{r}:{p}']); J=lambda r,p: json.loads(show(r,p))
A='next/apps/quiz_app/'; Q=A+'assets/quizipedia/'
for s,e in(('bread','Bannock'),('vegetables','Cassava'),('fermented','Ogi'),('drinks','Țuică'),('weather','Haboob')):
    for f in('guide-food','guide-nature','guide-tasting','guide-world'):
        b,o,t=({r['en']:r for r in J(r,Q+f+'.json').get(s,[])}.get(e) for r in(B,'HEAD',M))
        if b:
            for k in t:
                if t[k]!=b.get(k): print(s,e,k,'BOTH' if o.get(k)!=b.get(k) else 'theirs','\n B',b.get(k),'\n O',o.get(k),'\n T',t[k])
P=A+'assets/study/catalog.json'; b,o,t=(J(r,P) for r in(B,'HEAD',M)); print(type(b),list(b)[:8] if isinstance(b,dict) else b[0])
def d(b,o,t,p=''):
    if b==t: return
    if type(b)==type(t)==type(o)==dict:
        for k in t: d(b.get(k),o.get(k),t[k],p+'/'+k)
    elif type(b)==type(t)==type(o)==list and len(b)==len(t)==len(o):
        for i in range(len(b)): d(b[i],o[i],t[i],p+f'/{i}')
    else: print('CAT',p,'same-as-ours' if o==t else 'free' if o==b else 'BOTH',str(b)[:200],'=>',str(t)[:300],'' if o==b else '|| OURS '+str(o)[:300])
d(b,o,t)
n=lambda x:' '.join(sorted(w for w in re.sub(r'[^\w ]',' ',unicodedata.normalize('NFKD',x.lower()).encode('ascii','ignore').decode() or x.lower()).split() if w not in('the','of','flag','cheese','wine','aoc','and','de','s')))
for f in('guide-food','guide-nature','guide-tasting','guide-world'):
    b,o,t=(J(r,Q+f+'.json') for r in(B,'HEAD',M))
    for s in t:
        was={r['en'] for r in b[s]}; print(s,':',' | '.join(r['en']+' / '+r['ru'] for r in t[s] if r['en'] not in was))
        for r in t[s]:
            if r['en'] in was: continue
            for x in o[s]:
                a1={n(r['en']),r['ru'].lower()}; 
                w=set(n(r['en']).split())&set(n(x['en']).split()); v={y for y in set(r['ru'].lower().split())&set(x['ru'].lower().split()) if len(y)>4}
                if x['en'] not in was and (w or v): print('   ~',r['en'],r['ru'],'<>',x['en'],x['ru'])
