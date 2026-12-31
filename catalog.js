// Stash Journal suggestion catalog (New York adult-use market), used alongside what the team has already logged.
// Sources: The Flowery NY menu and site, Leafly's New York brand roundups (2024-2025), plus widely known strain names.
// Edit freely: add a line, keep the spelling you want everyone to use.
window.CATALOG = {
  updated: "2026-12-31",
  // The Flowery NY locations (from the store's site); staff pick theirs under Account
  stores: ["Bronx", "Brooklyn", "Chinatown", "East Village", "Haverstraw", "Midtown", "Newburgh", "Queens", "SoHo", "Staten Island", "Staten Island – Richmond Ave", "Upper West Side", "West Village"],
  brands: [
    "5Boro", "Alibi", "Ayrloom", "Branson", "Budcracker Blvd.", "Budega", "Camino", "Cannabals", "Cannatela", "Certz",
    "Chef for Higher", "Cookies", "DabGo", "Dank", "Doobie Labs", "DOJA", "Dr. Midtown", "Elev8 Seeds", "Farmer Jim", "Fernway",
    "FLAV", "Florist Farms", "Frosty Gardens", "Gezoont Goodies", "Good Times", "GUMBO", "Harney Brothers", "Heady Tree", "Hepworth", "Highly Elevated",
    "Hudson Cannabis", "Jaunty", "Java Sprout Farm", "Kiva", "Legacy Adventures NYC", "Level", "Lobo", "Lost Farm", "Maine Trees", "MFNY",
    "MFUSED", "Mother Exotic Flower", "Naturae", "Noizey", "Off Hours", "OG Presidential", "Olio", "Packs", "Pinks Products", "Plug N Play",
    "Rec Roots", "Rolling Green", "Ruby Farms", "Runtz", "Select", "Sensei Cultivation", "Silly Nice", "Space Cow", "Spritz Flower", "STA Exotic",
    "STIIIZY", "SUPER DOPE", "Synergy", "Tarot Tokes", "The Mechanic Farm", "To The Moon", "Toke Folks", "Trap To Table", "TribeTokes", "Urbanxtracts",
    "Vitabudz", "Weekenders", "Wyld", "Zizzle"
  ],
  // starter suggestions for the "Other" type description
  otherTypes: ["Moon Rocks", "Kief", "Shake", "Smalls", "Rosin", "Infused Honey", "Infused Syrup", "Infused Butter", "Drink Mix Powder", "Breath Strips", "Mints", "Chewing Gum", "Transdermal Patch", "Bath Bomb", "Suppository"],
  // strain: leaning (only where it's well established; "" = varies by grower)
  strains: {
    "Acapulco Gold": "Sativa", "Afghan Kush": "Indica", "Alien OG": "Hybrid", "Amnesia Haze": "Sativa", "Animal Cookies": "Indica-leaning",
    "Animal Mints": "Hybrid", "Apple Fritter": "Hybrid", "Apple Jack": "Sativa-leaning", "Apples and Bananas": "Hybrid", "Ayo": "",
    "Banana Kush": "Indica-leaning", "Banana OG": "Indica-leaning", "Banana Punch": "Hybrid", "Berry White": "Indica-leaning", "Biscotti": "Indica-leaning",
    "Black Cherry Punch": "Indica-leaning", "Black Runtz": "Indica-leaning", "Blackberry Kush": "Indica", "Blue Cheese": "Indica-leaning", "Blue Dream": "Sativa-leaning",
    "Blue Zushi": "Hybrid", "Blueberry": "Indica", "Blueberry Muffin": "Hybrid", "Bubba Kush": "Indica", "Bubble Gum": "Hybrid",
    "Cake Batter": "Indica-leaning", "Candy Land": "Sativa-leaning", "Cereal Milk": "Hybrid", "Chemdawg": "Hybrid", "Cherry Pie": "Hybrid",
    "Chocolope": "Sativa", "Clementine": "Sativa", "Cookies and Cream": "Hybrid", "Critical Mass": "Indica", "Durban Poison": "Sativa",
    "Do-Si-Dos": "Indica-leaning", "Dream Queen": "Sativa-leaning", "Forbidden Fruit": "Indica-leaning",
    "Fruity Pebbles": "Hybrid", "Fruit Punch": "Hybrid", "Gary Payton": "Hybrid", "Gelato": "Hybrid", "Gelato 33": "Hybrid",
    "Gelato 41": "Hybrid", "Gelato Cake": "Indica-leaning", "Ghost Train Haze": "Sativa", "Girl Scout Cookies": "Hybrid", "God's Gift": "Indica",
    "Golden Goat": "Sativa-leaning", "Gorilla Glue #4": "Hybrid", "Granddaddy Purple": "Indica",
    "Grape Ape": "Indica", "Grape Gas": "Hybrid", "Grape Pie": "Indica-leaning", "Green Crack": "Sativa", "Guava": "Hybrid",
    "Guava Lato": "Hybrid", "Harlequin": "", "Headband": "Hybrid", "Hindu Kush": "Indica", "Ice Cream Cake": "Indica-leaning",
    "Island Sweet Skunk": "Sativa", "Jack Herer": "Sativa", "Jealousy": "Hybrid", "Jet Fuel": "Sativa-leaning", "Juicy Fruit": "Hybrid",
    "Kosher Kush": "Indica", "Kush Mints": "Hybrid", "LA Confidential": "Indica", "Larry OG": "Hybrid", "Lava Cake": "Indica-leaning",
    "Lemon Cherry Gelato": "Hybrid", "Lemon Haze": "Sativa", "Lemon Kush": "Hybrid", "Lemon OG": "Hybrid", "Lemon Skunk": "Sativa-leaning",
    "MAC": "Hybrid", "Mango Kush": "Hybrid", "Master Kush": "Indica", "Maui Wowie": "Sativa",
    "Mendo Breath": "Indica", "Mimosa": "Sativa-leaning", "Motorbreath": "Indica-leaning", "Northern Lights": "Indica", "Obama Runtz": "Hybrid",
    "OG Kush": "Hybrid", "Orange Cookies": "Hybrid", "Orange Creamsicle": "Hybrid", "Papaya": "Indica-leaning", "Peanut Butter Breath": "Hybrid",
    "Pineapple Express": "Hybrid", "Pink Runtz": "Hybrid", "Platinum OG": "Indica", "Purple Haze": "Sativa", "Purple Punch": "Indica",
    "Purple Urkle": "Indica", "Runtz": "Hybrid", "Sherbert": "Indica-leaning", "Sherblato": "Hybrid", "Skywalker OG": "Indica-leaning",
    "Slurricane": "Indica", "Sour Diesel": "Sativa", "Sour Kosher": "", "Sour Tangie": "Sativa", "Strawberry Banana": "Hybrid",
    "Strawberry Cough": "Sativa", "Sundae Driver": "Hybrid", "Super Lemon Haze": "Sativa", "Super Silver Haze": "Sativa", "Superboof": "Hybrid",
    "Tangie": "Sativa", "Tropicana Cookies": "Sativa-leaning", "Trainwreck": "Sativa-leaning", "Triangle Kush": "Indica-leaning", "Wedding Cake": "Indica-leaning",
    "White Runtz": "Hybrid", "White Truffle": "Indica-leaning", "White Widow": "Hybrid", "Zkittlez": "Indica-leaning", "Zoap": "Hybrid",
    "ACDC": "", "Cannatonic": "", "Charlotte's Web": "", "Ringo's Gift": "", "Sour Space Candy": ""
  },
  // real product names seen on The Flowery NY menu; brand -> products
  products: {
    "Ayrloom": ["Honey Crisp Cider Beverage 5mg 1:1", "Honey Crisp Cider Beverage 10mg 2:1", "Lemonade Beverage 10mg 2:1", "Black Cherry Beverage 10mg 2:1", "Vanilla Cola 2:1 Singles", "Pillow Talk 10pk Gummies 2:1 Indica", "High Dose Drops 1000mg", "Everyday Drops Tincture 150mg", "Revive THC Balm", "Restore THC Balm", "Rescue THC Balm", "Cereal Milk All-In-One Vape 1g"],
    "Camino": ["Midnight Blueberry 5:1 Sleep Gummies 20pk", "Watermelon Lemonade Bliss Gummies 20pk", "Wild Berry Chill Gummies 20pk", "Yuzu Lemon 5:5 Balance Gummies 20pk"],
    "Off Hours": ["Mellow Blue Raspberry 10:2:2 Gummies 10pk", "Euphoric Watermelon Lemonade 10:4 Sour Gummies 10pk", "Awaken Orangeade 10:4:2 Sour Gummies 10pk"],
    "Lost Farm": ["Juicy Peach x Mimosa Live Resin Gummies 10pk", "Dragonfruit x Frosé Live Resin Gummies 10pk"],
    "Florist Farms": ["Black Runtz 7pk Prerolls"],
    "Ruby Farms": ["Doobies Sour Tangie 7pk Prerolls", "Classics White Widow 7pk Prerolls"],
    "Packs": ["Jetpacks FJ3 Cereal Milk 5pk Infused Prerolls"],
    "Cookies": ["Berniehana Butter Infused Prerolls 5pk", "Triple Scoops Diamond Infused Prerolls 5pk"],
    "Level": ["Protab Indica 5pk 20mg Tablets", "Protab Sativa 5pk 20mg Tablets", "Lights Out THC:CBN:CBG Tablets 100mg"],
    "MFNY": ["Oishii #4 Live Resin Badder"],
    "MFUSED": ["Super Fog Twisted Rainbow Cloud AIO 2g"]
  },
  // naming pattern per product type, so names come out the same way every time ({strain} is filled in)
  patterns: {
    flower: ["{strain} 3.5g", "{strain} 7g", "{strain} 14g", "{strain} 28g", "{strain} 1g"],
    preroll: ["{strain} 1g Preroll", "{strain} 0.5g Preroll", "{strain} 5pk Prerolls", "{strain} 7pk Prerolls", "{strain} Infused Preroll 1g", "{strain} Infused 5pk Prerolls"],
    vape: ["{strain} All-In-One Vape 1g", "{strain} All-In-One Vape 0.5g", "{strain} 510 Cart 1g", "{strain} 510 Cart 0.5g", "{strain} Live Resin Cart 1g", "{strain} Live Rosin Cart 0.5g", "{strain} Pod 1g"],
    edible: ["{strain} Gummies 10pk 100mg", "{strain} Live Resin Gummies 10pk", "{strain} Chocolate 100mg"],
    drink: ["{strain} Beverage 5mg", "{strain} Beverage 10mg"],
    concentrate: ["{strain} Live Rosin 1g", "{strain} Live Resin Badder 1g", "{strain} Live Resin Sugar 1g", "{strain} Diamonds 1g", "{strain} Shatter 1g"],
    hash: ["{strain} Hash 1g", "{strain} Bubble Hash 1g", "{strain} Temple Ball 1g", "{strain} Hash Hole 1g"],
    tincture: ["{strain} Tincture 1000mg", "{strain} Tincture 300mg"],
    topical: ["{strain} Balm", "{strain} Lotion"],
    capsule: ["{strain} Capsules 10pk 100mg", "{strain} Tablets 10pk 100mg"],
    other: []
  }
};
