import json,sys
B={'p_'+n:140+i for i,n in enumerate('hair explorers composers scent netsuke vases kitchenware amulets coins aristocracy'.split())}
DR=set(open('nx/drop14.txt').read().split())
n=sys.argv[1]; D=f'b{B[n]}/'; N=json.load(open(D+'names.json')); R=open(D+'out0.txt').read().strip().split('\n'); T={R[i]:R[i+1:i+4] for i in range(0,len(R),4)}; O=[]
for e in json.load(open(D+'in0.json')):
    k=e['key']
    if k in DR: continue
    v=N[k]; t=T[k]; c=[x.strip() for x in t[2].split('|')]
    O.append(dict(key=k,ru=v['ru'],en=v['en'],clue=c[0],clueEn=c[1],text=t[0],english=t[1],wiki=v['about'],picture=e['picture'],museum_record=e['museum_record']))
json.dump(O,open(f'fc/{n}.json','w'),ensure_ascii=False,indent=1); print(n,len(O))
