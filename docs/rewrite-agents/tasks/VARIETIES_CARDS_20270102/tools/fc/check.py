import json,sys,re
n=sys.argv[1]; D='/tmp/quiz-cards/fc/'; I={e['key']:e for e in json.load(open(D+n+'.json'))}; R=json.load(open(D+n+'.out.json')); bad=0
def p(*a):
    global bad; bad+=1; print(*a)
if set(R)!=set(I): p('keys differ',sorted(set(I)^set(R))[:9])
for k,v in R.items():
    if k not in I: continue
    if v.get('status') not in('confirmed','fixed','record_only','unverified'): p(k,'status')
    if v['status'] in('confirmed','fixed') and not all(str(u).startswith('https://') for u in v.get('sources') or ['x']): p(k,'sources')
    if not v.get('checked'): p(k,'checked empty')
    t={f:I[k][f] for f in('ru','clue','clueEn','text','english')}
    if (v['status']=='fixed')!=bool(v.get('edits')): p(k,'edits vs status')
    for e in v.get('edits') or []:
        f=e['field']
        if f not in t: p(k,'field',f); continue
        if t[f].count(e['old'])!=1: p(k,f,'old not found once:',e['old'][:60]); continue
        t[f]=t[f].replace(e['old'],e['new'])
    for f in('text','english'):
        if len(t[f])<350: p(k,f,'shorter than 350')
print('OK' if not bad else f'{bad} problems',len(R))
