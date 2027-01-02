import json,glob,re,unicodedata,collections,pickle
nz=lambda s:' '.join(re.sub(r'[^a-z0-9 ]',' ',''.join(c for c in unicodedata.normalize('NFKD',s.lower()) if not unicodedata.combining(c))).split())
R=[]
for f in sorted(glob.glob('meta/*.txt')):
    for l in open(f):
        try: d=json.loads(l)
        except Exception: continue
        c=d['content']; n=c.get('descriptiveNonRepeating',{}); m=[x for x in n.get('online_media',{}).get('media',[]) if x.get('usage',{}).get('access')=='CC0']
        if not m or n.get('metadata_usage',{}).get('access')!='CC0': continue
        ft=c.get('freetext',{}); g=lambda k:[(x.get('label'),x.get('content')) for x in ft.get(k,[])]
        R.append(dict(u=d['unitCode'],t=n.get('title',{}).get('content',d.get('title','')),names=g('name'),date=g('date'),type=g('objectType'),phys=g('physicalDescription'),notes=g('notes')[:3],topic=g('topic')[:12],place=g('place')[:2],link=n.get('record_link') or n.get('guid'),credit=g('creditLine'),media=[x.get('idsId') or x.get('content') for x in m][:4],raw=m[0] if len(R)<2 else None))
pickle.dump(R,open('r.pkl','wb')); print(len(R)); print(R[0])
