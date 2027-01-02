// English versions of the element notes, by atomic number. The facts are the
// same as in the Russian lists; see their headers for the sources.
const elementStoriesEn = <int, List<String>>{
  1: [
    "Hydrogen is the most abundant chemical element in the universe.",
    "Its spectral lines helped astronomers work out what distant stars are made of.",
    "Ordinary hydrogen has one proton and no neutrons in its nucleus. Deuterium has a neutron in addition to the proton.",
  ],
  2: [
    "Helium was detected in the Sun's spectrum before it was found on Earth.",
    "It has the lowest boiling point of any element.",
    "At normal atmospheric pressure, liquid helium does not freeze even when cooled almost to absolute zero.",
  ],
  3: [
    "Lithium is the lightest metal, considerably lighter than aluminum.",
    "Its name comes from the Greek word for \"stone\" because it was discovered in a mineral.",
    "Lithium salts give some fireworks their red color. The same flame color identifies lithium in the lab.",
  ],
  4: [
    "Beryllium is named after the mineral beryl, a relative of emerald.",
    "It is both light and very stiff for its weight.",
    "X-ray tube windows are made of beryllium. A thin layer of the metal lets X-rays through.",
  ],
  5: [
    "Boron compounds give flames a distinctive green tint.",
    "Boron carbide is one of the hardest materials known.",
    "Adding boron oxide helps laboratory glass withstand sudden temperature changes.",
  ],
  6: [
    "Diamond and graphite are both made of carbon but are structured differently.",
    "Graphene is a layer of carbon one atom thick.",
    "Diamond and graphite have the same chemical makeup. The difference lies in how their atoms are bonded.",
  ],
  7: [
    "Nitrogen makes up about 78% of Earth's atmosphere by volume.",
    "Its name means \"lifeless\": early researchers noticed that it supports neither breathing nor burning.",
    "Bags of chips often contain nitrogen. It displaces oxygen, so the fats oxidize more slowly.",
  ],
  8: [
    "Liquid oxygen is pale blue, although the gas itself is colorless.",
    "Ozone is a three-atom form of oxygen that absorbs some ultraviolet light in the stratosphere.",
    "At its tabulated density, a liter of this gas weighs about 1.43 g.",
  ],
  9: [
    "Fluorine is the most electronegative element in the periodic table.",
    "Its name is linked to fluorite, a mineral long used as a flux.",
    "Fluorite gave fluorescence its name. Some specimens of the mineral glow under ultraviolet light.",
  ],
  10: [
    "Neon signs glow red-orange; other colors come from other gases and coatings.",
    "Neon is very rare in air, so it is extracted by separating liquefied air.",
    "At its tabulated density, a liter of this gas weighs about 0.9 g.",
  ],
  11: [
    "The symbol Na comes from natrium, the Latin name for sodium.",
    "The yellow light of sodium lamps comes from sodium's very bright spectral lines.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 0.97 kg.",
  ],
  12: [
    "Magnesium is one of the lightest structural metals.",
    "A magnesium ion sits at the center of chlorophyll, the green pigment in plants.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 1.74 kg.",
  ],
  13: [
    "Aluminum was once more expensive than gold because it was so hard to obtain in pure form.",
    "A thin oxide film protects aluminum from further corrosion.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 2.7 kg.",
  ],
  14: [
    "Silicon is the second most abundant element in Earth's crust, after oxygen.",
    "Quartz and ordinary sand consist mainly of compounds of silicon and oxygen.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 2.33 kg.",
  ],
  15: [
    "Phosphorus was first isolated in 1669 during a search for the philosopher's stone.",
    "Its name means \"light bearer\": white phosphorus can glow as it slowly oxidizes.",
    "Red phosphorus is on the striking strip of a matchbox. In ordinary safety matches, it is kept apart from the head.",
  ],
  16: [
    "Since antiquity, sulfur has been known as the \"burning stone\" to many people.",
    "Volcanic gas with a distinctive smell often contains sulfur compounds.",
    "The smell of rotten eggs comes from hydrogen sulfide. Pure sulfur has almost no odor.",
  ],
  17: [
    "The name chlorine comes from the Greek word for \"green,\" after the color of the gas.",
    "Chlorine is one of the two elements in ordinary table salt, the other being sodium.",
    "At its tabulated density, a liter of this gas weighs about 3.21 g.",
  ],
  18: [
    "Argon makes up almost 1% of air, yet it went unnoticed for a long time.",
    "Its name means \"lazy\": argon is extremely reluctant to react.",
    "In insulated glazing, argon slows heat transfer between the panes.",
  ],
  19: [
    "The English name potassium comes from potash, and the symbol K from the Latin kalium.",
    "Potassium ions turn a flame violet.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 0.89 kg.",
  ],
  20: [
    "Calcium is the main metal in limestone, marble, and chalk.",
    "Humphry Davy first isolated calcium in 1808.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 1.54 kg.",
  ],
  21: [
    "Scandium is named after Scandinavia, where it was discovered.",
    "Mendeleev predicted its properties and called the future element \"eka-boron\" in advance.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 2.99 kg.",
  ],
  22: [
    "Titanium is named after the Titans of Greek mythology.",
    "Titanium dioxide is one of the most important white pigments.",
    "Titanium dioxide makes many paints and papers white. Its particles scatter light well.",
  ],
  23: [
    "Vanadium is named after Vanadis, one of the names of the Norse goddess Freyja.",
    "Its compounds can be vivid shades of blue, green, yellow, and violet.",
    "At this density, a 10 cm cube would weigh about 6 kg.",
  ],
  24: [
    "The name chromium comes from \"color\" in Greek.",
    "Traces of chromium turn rubies red and emeralds green.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 7.15 kg.",
  ],
  25: [
    "Manganese dioxide was used to decolorize glass as far back as antiquity.",
    "Manganese makes many steels considerably stronger.",
    "In glassmaking, manganese compounds helped remove the unwanted greenish tint caused by iron impurities.",
  ],
  26: [
    "Most of Earth's iron is concentrated in its core.",
    "Iron meteorites gave people metallic iron before they learned to smelt it from ore.",
    "Minerals containing oxidized iron give the surface of Mars its red color.",
  ],
  27: [
    "The name cobalt comes from the German \"Kobold,\" a mountain spirit.",
    "For thousands of years, cobalt pigments have given glass and ceramics a deep blue color.",
    "Cobalt blue withstands high firing temperatures. That is why it can be seen on antique porcelain.",
  ],
  28: [
    "Nickel is named after the \"copper devil\": its ore was long mistaken for copper ore.",
    "It resists corrosion and is part of many stainless alloys.",
    "Iron meteorites often contain nickel along with iron.",
  ],
  29: [
    "The symbol Cu goes back to cuprum, Latin for \"metal of Cyprus\" in origin.",
    "Copper has very high electrical conductivity for a common metal.",
    "The green surface of the Statue of Liberty is a patina that formed on its copper skin.",
  ],
  30: [
    "Brass, an alloy of copper and zinc, was known long before pure zinc was isolated.",
    "Coating steel with zinc is called galvanizing, and it slows corrosion.",
    "Zinc protects steel even at a small scratch because it oxidizes more readily than iron.",
  ],
  31: [
    "Gallium melts at about 30 °C, so it is solid at room temperature.",
    "Under the name \"eka-aluminum,\" Mendeleev predicted its existence and many of its properties.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 5.91 kg.",
  ],
  32: [
    "Germanium is named after Germany.",
    "Mendeleev predicted it before its discovery under the name \"eka-silicon\" in his work.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 5.32 kg.",
  ],
  33: [
    "Arsenic occurs in several forms, including gray, yellow, and black.",
    "Its symbol As comes from an ancient name for the mineral orpiment.",
    "In gallium arsenide crystals, arsenic and gallium form a semiconductor used in LEDs.",
  ],
  34: [
    "Selenium is named after the Moon: Selene was the Greek goddess of the Moon.",
    "Its electrical conductivity changes in light, a property noticed back in the 19th century.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 4.81 kg.",
  ],
  35: [
    "Bromine is the only nonmetal that is liquid at room temperature.",
    "The name comes from \"stench\" in Greek.",
    "Silver bromide is sensitive to light, and film photography relied on it for many decades.",
  ],
  36: [
    "Krypton takes its name from \"hidden\" in Greek.",
    "From 1960 to 1983, the meter was defined by the wavelength of light from krypton-86.",
    "At its tabulated density, a liter of this gas weighs about 3.73 g.",
  ],
  37: [
    "Rubidium was discovered through two bright red lines in its spectrum.",
    "Its name comes from rubidus, \"deep red\" in Latin.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 1.53 kg.",
  ],
  38: [
    "Strontium was first found in a mineral from the Scottish village of Strontian.",
    "Its compounds turn flames bright red.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 2.64 kg.",
  ],
  39: [
    "Yttrium is named after the Swedish village of Ytterby.",
    "Ytterby gave its name to four elements: yttrium, ytterbium, terbium, and erbium.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 4.47 kg.",
  ],
  40: [
    "Zirconium is named after the mineral zircon, known as a gemstone.",
    "It resists corrosion well, even at high temperatures.",
    "Zircon and cubic zirconia are different crystals. Zircon is zirconium silicate, while cubic zirconia is stabilized zirconium dioxide.",
  ],
  41: [
    "Niobium is named after Niobe, daughter of Tantalus in Greek myth.",
    "It was often called columbium, a name still found in older sources.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 8.57 kg.",
  ],
  42: [
    "Molybdenum's name comes from the Greek word for \"lead\": its ores were confused with lead ores.",
    "It stays strong at high temperatures and is used in heat-resistant alloys.",
    "Molybdenum disulfide serves as a dry lubricant. Its crystal layers slide easily over one another.",
  ],
  43: [
    "Technetium was the first element to be made artificially before it was found in nature.",
    "Its name comes from \"artificial\" in Greek.",
    "Technetium's spectral lines in stars showed that elements are still being formed inside them.",
  ],
  44: [
    "Ruthenium is named after Ruthenia, the Latin name for Rus'.",
    "It is one of the platinum group metals.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 12.1 kg.",
  ],
  45: [
    "Rhodium is named from the Greek word for \"rose,\" after the color of some of its compounds.",
    "It is one of the rarest elements in Earth's crust.",
    "Rhodium reflects light well. A thin coating of it gives white gold a bright, cool shine.",
  ],
  46: [
    "Palladium is named after the asteroid Pallas, discovered shortly before the element.",
    "Palladium metal can absorb large amounts of hydrogen.",
    "At this density, a 10 cm cube would weigh about 12 kg.",
  ],
  47: [
    "Silver has the highest electrical conductivity of any element.",
    "The symbol Ag comes from the Latin argentum.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 10.5 kg.",
  ],
  48: [
    "Cadmium was discovered as an impurity in zinc compounds.",
    "Its name is linked to kadmeia, an ancient word for zinc ore.",
    "Some bright yellow pigments in 19th-century paintings are based on cadmium sulfide.",
  ],
  49: [
    "Indium is named not after India but after the indigo line in its spectrum.",
    "It remains a soft metal even at low temperatures.",
    "The transparent conductive coating on many touchscreens contains indium and tin oxides.",
  ],
  50: [
    "Tin and copper make bronze, one of the first alloys people mastered.",
    "In severe cold, white tin can slowly change into a powdery gray form.",
    "Tinplate has a steel base. A thin layer of tin protects it from corrosion.",
  ],
  51: [
    "The symbol Sb comes from stibium, the old Latin name for antimony.",
    "Antimony is a metalloid, with properties between metals and nonmetals.",
    "Ancient craftspeople used the dark mineral stibnite, antimony sulfide, as eye paint.",
  ],
  52: [
    "Tellurium is named from tellus, \"Earth\" in Latin.",
    "It was discovered in Transylvanian gold ores before the element was given a name.",
    "Tellurium and cadmium form a semiconductor used in thin-film solar cells.",
  ],
  53: [
    "Iodine is named from the Greek word for \"violet,\" after the color of its vapor.",
    "It was discovered in 1811 during a study of seaweed ash.",
    "Starch turns dark blue with iodine solution. The color is linked to the spiral structure of amylose.",
  ],
  54: [
    "Xenon means \"foreigner\" or \"stranger\" in Greek.",
    "Xenon was the first noble gas to be made into stable chemical compounds.",
    "In satellite ion thrusters, xenon is turned into charged particles and accelerated by an electric field.",
  ],
  55: [
    "Cesium is named for the sky-blue lines in its spectrum.",
    "It has one of the lowest melting points of any metal.",
    "The second is defined as 9,192,631,770 periods of the radiation from a transition between levels of the cesium-133 atom.",
  ],
  56: [
    "The name barium is linked to \"heavy\" in Greek.",
    "The mineral barite, natural barium sulfate, is known for its high density.",
    "In medicine, barium sulfate is used as a contrast agent because it blocks X-rays well.",
  ],
  57: [
    "Lanthanum takes its name from \"hidden\" in Greek.",
    "It was found in a mineral previously thought to be pure cerium oxide.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 6.15 kg.",
  ],
  58: [
    "Cerium is named after the dwarf planet Ceres, discovered two years earlier.",
    "It was discovered in 1803, almost simultaneously and independently, in Sweden and Germany.",
    "Cerium oxide is used to polish glass, including optical surfaces.",
  ],
  59: [
    "Praseodymium's name comes from \"green twin\" in Greek.",
    "It was isolated by splitting the mysterious \"didymium,\" which proved to be a mix of two elements.",
    "Praseodymium compounds create the green shades of some glasses and ceramic glazes.",
  ],
  60: [
    "With iron and boron, neodymium forms exceptionally strong permanent magnets, which helped make speakers and microphones smaller.",
    "Its name means \"new twin\": in 1885 neodymium and praseodymium were split from \"didymium,\" once thought to be a single element.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 7.01 kg.",
  ],
  61: [
    "Promethium is the only lanthanide with no stable isotopes, and it occurs in nature only in vanishingly small amounts.",
    "It is named after Prometheus. The element was identified among the fission products of uranium in 1945.",
    "Old self-contained power sources turned the decay energy of promethium-147 into electricity.",
  ],
  62: [
    "Samarium-cobalt magnets stay magnetic where ordinary magnets would already be too hot.",
    "Samarium was the first element indirectly named after a person: the mineral samarskite honored mining engineer Vasily Samarsky-Bykhovets.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 7.52 kg.",
  ],
  63: [
    "Europium gives phosphors a rich red glow, and its compounds were long used in color screens.",
    "The element is named after Europe, and its unusually stable Eu²⁺ state sets it apart from most lanthanides.",
    "Some security features on banknotes glow under ultraviolet light thanks to europium compounds.",
  ],
  64: [
    "Gadolinium captures thermal neutrons very effectively: its natural isotope mix has one of the largest capture cross sections.",
    "The name comes from the mineral gadolinite and Finnish chemist Johan Gadolin.",
    "Near room temperature, gadolinium warms noticeably when a strong magnetic field is switched on.",
  ],
  65: [
    "Terbium compounds help phosphors glow green, a color especially important for accurate image reproduction.",
    "Terbium is one of four elements whose names trace back to a single Swedish village, Ytterby.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 8.23 kg.",
  ],
  66: [
    "Dysprosium's name comes from the Greek for \"hard to get at\": separating it from similar rare earths was extremely difficult.",
    "Adding dysprosium helps some neodymium magnets perform better at high temperatures.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 8.55 kg.",
  ],
  67: [
    "Holmium atoms have the largest magnetic moment of any naturally occurring element.",
    "Holmia is the old Latin name for Stockholm, and it gave holmium its name.",
    "The narrow absorption lines of holmium oxide are used to check the wavelength scale of spectrophotometers.",
  ],
  68: [
    "Erbium ions in optical fiber amplify light signals at wavelengths well suited to optical communication.",
    "Erbium salts are a delicate pink, and the element's name, like those of several neighbors, comes from Ytterby.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 9.07 kg.",
  ],
  69: [
    "Thulium is one of the least abundant lanthanides, though it is scattered through many rare earth minerals.",
    "The name refers to Thule, an ancient poetic name for the far north.",
    "Radioactive thulium-170 has served as a radiation source in portable X-ray devices.",
  ],
  70: [
    "Ytterbium's electrical properties can change markedly under pressure, which makes it interesting to solid-state physicists.",
    "Its name again leads to Ytterby: the small village gave names to yttrium, terbium, erbium, and ytterbium.",
    "High-power fiber lasers can use ytterbium-doped glass fiber as the gain medium.",
  ],
  71: [
    "Lutetium is the densest and hardest of the lanthanides.",
    "It is named after Lutetia, the Roman name for Paris. Paris and Vienna disputed who discovered it first.",
    "Lutetium-based crystals in PET scanners turn radiation into brief flashes of light.",
  ],
  72: [
    "Hafnium is named after Hafnia, the Latin name for Copenhagen.",
    "It is almost never found without zirconium: the two are so alike chemically that discovering hafnium took X-ray analysis.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 13.3 kg.",
  ],
  73: [
    "Tantalum is highly resistant to chemical attack, and its name recalls Tantalus of Greek myth.",
    "Tantalum holds out against melting longer than almost any metal: its melting point is above 3,000 °C.",
    "A thin oxide film on tantalum makes compact capacitors possible.",
  ],
  74: [
    "Tungsten has the highest melting point of any metal.",
    "The symbol W comes from the old name wolfram, while the word \"tungsten\" means \"heavy stone\" in Swedish.",
    "In English the element is called tungsten, while its symbol W recalls its other name, wolfram.",
  ],
  75: [
    "Rhenium was not discovered until 1925, the last of the elements that occur naturally in appreciable amounts.",
    "It is named after the Rhine and is valued in heat-resistant alloys for parts that run at high temperatures.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 20.8 kg.",
  ],
  76: [
    "Osmium is the densest natural element: a cubic centimeter of the metal weighs more than 22 grams.",
    "The name comes from the Greek word for \"smell\": a volatile osmium compound has a noticeable odor.",
    "Osmium and iridium are so close in density that comparing them requires very precise measurements.",
  ],
  77: [
    "Iridium is named after Iris, goddess of the rainbow, because its salts can have many different bright colors.",
    "It is one of the most corrosion-resistant metals, and its rarity and durability make it a notable platinum group member.",
    "An iridium-rich layer helped link the mass extinction at the end of the Cretaceous to an asteroid impact.",
  ],
  78: [
    "Platinum's name literally means \"little silver\": Spanish prospectors at first saw it as a nuisance mixed in with silver.",
    "Platinum speeds up chemical reactions well while barely being used up, which makes it especially valuable as a catalyst.",
    "Until 2019, the international standard for the kilogram was a cylinder of platinum-iridium alloy.",
  ],
  79: [
    "Gold is one of the few metals with a vivid color of its own, as most metals are silvery gray.",
    "It is so workable that a small amount can be drawn into extraordinarily fine wire or beaten into a sheet.",
    "The thinnest gold leaf lets light through. Looking through it, you can see a greenish-blue tint.",
  ],
  80: [
    "Mercury is the only metal that stays liquid under standard conditions.",
    "The symbol Hg comes from hydrargyrum, Latin for \"liquid silver,\" not from the element's modern name.",
    "Mercury has especially high surface tension, so its drops readily take an almost spherical shape.",
  ],
  81: [
    "Thallium was discovered by a bright green line in its spectrum. Its name comes from \"green shoot\" in Greek.",
    "It behaves chemically like the heavy alkali metals, although it sits in a completely different part of the table.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 11.8 kg.",
  ],
  82: [
    "Lead's symbol Pb preserves its Latin name, plumbum, which also gave us the word \"plumbing\" in English.",
    "The ancient Romans used lead widely in pipes and vessels long before its chemistry was understood.",
    "The proportions of lead isotopes in ancient minerals help geologists determine their age.",
  ],
  83: [
    "Bismuth expands as it solidifies, a property rare in metals that it shares with water.",
    "Its crystals can shimmer in rainbow colors because of a thin oxide film on the surface.",
    "At its tabulated density, a 10 cm cube of this substance would weigh about 9.81 kg.",
  ],
  84: [
    "Marie and Pierre Curie named polonium after Poland, Marie Skłodowska-Curie's homeland.",
    "It was the first element the Curies discovered while studying the unusual radioactivity of uranium ore.",
    "The first two radioactive elements the Curies reported in 1898 were polonium and radium. Three table cells separate them.",
  ],
  85: [
    "Astatine is the rarest natural element: Earth's crust is estimated to hold less than a gram of it at any one time.",
    "The name means \"unstable,\" as astatine has no stable isotopes.",
    "Among the halogens, astatine sits between iodine and tennessine. Neither of the group's bottom two elements has a stable isotope.",
  ],
  86: [
    "Radon is a noble gas produced in the radioactive decay chains of radium.",
    "It was first called \"radium emanation,\" and the existence of the new gas was noticed in 1900.",
    "Radon forms in the decay chains of other elements and can escape from rocks into the air.",
  ],
  87: [
    "Marguerite Perey discovered francium in 1939. It was the last natural element to be found.",
    "Its atoms are extremely short-lived, so no one can ever see a visible piece of francium.",
    "Francium ends the column of alkali metals that begins with lithium. It is the first element of the seventh period.",
  ],
  88: [
    "Marie and Pierre Curie discovered radium in 1898 in residues left from processing uranium ore.",
    "The name means \"ray\" and reflects the radioactivity of the new substance, which amazed researchers.",
    "Radium and barium are so alike chemically that separating them was one of researchers' biggest challenges.",
  ],
  89: [
    "Actinium is named from the Greek word for \"ray,\" another trace of the early days of radioactivity research.",
    "Its discovery in 1899 is usually credited to André-Louis Debierne.",
    "Actinium gave its name to a whole series of elements, the actinides, usually placed in the table's bottom row.",
  ],
  90: [
    "Thorium bears the name of Thor, the Norse god of thunder.",
    "Jöns Jacob Berzelius discovered it in a Norwegian mineral in 1828.",
    "Thorium's name comes from Norse mythology. The element honors Thor, the god of thunder.",
  ],
  91: [
    "Protactinium is so named because it decays into actinium: literally, it is the \"precursor of actinium\" by name.",
    "It is so rare that ordinary rock in Earth's crust holds far less of it than gold.",
    "The name protactinium means \"precursor of actinium.\" Decay of protactinium-231 produces actinium-227.",
  ],
  92: [
    "Uranium was named after Uranus soon after the planet's discovery, and in 1789 Klaproth extracted its oxide from a mineral.",
    "The decay of natural uranium and thorium contributes significantly to Earth's internal heat.",
    "Uranium's two natural isotopes give geologists two independent clocks for dating a single zircon crystal.",
  ],
  93: [
    "Neptunium is named after Neptune, the planet next after Uranus, reflecting its place in the table.",
    "It was the first transuranium element discovered, meaning an element heavier than uranium.",
    "Neptunium was the first element in the table beyond uranium. Atoms with more than 92 protons are called transuranium elements.",
  ],
  94: [
    "Plutonium is named after Pluto, continuing the planetary sequence of uranium and neptunium.",
    "Its existence was reported in 1941, and its chemistry was first studied using literally microscopic amounts.",
    "Heat from decaying plutonium-238 powered the Voyager spacecraft far from the Sun.",
  ],
  95: [
    "Americium is named after the Americas, by analogy with europium, which sits above it in the table.",
    "Glenn Seaborg's group discovered the element in 1944, and its existence was at first kept secret.",
    "Tiny amounts of americium-241 are used in some smoke detectors, where its radiation ionizes the air.",
  ],
  96: [
    "Curium honors both Marie and Pierre Curie, a rare case of a name dedicated to a scientific couple.",
    "Discovered in 1944, it was one of the first artificially produced actinides.",
    "The name curium commemorates two scientists, Marie and Pierre Curie.",
  ],
  97: [
    "Berkelium is named after the city of Berkeley, where it was first made in 1949.",
    "Berkelium is hardly found outside research labs, as it is made only in tiny amounts.",
    "The symbol Bk sets berkelium apart from boron, B, and bromine, Br. The k comes from the middle of the name Berkelium.",
  ],
  98: [
    "Californium is named after the state and the University of California, where it was discovered in 1950.",
    "Its nuclei can emit neutrons, which makes the element especially interesting to nuclear physics.",
    "In portable neutron sources, californium-252 helps analyze the composition of rocks.",
  ],
  99: [
    "Einsteinium honors Albert Einstein, although no element bore his name during his lifetime.",
    "It was first identified in 1952, and even today it is handled only in trace amounts.",
    "Einsteinium was first detected at the same time as fermium. Their atomic numbers differ by one.",
  ],
  100: [
    "Fermium is named after Enrico Fermi and was first detected in 1952.",
    "So little of it is made that fermium is studied using individual atoms and microscopic samples.",
    "The name fermium recalls Enrico Fermi, who received the 1938 Nobel Prize in Physics.",
  ],
  101: [
    "Mendelevium was the first element named after a Russian scientist, Dmitri Mendeleev.",
    "When it was discovered in 1955, researchers had only a handful of atoms of the new element.",
    "At the time of mendelevium's discovery, researchers had only a tiny number of atoms of the new element.",
  ],
  102: [
    "Nobelium is named after Alfred Nobel, but its discovery was long disputed among several laboratories.",
    "All nobelium isotopes are short-lived, and the longest-lived last only tens of minutes.",
    "Nobelium shares a column with ytterbium in the rows set below the table. Both can show a +2 oxidation state.",
  ],
  103: [
    "Lawrencium is named after Ernest Lawrence, creator of the cyclotron.",
    "It ends the actinide series, and its electron structure turned out to differ from what the simple school rule predicts.",
    "The name lawrencium honors Ernest Lawrence, inventor of the cyclotron, a charged particle accelerator.",
  ],
  104: [
    "Rutherfordium honors Ernest Rutherford, who showed that the atom has a compact nucleus.",
    "The name was settled only in 1997, after a long dispute between Soviet and American teams over the discovery.",
    "Rutherfordium opens the seventh-period transition metals. Its group includes titanium, zirconium, and hafnium.",
  ],
  105: [
    "Dubnium is named after Dubna, near Moscow, a center of superheavy element research.",
    "Its name was also a compromise after an international dispute over priority of discovery.",
    "Older publications use the symbol Ha, from the name \"hahnium.\" Today element 105 has the symbol Db.",
  ],
  106: [
    "Seaborgium is named after Glenn Seaborg, a rare case of an element named for a living person.",
    "This superheavy element was first made in 1974, and all its known isotopes are radioactive.",
    "Seaborgium's group includes chromium, molybdenum, and tungsten. They can be compared even with only single seaborgium atoms.",
  ],
  107: [
    "Bohrium is named after Niels Bohr, one of the creators of the quantum model of the atom.",
    "It was first synthesized in Darmstadt in 1981 and has not been found in nature.",
    "Bohrium honors Niels Bohr. In his model of the atom, an electron could occupy only certain energy levels.",
  ],
  108: [
    "Hassium is named after Hesse, the German state known in Latin as Hassia.",
    "Its detection in 1984 was another milestone for the Darmstadt laboratory.",
    "Hassium forms a volatile oxide. This links it to osmium, which is in the same group.",
  ],
  109: [
    "Meitnerium is named after Lise Meitner, the physicist who explained nuclear fission.",
    "It was first synthesized in 1982, and the known meitnerium atoms live only very briefly.",
    "Lise Meitner, whose name the element bears, explained nuclear fission together with Otto Frisch.",
  ],
  110: [
    "Darmstadtium is named after the city of Darmstadt, where it was made in 1994.",
    "There is no \"sample in a test tube\" of this element: its properties are inferred from rare decay chains of single atoms.",
    "Darmstadtium is named after the German city where its neighbors roentgenium and copernicium were also discovered.",
  ],
  111: [
    "Roentgenium is named after Wilhelm Röntgen, who discovered X-rays.",
    "The first roentgenium atoms were made in 1994, and all its known isotopes decay quickly.",
    "Wilhelm Röntgen, for whom the element is named, was the first winner of the Nobel Prize in Physics.",
  ],
  112: [
    "Copernicium is named after Nicolaus Copernicus, and IUPAC approved the name in 2010.",
    "Its chemistry is interesting because relativistic effects are especially pronounced in such a heavy atom.",
    "The element took its name from Copernicus, and the symbol Cn was chosen after discussion of the initial proposal, Cp.",
  ],
  113: [
    "Nihonium comes from \"Nihon,\" the Japanese name for Japan. It is the first element named for an Asian country.",
    "IUPAC credited Japan's RIKEN center with discovering nihonium and approved the name in 2016.",
    "Nihonium was the first element whose discovery an international commission credited to a team from Asia.",
  ],
  114: [
    "Flerovium is named after the Flerov Laboratory of Nuclear Reactions in Dubna.",
    "It is one of the superheavy elements where physicists seek the \"island of stability,\" a region of relatively long-lived nuclei.",
    "Flerovium's temporary symbol, Uuq, used the first letters of the roots for \"one,\" \"one,\" and \"four\" in that order.",
  ],
  115: [
    "Moscovium is named after the Moscow region, home to Dubna.",
    "IUPAC approved the name and the symbol Mc in 2016 after an international group of scientists verified the discovery.",
    "Before getting a permanent name, the element was labeled Uup. The three letters stood for the digits 1, 1, and 5 of its atomic number.",
  ],
  116: [
    "Livermorium is named after the city of Livermore and the Lawrence Livermore National Laboratory in California.",
    "Its name highlights the international cooperation between laboratories in Dubna and Livermore.",
    "In group 16, livermorium has familiar column neighbors: oxygen, sulfur, and selenium. These elements are called chalcogens.",
  ],
  117: [
    "Tennessine is named after the state of Tennessee, whose laboratories helped make the element.",
    "Despite its place below the halogens, tennessine is known only from a few atoms and short decay chains.",
    "The element's temporary name was ununseptium, with the symbol Uus. They encoded the number 117.",
  ],
  118: [
    "Oganesson is named after Yuri Oganessian, a leader in superheavy element research.",
    "It completes the table's seventh period, and IUPAC approved its name and the symbol Og in 2016.",
    "The table's last cell holds the heaviest member of the helium and neon group. Its appearance in bulk can only be calculated so far.",
  ],
};
