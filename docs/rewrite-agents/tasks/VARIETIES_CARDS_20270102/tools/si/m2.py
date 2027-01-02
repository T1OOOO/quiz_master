import csv,pickle,sys
R=pickle.load(open('r.pkl','rb')); U=[]
for i,r in enumerate(R):
    U.append(dict(k='si',u=r['u'],t=r['t'],date=(r['date'] or [('','')])[0][1],names='; '.join(f'{b}' for a,b in r['names'][:5]),sit=[b for a,b in r['names'] if a=='Sitter'],type='; '.join(b for a,b in r['type'][:3]),phys='; '.join(str(b) for a,b in r['phys'][:2]),notes='; '.join(str(b) for a,b in r['notes'])[:300],place='; '.join(str(b) for a,b in r['place']),topic='; '.join(str(b) for a,b in r['topic'])[:300],link=r['link'],media=r['media']))
img={}
for x in csv.DictReader(open('met_image.csv')):
    if x['is_oasc']=='True' and x['gcs_url']: img.setdefault(x['object_id'],[]).append(x['gcs_url'].split('--met/')[1])
for x in csv.DictReader(open('MetObjects.csv')):
    if x['is_public_domain']!='True' or x['object_id'] not in img: continue
    U.append(dict(k='met',u='MET',t=x['title'],date=x['object_date'],names=x['artist_display_name'],sit=[],type=x['object_name']+'; '+x['classification'],phys=x['medium'],notes=x['culture'],place=x['country'],topic=x['department'],link='https://www.metmuseum.org/art/collection/search/'+x['object_id'],media=sorted(img[x['object_id']],key=lambda s:int(s.split('/')[1].split('.')[0]))[:4]))
pickle.dump(U,open('u.pkl','wb')); print(len(U))
