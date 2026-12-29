// Catalogue partagé par la collection, les récompenses et les combats.

// Éléments, fusions et terrains
const EL = {
  "feu": ["Feu","🔥","#e5533d"],
  "eau": ["Eau","💧","#3b8fe0"],
  "terre": ["Terre","🪨","#9a7440"],
  "air": ["Air","☁️","#5fb5bd"]
};
const CB = {
  "air+eau": ["Glace","❄️","#5cc7ee","gèle la cible touchée (elle saute son prochain tour)","gel"],
  "eau+feu": ["Vapeur","♨️","#a692d1","camouflage : ne peut pas être bloquée","cam"],
  "feu+terre": ["Lave","🌋","#d6451f","toxique : toute créature qu’elle blesse meurt","tox"],
  "air+feu": ["Foudre","⚡","#e6b800","initiative : frappe en premier","ini"],
  "eau+terre": ["Bois","🌱","#3fae55","régénération : récupère tous ses PV à la fin de chaque tour","reg"],
  "air+terre": ["Sable","🏜️","#c9a15a","bouclier : ignore les premiers dégâts qu’elle reçoit","bcl"]
};
const DL = {
  "air+eau": ["Glacier","🧊"],
  "eau+feu": ["Geyser","♨️"],
  "feu+terre": ["Volcan","🌋"],
  "air+feu": ["Nuage","⛈️"],
  "eau+terre": ["Forêt","🌲"],
  "air+terre": ["Désert","🏜️"]
};
const LN = {
  "feu": "Énergie feu",
  "eau": "Énergie eau",
  "terre": "Énergie terre",
  "air": "Énergie air"
};

// Créatures élémentaires — nom, coût, attaque, vie et capacité éventuelle
const CREA = {
  "feu": [
    ["Flammèche",1,2,1],
    ["Esprit du feu",3,3,3,"dra"],
    ["Dragon de feu",7,7,7,"dgf"]
  ],
  "eau": [
    ["Écume",1,1,3],
    ["Esprit de l’eau",3,2,4,"dra"],
    ["Dragon des eaux",7,7,7,"dge"]
  ],
  "terre": [
    ["Gravillon",1,1,2],
    ["Esprit de la terre",3,2,4,"dra"],
    ["Dragon de terre",7,7,7,"dgt"]
  ],
  "air": [
    ["Souffle",1,1,2],
    ["Esprit de l’air",3,3,3,"dra"],
    ["Dragon des vents",7,7,7,"dga"]
  ]
};

// Sorts élémentaires — identifiant, nom, coût, cible, description, résumé et coût spécial éventuel
const SP = {
  "feu": [
    ["bdf","Boule de feu",2,"ech","3 dégâts à une créature ou au héros adverse","3 dégâts à une cible"],
    [
      "fou",
      "Fournaise",
      1,
      "mc",
      "+2 attaque à une de tes créatures jusqu’à la fin du tour",
      "+2 attaque ce tour"
    ],
    ["nue","Pluie de feu",3,null,"2 dégâts à toutes les créatures adverses","2 dégâts aux ennemis"],
    [
      "inc",
      "Incendie",
      8,
      null,
      "6 dégâts à toutes les créatures adverses et 4 dégâts au héros adverse",
      "6 dégâts aux ennemis + 4 au héros"
    ],
    ["svf","Braises du savoir",2,null,"pioche 1 carte et gagne 2 PV","Pioche 1 carte, +2 PV au héros"]
  ],
  "eau": [
    [
      "plu",
      "Pluie",
      2,
      null,
      "1 dégât à toutes les créatures adverses et soigne 1 PV à toutes tes créatures",
      "1 dégât aux ennemis, soigne 1 PV aux créatures alliées"
    ],
    [
      "sou",
      "Source de vie",
      2,
      null,
      "+2 PV permanents à toutes tes créatures, et +2 PV à ton héros",
      "+2 PV permanents aux créatures alliées, +2 PV au héros"
    ],
    ["mar","Tourbillon",3,"ech","3 dégâts à une créature ou au héros adverse","3 dégâts à une cible"],
    [
      "tsu",
      "Raz de marée",
      8,
      null,
      "4 dégâts à toutes les créatures adverses ; tes créatures sont entièrement soignées et tu regagnes 4 PV",
      "4 dégâts aux ennemis, soin total"
    ],
    ["sve","Eaux claires",2,null,"pioche 1 carte et gagne 2 PV","Pioche 1 carte, +2 PV au héros"]
  ],
  "terre": [
    ["car","Carapace",2,"mc","+4 PV permanents à une de tes créatures","+4 PV permanents à un allié"],
    [
      "mur",
      "Bénédiction de la terre",
      3,
      null,
      "+2 PV permanents à toutes tes créatures",
      "+2 PV permanents à tes alliés"
    ],
    [
      "ebo",
      "Éboulement",
      4,
      "ech",
      "5 dégâts à une créature adverse ou au héros adverse",
      "5 dégâts à une cible adverse"
    ],
    [
      "sei",
      "Séisme",
      3,
      null,
      "coûte 🪨🪨 + X : X dégâts à toutes les créatures adverses et au héros adverse. X = toute l’énergie qu’il te reste après avoir payé 🪨🪨",
      "X dégâts à tous les adversaires",
      {"terre":2,"any":1}
    ],
    [
      "svt",
      "Souffle de la terre",
      2,
      null,
      "pioche 1 carte et gagne 2 PV",
      "Pioche 1 carte, +2 PV au héros"
    ]
  ],
  "air": [
    ["cou","Vent",2,null,"1 dégât à toutes les créatures adverses","1 dégât aux créatures ennemies"],
    ["bou","Bourrasque",4,"ec","renvoie une créature adverse dans sa main","Renvoie un ennemi en main"],
    ["ven","Tornade",3,"ech","3 dégâts à une créature ou au héros adverse","3 dégâts à une cible"],
    [
      "cyc",
      "Cyclone",
      7,
      null,
      "toutes les créatures adverses retournent dans la main de l’adversaire",
      "Ennemis renvoyés en main"
    ],
    [
      "sva",
      "Souffle d’inspiration",
      2,
      null,
      "pioche 1 carte et gagne 2 PV",
      "Pioche 1 carte, +2 PV au héros"
    ]
  ]
};

// Cartes neutres
const NEU = [
  [
    "pes",
    "Petit esprit",
    1,
    null,
    "Pioche 1 carte à l’invocation. Prend l’élément payé : 🔥☁️ 1/1 · 💧🪨 1/2. Fusion 2/2 pour 2 énergies différentes.",
    "Pioche 1 carte",
    "🌱",
    "c"
  ],
  [
    "pel",
    "Petit élémentaire",
    1,
    null,
    "Prend l’élément payé : 🔥☁️ 2/1 · 💧🪨 1/3. Fusion 1/1 pour 2 énergies différentes.",
    "🔥☁️ 2/1 · 💧🪨 1/3",
    "✨",
    "c"
  ],
  ["ele","Élémentaire",3,null,"","","🌟","c"],
  ["esp","Esprit",3,null,"pioche 1 carte à l’invocation","Pioche 1 carte","💫","c"],
  ["col","Colosse",5,null,"","","🗿","c"],
  [
    "mrl",
    "Mur",
    2,
    null,
    "Défenseur : ne peut pas attaquer. Portée : peut bloquer les créatures qui volent. Coûte 2 énergies. Deux énergies différentes peuvent aussi donner une fusion.",
    "Défenseur · Portée",
    "🧱",
    "c"
  ],
  [
    "drg",
    "Dragon",
    7,
    null,
    "Légendaire. Vol. Prend la forme de l’énergie dépensée : un dragon pur, ou un dragon hybride si tu mélanges deux énergies.",
    "Dragon de l’énergie payée",
    "🐉",
    "c"
  ],
  [
    "tmp",
    "Tempête",
    5,
    null,
    "Inflige 4 dégâts à toutes les créatures adverses.",
    "4 dégâts à tous les ennemis",
    "⛈️"
  ],
  [
    "cri",
    "Cristal d’appel",
    1,
    null,
    "pioche une créature de coût 1 ou 2 de ton deck",
    "Pioche une petite créature",
    "🔮"
  ],
  ["sag","Parchemin",2,null,"pioche 2 cartes","Pioche 2 cartes","📜"],
  ["pro","Prospecteur",1,null,"pioche une énergie de ton deck","Pioche une énergie","⛏️"]
];

// Sorts, créatures et effets de fusion
const HY = {
  "air+eau": [
    "gel",
    "Gel",
    {"eau":1,"air":1,"any":1},
    null,
    "gèle toutes les créatures adverses : elles sautent leur prochain tour",
    "Gèle toutes les créatures ennemies"
  ],
  "eau+feu": [
    "bro",
    "Brouillard brûlant",
    {"eau":1,"feu":1,"any":1},
    null,
    "2 dégâts à toutes les créatures, puis tu pioches 1 carte",
    "2 dégâts à toutes les créatures, pioche 1"
  ],
  "feu+terre": [
    "eru",
    "Éruption",
    {"feu":1,"terre":1,"any":2},
    "ec",
    "5 dégâts à une créature adverse et 2 dégâts au héros adverse",
    "5 dégâts à une créature + 2 au héros"
  ],
  "air+feu": [
    "ecl",
    "Éclair",
    {"air":1,"feu":1,"any":1},
    "ech",
    "3 dégâts à une cible, et une de tes créatures gagne Initiative ce tour",
    "3 dégâts + Initiative à une créature"
  ],
  "eau+terre": [
    "ren",
    "Floraison",
    {"eau":1,"terre":1,"any":1},
    null,
    "soigne 4 PV à toutes tes créatures et à ton héros",
    "Soigne 4 PV à toi et tes créatures"
  ],
  "air+terre": [
    "tem",
    "Rempart de sable",
    {"air":1,"terre":1,"any":1},
    null,
    "+3 PV permanents à toutes tes créatures",
    "+3 PV permanents à tes alliés"
  ]
};
const HC = {
  "air+eau": [
    ["Esprit de glace",3,3,3],
    ["Colosse de glace",5,5,6],
    ["Petit élémentaire de glace",2,2,2]
  ],
  "eau+feu": [
    ["Esprit de vapeur",3,3,3],
    ["Colosse de vapeur",5,5,6],
    ["Petit élémentaire de vapeur",2,1,3]
  ],
  "feu+terre": [
    ["Esprit de lave",3,3,4],
    ["Colosse de lave",5,6,5],
    ["Petit élémentaire de lave",2,2,2]
  ],
  "air+feu": [
    ["Esprit de foudre",3,4,2],
    ["Colosse de foudre",5,6,5],
    ["Petit élémentaire de foudre",2,3,1]
  ],
  "eau+terre": [
    ["Esprit de la forêt",3,3,4],
    ["Colosse de bois",5,5,7],
    ["Petit élémentaire de bois",2,1,3]
  ],
  "air+terre": [
    ["Esprit de sable",3,3,4],
    ["Colosse de sable",5,4,7],
    ["Petit élémentaire de sable",2,1,4]
  ]
};
const FX = {
  "air+eau": ["Blizzard","Neige"],
  "eau+feu": ["Dissolution","Brume acide"],
  "eau+terre": ["Pluie de boue","Croissance"],
  "air+feu": ["Orage","Fumée"],
  "feu+terre": ["Coulée de lave","Pluie de cendres"],
  "air+terre": ["Sables mouvants","Nuage de poussière"]
};

// Types, dragons, caractéristiques de base et noms des esprits
const TYP = {
  "feu": {"d":"de feu","els":["feu"],"cf":"etn","em":"💥","cl":"Colosse de flammes","tp":"Tempête de feu"},
  "eau": {"d":"d’eau","els":["eau"],"cf":"res","em":"🌊","cl":"Colosse des abysses","tp":"Tempête des eaux"},
  "terre": {
    "d": "de terre",
    "els": ["terre"],
    "cf": "rac",
    "em": "🗿",
    "cl": "Colosse de granit",
    "tp": "Tempête tellurique"
  },
  "air": {"d":"d’air","els":["air"],"cf":"raf","em":"🌀","cl":"Colosse des vents","tp":"Tempête des vents"},
  "glace": {"d":"de glace","k":"air+eau","maj":"eau","ab":"gel","em":"🧊","tp":"Tempête de neige"},
  "vapeur": {"d":"de vapeur","k":"eau+feu","maj":"feu","ab":"vap","em":"♨️"},
  "sable": {"d":"de sable","k":"air+terre","maj":"terre","ab":null,"cf":"ave","em":"⏳"},
  "foudre": {"d":"de foudre","k":"air+feu","maj":"air","ab":"cha","em":"⚡"},
  "lave": {"d":"de lave","k":"feu+terre","maj":"feu","ab":"mag","em":"🌋","tp":"Tempête de cendres"},
  "bois": {"d":"de bois","k":"eau+terre","maj":"terre","ab":"veg","em":"🪵","tp":"Tempête de boue"}
};
for (const type of Object.values(TYP)) {
  if (type.k) type.els = type.k.split("+");
}
const DGK = {
  "feu": "dgf",
  "eau": "dge",
  "terre": "dgt",
  "air": "dga"
};
const MST = {
  "mrl": [1,5],
  "drg": [7,7],
  "pes": [1,1],
  "pel": [1,1],
  "ele": [3,3],
  "col": [5,5],
  "esp": [3,3]
};
const ESPN = {
  "bois": "Esprit de la forêt",
  "feu": "Esprit du feu",
  "eau": "Esprit de l’eau",
  "terre": "Esprit de la terre",
  "air": "Esprit de l’air"
};

// Icônes et caractéristiques des petites créatures
const PESI = {
  "feu": "🕯️",
  "eau": "🫧",
  "terre": "🥌",
  "air": "🍃"
};
const PST = {
  "feu": [1,1],
  "air": [1,1],
  "eau": [1,2],
  "terre": [1,2]
};
const PLT = {
  "feu": [2,1],
  "air": [2,1],
  "eau": [1,3],
  "terre": [1,3]
};

// Capacités par élément et par fusion
const KW = {
  "feu": "cha",
  "air": "vol",
  "terre": "pie",
  "eau": "vdv"
};
const FKW = {
  "air+feu": "ini",
  "eau+terre": "reg"
};
const FP = {
  "air+eau": "gel",
  "eau+feu": "cam",
  "air+terre": "bcl",
  "feu+terre": "tox"
};

// Textes des effets et des capacités
const TPX = {
  "gel": "et gèle les survivants",
  "vap": "et tu pioches 1 carte",
  "mag": "et 2 dégâts au héros adverse",
  "cha": "et tes créatures peuvent attaquer ce tour",
  "veg": "et soigne 2 PV à tes créatures et à ton héros"
};
const ABS = {
  "etn": "Étincelle : à l’invocation, 1 dégât au héros adverse",
  "res": "Ressac : à l’invocation, 1 dégât à une créature adverse, puis soigne 1 PV à une de tes créatures ou à ton héros",
  "rac": "Racines : à l’invocation, +1 PV à une autre de tes créatures",
  "raf": "Rafale : à l’invocation, la plus forte créature adverse ne peut pas bloquer ce tour",
  "ave": "Aveuglement : à l’invocation, la plus forte créature adverse perd 2 attaque jusqu’à la fin de son prochain tour",
  "rob": "Robuste : +1 PV",
  "dgf": "À l’invocation : 2 dégâts à toutes les créatures adverses",
  "dge": "À l’invocation : tu regagnes 5 PV et tes créatures sont soignées",
  "dgt": "À l’invocation : +2 PV à tes autres créatures",
  "dga": "Charge. À l’invocation : renvoie en main la plus forte créature adverse",
  "dra": "Pioche 1 à l’invocation",
  "gel": "Gel : la créature qu’elle blesse est gelée et saute son prochain tour",
  "vap": "Pioche 1",
  "mag": "Éruption : quand elle rejoint la défausse, 3 dégâts au héros adverse",
  "cha": "Charge : peut attaquer le tour où elle arrive",
  "veg": "Soigne 2",
  "pro": "Gardien",
  "def": "Défenseur : ne peut pas attaquer",
  "ini": "Initiative d’attaque : quand elle attaque, elle frappe en premier ; si elle détruit son adversaire, elle ne subit aucun dégât",
  "pie": "Piétinement : les dégâts en trop sur un bloqueur passent au héros adverse",
  "reg": "Régénération : récupère tous ses PV à la fin de chaque tour",
  "cam": "Camouflage : ne peut pas être bloquée",
  "elc": "Éclair : à l’invocation, 1 dégât à une créature adverse",
  "bcl": "Bouclier : ignore les premiers dégâts qu’elle reçoit",
  "vdv": "Lien de vie : après les dégâts, si cette créature survit, elle regagne autant de PV qu’elle a infligé de dégâts, sans dépasser ses PV maximum",
  "vol": "Vol : ne peut être bloquée que par une créature qui vole ou qui a Portée",
  "tox": "Toxique : toute créature qu’elle blesse meurt",
  "por": "Portée : peut bloquer les créatures qui volent"
};
