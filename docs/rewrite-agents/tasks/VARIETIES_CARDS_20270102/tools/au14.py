import json,re
Q='/home/user/quiz_master/next/apps/quiz_app/assets/quizipedia/guide-photos.json'
P=json.load(open(Q)); packs={f'assets/quizipedia/guide-photos/add-{i}.bin' for i in range(274,284)}
SIT='''Ella Fitzgerald|Dizzy Gillespie|Billy "Sweet Pea" Strayhorn|Leopold I|King of the Belgians|William IV|King of the United Kingdom of Great Britain and Ireland|King of the United Kingdom of Great Britain|William Grant Still|J. Rosamond Johnson|George Monroe|Dennis Farm Charitable Land Trust|Gen. Benjamin Franklin Butler|Unidentified Child or Children|Titian Ramsay Peale II|Frank Hamilton Cushing|Thomas Greene Wiggins|James Pierson Beckwourth|Ira Samuel Wright|Thaddeus Sobieski Coulincourt Lowe|Spencer Fullerton Baird|James Terry Gardiner|Richard D. Cotter|Arturo Toscanini|Charles Doolittle Walcott|Lena Horne|Francis Scott Key|Oscar Hammerstein I|Walter Johannes Damrosch|Victor Herbert|Frank Tinney|Jenny Lind|Edward Topham|Matthew Alexander Henson|Teresa Carreño|Ole Bornemann Bull|Charles Wilkes|Cadwalader Ringgold|Matthew Fontaine Maury|Frances Hatton|Stephen Collins Foster|Mae Reeves|Mae's Millinery Shop|Wilbur Wright|Joseph G. Randall|Francis Hopkinson|Sir Walter Raleigh|Sebastian Cabot|Samuel De Champlain|Robert Cavelier Sieur De La Salle|Pablo Casals|Julia Ward Howe|Gen. James Harold Doolittle|James Reese Europe|369th Infantry Regiment|John Burroughs|George Frederick Bristow|Adoniram Judson Joseph Hutchinson|John Wallace Hutchinson|Abigail Jemima Hutchinson|Matthew Calbraith Perry|Henry A. Adams|Leopold Damrosch|John James Audubon|John Wesley Powell|Ferdinand Vandiveer Hayden|Alexander Von Humboldt|John Jacob Niles|Charles Edward Ives|Zebulon Montgomery Pike|Christopher Houston Carson|David Beatty|Ira David Sankey|Carl Ruggles|Louis Daniels Lyons|David Crockett|Samuel Coleridge-Taylor|George Pope Morris|Bessie Coleman|Beatrice Mack|Asa Gray|Jean Louis Rodolphe Agassiz|Francis Johnson|Mrs. Gerald Thayer|E.A.|H.V.|D.|London|founded|Coraopolis|PA|Providence|Rhode Island|USA|Connecticut|Meriden|Hartford and Meriden|Conn.|Karl Theodor period|19th century|n.d.|? -|Group of Zurich|Bolsena Group|Liverpool Group|Alexander Hudson|Cass Gilbert|F.S.A. studio'''.split('|')
KEEP={'composers/Enrico Caruso'}
for k,v in P.items():
    if v.get('asset') not in packs: continue
    a=v['author']; m=next((x for x in ['National Museum of African American History and Culture, Smithsonian','The Metropolitan Museum of Art','Cooper Hewitt, Smithsonian Design Museum','National Portrait Gallery, Smithsonian','National Museum of Asian Art, Smithsonian','Smithsonian American Art Museum','National Museum of African Art, Smithsonian','National Postal Museum, Smithsonian'] if a.endswith(x)),None); assert m,a
    h=a[:-len(m)].rstrip(', ')
    p=[x.strip() for x in h.split(',')] if h else []
    p=[x for x in p if not re.fullmatch(r'\d{1,2} [A-Z][a-z]{2}|Mar|\d{4}.*',x)]
    if 'Gilbert' in h or 'Group' in h: print('?',k,a)
    if k not in KEEP: p=[x for x in p if x not in SIT or x in('Group of Zurich','Bolsena Group','Liverpool Group')]
    p=[x for x in p if x and x not in('Unknown','Unknown author')]
    n=(', '.join(p) or 'Unknown author')+', '+m
    if n=='Unknown author, '+m and m.startswith('National Museum of'): n=m
    if n!=a and not a.startswith('Unknown'): print(k.split('/')[1],'|',n[:100])
    v['author']=n
open(Q,'w').write(json.dumps(P,ensure_ascii=False,indent=2)+'\n')
