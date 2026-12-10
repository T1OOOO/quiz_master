# Second wave of well-known cities (ids `wc2-*`) for country_links.json: notes

141 items (kind `fact`, one per city) in 76 countries, 141 Britannica sources. Scripts: `build.py` → `delta.json`,
`validate.py` (schema, duplicates, lengths), `merge.py` (append to the asset), `fix.py` + `fix_a.py`/`fix_b.py`
(one-off: apply the fact-check below to build.py).

Coverage: second-tier cities of countries covered on 2026-11-08 (Turin, Genoa, Bologna, Palermo, Verona; Bilbao,
Granada, Toledo, Málaga; Dresden, Leipzig, Stuttgart, Nuremberg, Düsseldorf; Glasgow, Cambridge, Bath, Belfast,
Cardiff, York; Nanjing, Chengdu, Hangzhou, Shenzhen, Harbin, Lhasa; Sapporo, Nagasaki, Yokohama, Kobe, Nagoya;
Chennai, Bengaluru, Hyderabad, Agra, Amritsar; Manaus, Recife, Belo Horizonte; Giza, Port Said; Brisbane, Adelaide,
Hobart, Darwin; Ottawa, Calgary, Halifax; Monterrey, Puebla, Mérida, Acapulco) and the main cities of 46 further
countries from Ukraine, the Caucasus and Central Asia through the Middle East, South and South-East Asia, Africa,
Latin America and the rest of Europe to New Zealand and Taiwan.

## Verification (2026-12-10)
Two verifier agents opened every page in the built-in browser pane (own tab each; full Britannica text via
"Load Next Page"; for a few premium articles only the loaded sections were searched). Only supported wording stayed:
- Dates corrected: Shenzhen declared a special economic zone in 1979 with some 30,000 inhabitants (not "first SEZ
  1980"); Sapporo laid out in 1871 (not 1869); Bengaluru renamed in 2006 (not 2014); Erebuni founded 783 BCE
  (not 782); Puebla founded 1532 (not 1531); Nagoya castle 1610–1612 by the Owari Tokugawa (not Ieyasu 1612);
  Addis Ababa founded 1887 by Empress Taitu (not 1886 by Menelik); Dar es Salaam 1862; Montevideo two-fifths of
  Uruguayans (not half); Toledo lost the court in 1560; Auckland capital from 1840.
- Status claims corrected: Colombo is the executive and judicial capital (legislature in Sri Jayewardenepura Kotte);
  Taipei is the seat of government but no longer Taiwan's most populous city; Lagos "one of the largest in
  sub-Saharan Africa"; Split "chief city of Dalmatia"; Zagreb "capital and chief city"; Medellín "one of the largest".
- Dropped as unsupported by the page: Bologna "oldest in Europe", Picasso's birth year, Bach as Thomaskantor and
  the "Monday demonstrations", Daimler/Benz first cars, Mackintosh, Cambridge founding story, Sichuan cuisine,
  West Lake UNESCO, Yokohama Chinatown, Kobe beef, Chennai–Toyota–"fourth largest", pearls and biryani, Recife as
  Dutch capital, Pampulha UNESCO, "only surviving wonder", Brisbane 2032, Adelaide "no convicts", Hobart "second
  oldest"/Antarctic, Parliament Hill/Rideau UNESCO, mole poblano, Mérida "white city", Kyiv/Lviv UNESCO, Catherine II
  and the Potemkin Stairs, Tien Shan, Tbilisi springs, "Isfahan is half the world", Persepolis, Jeddah UNESCO,
  Amman "seven hills", Beirut "Paris of the Middle East" and Phoenician port, Aleppo "end of the Silk Road",
  Jinnah's tomb, Faisal Mosque, Dhaka density, Jakarta sinking, gamelan, Magellan's cross, Ulaanbaatar "coldest",
  Nollywood, Aso Rock, Nairobi "only capital with a national park", Swahili, Dakar rally, Tunis medina UNESCO,
  Havana's vintage cars, Santiago's 40 percent, "eternal spring" and the cable-car metro, Cartagena UNESCO, the 1930
  World Cup, Bob Marley (video caption only), Copenhagen "fishing village", Grand-Place and Bruges UNESCO, Antwerp
  "richest city", "Paris of the East", Bratislava coronations 1563–1830, "Jerusalem of Europe", Tirana's painted
  blocks, Mother Teresa and the old bazaar, Tallinn "best preserved", Nicosia "last divided", Wellington's winds and
  "southernmost", Christchurch "most English".
- Slugs: Turin-Italy, Dresden-Germany, Leipzig-Germany, Stuttgart-Germany, Nurnberg, Cardiff-Wales, Nanjing-China,
  Lhasa-China, Nagoya, Bangalore-India, Agra, Port-Said, Adelaide, Hobart-Tasmania-Australia, Lviv-Ukraine,
  Odessa-Ukraine, Astana-Kazakhstan, Almaty-Kazakhstan, Samarkand-Uzbekistan, Isfahan, Jeddah-Saudi-Arabia,
  Yogyakarta-Indonesia, Cebu-City, Abuja-national-capital-Nigeria, Medellin-Colombia, Panama-City, Antwerp-Belgium,
  Luxembourg-capital.

Study-fact total 18960 → 19242 (two facts per item; the 18960 baseline came from the coats-of-arms commit f65d77f8).
