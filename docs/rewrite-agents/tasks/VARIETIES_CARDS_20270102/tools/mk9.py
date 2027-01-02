import json,pickle,shutil,os,glob,io,re,numpy as np
from PIL import Image
from multiprocessing import Pool
import dh8
S='/tmp/quiz-cards/'; Q='/home/user/quiz_master/next/apps/quiz_app/assets/quizipedia/'
M={'MET':'The Metropolitan Museum of Art','CHNDM':'Cooper Hewitt, Smithsonian Design Museum','FSG':'National Museum of Asian Art, Smithsonian','NMAfA':'National Museum of African Art, Smithsonian','SAAM':'Smithsonian American Art Museum','NPM':'National Postal Museum, Smithsonian','NPG':'National Portrait Gallery, Smithsonian','NMAAHC':'National Museum of African American History and Culture, Smithsonian','NASM':'National Air and Space Museum, Smithsonian','ACM':'Anacostia Community Museum, Smithsonian','SIA':'Smithsonian Institution Archives','HMSG':'Hirshhorn Museum and Sculpture Garden, Smithsonian','SIL':'Smithsonian Libraries and Archives'}
T={'writing':'300837,295631,292487,291547,292248,300704,295526,272725,287168,225022,227191,305971,288180,270606,273394,315010,315011,276655,276653,276558,277016,314942,142898,143267,161904,240138,209089,201912,201803,210373,282583,273782,288224,307747,139918,56572,286728,291428,137294,226934,230045,246603,265227,291553,275969,286640,282869,292164',
'dances':'265180,230974,266278,294511,242126,252589,215685,305313,309468,255233,267759,306846,124172,292751,232338,289815,289126,206293,221255,253218,205393,313258,311571,246699,7356,313490,242938,66689,65610,139850,146539,139783,248016,216128,186920,95347,74148,65865,127141,118053,251432,244100,267660,290846,32257,213494,313434,241964,266259,236871,256137,255112',
'games':'275371,181692,180357,173208,273127,230544,299493,291668,292369,121199,167980,284816,146359,293692,178476,326,251684,253708,172010,181682,180369,284818,276273,267625,241929,259861,283727,284499,254197,211793,210425,200681,56884,51861,251440,177589,175899,90640,139873,184676,136026,137902,233906,1754,21109,230672,302262,292006',
'toys':'122051,296309,272614,290657,184203,309909,309925,309928,160652,91699,89407,34867,14075,88894,91041,297257,93945,210787,269087,125726,309956,256008,146861,224337,252942,308873,296620,200838,290788,290550,224259,161972,3815,55243,37907,89463,267878,212799,13332,73169,17729,3584,224287,132706,33454,16778,656,22106,89204',
'trains':'215678,213722,306559,85976,147664,161002,94844,240658,215813,217825,84037,80217,99138,213493,308556,305719,186848,171024,80529,86529,100836,251593,124867,238000,278147,213980,100709,214164,125183,49747,1274,64128,128517,83200,42408,81843,87232,64716,85058,81519,86617,263469,93965,84403,95525,59710,215975,40687,214340,312434',
'ships':'90988,201297,83957,63039,291288,292152,297152,291392,315009,123726,215628,266019,244133,235004,234254,259965,248744,231454,20397,215890,214842,161022,86513,306651,59500,307368,84978,125021,81966,92189,224258,224459,224233,123900,217520,143563,91891,245637,249058,257625,214243,174979,295498,125245,213346,182134,260836,215809,216669,98848,312031,309402',
'myths':'232287,240699,315340,274814,279326,275729,150902,283970,255911,186061,252443,221948,173956,211806,282742,281210,312293,257247,211749,184255,11406,151454,229547,227316,219439,152018,230047,314681,315328,291242,145840,151685,150874,54642,151772,305751,241941,128272,306191,276366,275546,275140,275148,186088,308493,252520,262363,306162,220584,297128,232652,233154,289422,295537'}
OKK={'writing/u273782','toys/u297257','orchids/paphiopedilum-helenae','orchids/psychopsis-papilio'}
O1='0,1,2,3,4,6,7,8,12,15,16,18,21,22,24,25,26,28,30,32,33,34,36,37,38,43,46,47,48,49,53,57,60,62,63,64,65,68,73,74,77,79,81,86,88,101,105,110,118,121,124'
O2='4,16,9,27,35,42,45,51,54,59,64,70,72,78,79,81,82,90,91,102,87'
if __name__=='__main__':
    U=pickle.load(open(S+'si/u.pkl','rb')); H={}
    for d,(sl,ids) in enumerate(T.items(),80):
        D=f'{S}b{d}/'; os.makedirs(D+'f',exist_ok=True); H[D]=[]
        for k in ids.split(','):
            x=U[int(k)]; p=D+f'f/u{k}.jpg'; shutil.copy(S+f'm2/im/u{k}.jpg',p)
            if x['u'] not in M: print('museum?',x['u'],k)
            H[D].append(dict(key=f'{sl}/u{k}',picture=p,museum_record=dict(title=x['t'],date=x['date'],place=x['place'],materials=x.get('phys',''),type=x.get('type',''),notes=str(x.get('notes',''))[:1200],people=x['names'],museum=M.get(x['u'],x['u'])),link=x['link'].replace('http:','https:')))
    C=json.load(open('sg/c.json')); C2=json.load(open('sg/c2.json')); L=[(f'sg/im/{i}.jpg',C[int(i)],C[int(i)].get('used')) for i in O1.split(',')]+[(f'sg/im/b{i}.jpg',C2[int(i)][0],C2[int(i)][1]) for i in O2.split(',')]
    L.sort(key=lambda z:z[1]['t']); h=len(L)//2
    for d,P in((87,L[:h]),(88,L[h:])):
        D=f'{S}b{d}/'; os.makedirs(D+'f',exist_ok=True); H[D]=[]
        for p0,r,m in P:
            n=re.sub('[^a-z]+','-',r['t'].lower()).strip('-'); p=D+f'f/{n}.jpg'; shutil.copy(p0,p); cap=(r['cap'][r['media'].index(m)] if m in r['media'] and len(r['cap'])==len(r['media']) else r['cap'][0]) if r['cap'] else ''
            H[D].append(dict(key=f'orchids/{n}',picture=p,museum_record=dict(title=r['t'],date='',place=r['place'],materials=r['phys'],type='living orchid',notes=r['notes'][:4200],people=cap.replace('Photographed by: ',''),museum='Smithsonian Gardens'),link=r['link'].replace('http:','https:')))
    names=set()
    for f in glob.glob(Q+'guide-*.json'):
        g=json.load(open(f))
        if isinstance(g,dict):
            for rs in g.values():
                if isinstance(rs,list):
                    for r in rs:
                        if isinstance(r,dict) and 'en' in r: names|={r['en'].lower(),r['ru'].lower()}
    json.dump(sorted(names),open('b70/taken.json','w'),ensure_ascii=False)
    with Pool(4) as p: R=[r for r in p.imap_unordered(dh8.w,dh8.P,64) if r[1] is not None]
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
        json.dump(keep,open(D+'in0.json','w'),ensure_ascii=False,indent=1); print(D[-4:],len(o),len(keep),{e['museum_record']['museum'] for e in keep})
