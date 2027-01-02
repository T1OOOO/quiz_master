import sys,json,re,collections
S='/tmp/quiz-cards/'; D=sys.argv[1].rstrip('/')+'/'; bad=0
src=json.load(open(D+'in0.json')); R=open(D+'out0.txt',encoding='utf8').read().strip().split('\n'); N=json.load(open(D+'names.json')); K=set(json.load(open(S+'b70/taken.json')))
if len(R)!=4*len(src): print('lines',len(R),'expected',4*len(src)); bad=1
c0=collections.Counter(x.lower() for v in N.values() for x in {v['en'],v['ru']})
for i,t in enumerate(src):
    b=R[4*i:4*i+4]; k=t['key']; e=[]
    if len(b)<4 or b[0]!=k: print('key mismatch at entry',i,b[:1],k); bad=1; break
    v=N.get(k)
    if not v or set(v)!={'en','ru','about'}: print(k,'no names'); bad=1; continue
    for l in('en','ru'):
        if v[l].lower() in K: e.append(f'name already used elsewhere in the app: {v[l]}')
        if c0[v[l].lower()]>1: e.append(f'name repeated: {v[l]}')
        if not 3<=len(v[l])<=44: e.append(f'{l} name length {len(v[l])}')
    if re.search('[а-яё]',v['en']+v['about'],re.I) or not re.search('[а-яё]',v['ru'],re.I): e.append('name language')
    for n,x in(('ru',b[1]),('en',b[2])):
        if not 370<=len(x)<=480: e.append(f'{n} length {len(x)} (need 370-480)')
        if '—' in x: e.append(n+' has an em dash')
    if re.search('[а-яё]',b[2].lower()): e.append('Cyrillic in English')
    c=[x.strip() for x in b[3].split('|')]
    if len(c)!=4: e.append('caption line needs 4 parts')
    else:
        for x in c[:2]:
            if not 40<=len(x)<=90: e.append(f'caption length {len(x)} (need 40-90): {x}')
        if not c[2] or not c[3]: e.append('region empty')
        if re.search(r'\b'+re.escape(v['ru'].lower())+r'\b',c[0].lower()) or re.search(r'\b'+re.escape(v['en'].lower())+r'\b',c[1].lower()): e.append('caption gives the name away')
    if e: bad=1; print(k,v['en'],e)
print('FIX' if bad else 'OK')
