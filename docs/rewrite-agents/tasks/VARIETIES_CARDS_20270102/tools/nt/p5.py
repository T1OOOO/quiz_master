import re,json,pickle
src=open('pk.py').read().split("c=sqlite3")[0]; exec(src)
prev={l.split('|')[0] for l in open('nt/all.k')}
ORN=('MET','CHNDM','NMAfA','FSG','SAAM','NMAAHC')
obj=lambda x:x['u'] in ORN and not re.search('print|photo|paint|drawing',x['type'].lower())
W={
'hair':(r'\b(comb|hair ?pin|hairpin|wig|hairdress\w*|coiffure|hair ornament|hair ?dress|hair|beard|moustache|mustache|barber|curling iron|curls?|braids?|ringlets|headdress|toilette|hairbrush|diadem|snood|hair net|hairnet|chignon|periwig|bandeau|plaits?|topknot|sidelock|razor|kanzashi|kushi)s?\b',lambda x:x['u'] in ORN),
'scent':(r'\b(perfume|scent|snuff ?box|snuff ?bottle|snuff|vinaigrette|pomander|incense|censer|aryballos|alabastron|unguent\w*|cosmetic|kohl|amphoriskos|smelling|compact|powder box|rouge|cassolette|sprinkler|patch box|pyxis|toilet bottle|cologne|potpourri|patch ?box|lipstick|nail|toilet box|toilet set|flacon|essence)s?\b',obj),
'netsuke':(r'\b(netsuke|inr[oō]|tsuba|sword guard|menuki|kozuka|k[oō]gai|ojime|fuchi|kashira|okimono|kiseru|pipe case|sagemono|tobacco pouch|yatate|suzuribako|writing box)s?\b',lambda x:x['u'] in ORN),
'vases':(r'\b(vase|amphora|krater|kylix|hydria|lekythos|oinochoe|skyphos|kantharos|psykter|stamnos|pelike|rhyton|ewer|bottle|jar|albarello|aquamanile|urn|jug|pitcher|askos|loutrophoros|lebes|phiale|mastos|kyathos|situla|meiping|canopic|stirrup jar|flask|beaker|tankard|stein|moon ?flask|tulip vase|garniture|tripod)s?\b',obj),
'kitchenware':(r'\b(mortar|pestle|rolling pin|whisk|colander|grater|skillet|kettle|ladle|spoon|fork|knife|mold|mould|cookie|waffle|wafer|cruet|salt ?cellar|saltcellar|pepper|mustard|corkscrew|nutcracker|nutmeg|ice cream|juicer|egg|toast|trivet|churn|cauldron|pot|frying pan|saucepan|griddle|strainer|funnel|sieve|scoop|casserole|tureen|sauceboat|butter|bread|cake|sugar|jelly|cocktail|shaker|blender|mixer|toaster|refrigerator|canister|chopping|cutting board|tongs|spit|trencher|platter|picnic|lunch ?box|bowl|measuring|apron|cookbook)s?\b',obj),
'amulets':(r'\b(amulet|talisman|charm|scarab|wedjat|udjat|evil eye|phylactery|bulla|pectoral|ring bezel|cross pendant|reliquary pendant|magical|hirz|ta.?wiz|mezuzah|votive|ankh|djed|taweret|bes|heart scarab|rosary|paternoster|cowrie|seal amulet|hei.?tiki|protective|horseshoe|wand)s?\b',obj),
'coins':(r'\b(coin|medal|medallion|banknote|bank note|currency|denarius|tetradrachm|stater|drachm|solidus|aureus|sestertius|ducat|thaler|token|plaque|dollar|penny|shilling|florin|dinar|dirham|aes|hundred|fifty|note|bill|badge|weight|gold ?weight|cash|ingot|manilla|purse|coin bank|siliqua|dupondius|as)s?\b',lambda x:re.search(r'coin|medal|numism|currency|bank ?note|money',(x['type']+' '+x['t']).lower()) and not re.search('handbag|blouse|dress|photo',(x['type']+x['t']).lower())),
'butterflies':(r'\b(butterfl(?:y|ies)|moths?|lepidoptera|caterpillars?|papilio|sphinx moth|silkworms?|cocoon)\b',lambda x:x['u'] in('CHNDM','MET','FSG','SAAM','SIL','NPM')),
'reptiles':(r'\b(turtles?|tortoises?|frogs?|toads?|snakes?|serpents?|lizards?|crocodiles?|alligators?|chameleons?|cobras?|rattlesnakes?|vipers?|salamanders?|geckos?|iguanas?|terrapins?|tree frog|newts?|uraeus)\b',lambda x:x['u'] in('CHNDM','MET','FSG','SAAM','SIL','NPM','NMAfA')),
'aristocracy':(r'\b(Duchess|Duke|Marquess|Marquis|Marquise|Countess|Viscount|Viscountess|Baroness|Baronet|Lady|Lord|Earl|Princess Royal|coronation|coronet|debutante|tiara|opera glass|lorgnette|quizzing glass|walking stick|riding|sidesaddle|side.?saddle|hunt|hunting|steeplechase|fox|falcon|hawking|livery|footman|page boy|court dress|court suit|mantua|garden party|epergne|centerpiece|calling card|card case|signet|seal|armorial|coat of arms|carriage|sedan chair|phaeton|croquet|archery|butler|governess|ball gown|country house|castle howard|chatsworth|blenheim|windsor|garter|regency|dandy|macaroni|peer|nobleman)s?\b',lambda x:x['u'] in('MET','CHNDM','SAAM','NPG') and not re.search('our lady|lady with|sir john a|textile',(x['t']+x['type']).lower())),
}
LIM={k:132 for k in W}
import random
for s,(rx,f) in W.items():
    R=re.compile(rx,re.I); C={};
    for i,x in enumerate(U):
        k=f'u{i}'
        if k in prev or not x['media'] or norm(x['link']) in used: continue
        m=R.search(x['t'])
        if not m or not f(x): continue
        if re.search(r'fragment|nude|sketchbook|\bsherd|baseball|stereograph views',x['t'],re.I): continue
        g=m[0].lower() if s not in('reptiles_') else x['t'][:14]
        C.setdefault(g,[]).append((not re.search('paint',x['type'].lower()),x['t'].lower()[:28],k,x))
    out=[];seen=set()
    for r in range(40):
        for g,v in C.items():
            v.sort(key=lambda z:z[:2])
            random.seed(g)
            if r==0 and s in('egypt','circus'): random.shuffle(v)
            if r<len(v):
                _,t,k,x=v[r] if s!='beasts' else v[(r*7)%len(v)]
                if t in seen: continue
                seen.add(t); out.append(f"{k}|{x['t'][:60]}; {x['date'][:14]}".replace('\n',' '))
    out=out[:LIM[s]]; open(f'n8x/{s}_e.k','w').write('\n'.join(out)+'\n'); print(s,sum(map(len,C.values())),len(out))
