export type TowerInstance = {
	UUID: string,
	Name: string,
	Rarity: string,	
	
	Trait: string,
	Artifact: string,
	Level: number,
	Experience: number,
	IsAscended: boolean,
	Duplicates: number
}

local TowerInfo = {
	["Luffy"] = {
		["Name"] = "Luffy",
		["Rarity"] = "Common",
		["Evolution"] = "Luffy (Gear 2)"
	},
	["Luffy (Gear 2)"] = {
		["Name"] = "Luffy (Gear 2)",
		["Rarity"] = "Rare",
	},
	["Usopp"] = {
		["Name"] = "Usopp",
		["Rarity"] = "Common",
	},
	["Nami"] = {
		["Name"] = "Nami",
		["Rarity"] = "Rare",
	},
	["Zoro"] = {
		["Name"] = "Zoro",
		["Rarity"] = "Rare",
	},
	["Sanji"] = {
		["Name"] = "Sanji",
		["Rarity"] = "Rare",
	},
	["Chopper"] = {
		["Name"] = "Chopper",
		["Rarity"] = "Epic",
	},
	["Brook"] = {
		["Name"] = "Brook",
		["Rarity"] = "Epic",
	},
	["Enel"] = {
		["Name"] = "Enel",
		["Rarity"] = "Legendary",
	},
	["Mihawk"] = {
		["Name"] = "Mihawk",
		["Rarity"] = "Mythic",
	},
	["Usopp (Drip)"] = {
		["Name"] = "Usopp (Drip)",
		["Rarity"] = "Secret",
	},
	["Arbby"] = {
		["Name"] = "Arbby",
		["Rarity"] = "Common",
	},
	["Arbby (Dragon)"] = {
		["Name"] = "Arbby (Dragon)",
		["Rarity"] = "Rare",
	},
	["Anton"] = {
		["Name"] = "Anton",
		["Rarity"] = "Common",
	},
	["Anton (Overcharged)"] = {
		["Name"] = "Anton (Overcharged)",
		["Rarity"] = "Rare",
	},
	["NatNat"] = {
		["Name"] = "NatNat",
		["Rarity"] = "Rare",
	},
	["Gian"] = {
		["Name"] = "Gian",
		["Rarity"] = "Rare",
	},
	["Gian (Robox)"] = {
		["Name"] = "Gian (Robox)",
		["Rarity"] = "Epic",
	},
	["Zach"] = {
		["Name"] = "Zach",
		["Rarity"] = "Epic",
	},
	["Zach (Power Core)"] = {
		["Name"] = "Zach (Power Core)",
		["Rarity"] = "Legendary",
	},
	["Mr. Dickinson"] = {
		["Name"] = "Mr. Dickinson",
		["Rarity"] = "Legendary",
	},
	["Sun Wukong"] = {
		["Name"] = "Sun Wukong",
		["Rarity"] = "Mythic",
	},
	["Heal Kid"] = {
		["Name"] = "Heal Kid",
		["Rarity"] = "Secret",
	},
	["Mumen Rider"] = {
		["Name"] = "Mumen Rider",
		["Rarity"] = "Common",
	},
	["Metal Bat"] = {
		["Name"] = "Metal Bat",
		["Rarity"] = "Rare",
	},
	["Sonic"] = {
		["Name"] = "Sonic",
		["Rarity"] = "Epic",
	},	
	["Garou"] = {
		["Name"] = "Garou",
		["Rarity"] = "Legendary",
	},
	["Saitama (Pajamas)"] = {
		["Name"] = "Saitama (Pajamas)",
		["Rarity"] = "Mythic",
	},
	["Boros"] = {
		["Name"] = "Boros",
		["Rarity"] = "Mythic",
	},
	["Watchdog Man"] = {
		["Name"] = "Watchdog Man",
		["Rarity"] = "Legendary",
	},
	["Boros (Unleashed)"] = {
		["Name"] = "Boros (Unleashed)",
		["Rarity"] = "Godly",
	},
	["Boros (Meteoric Burst)"] = {
		["Name"] = "Boros (Meteoric Burst)",
		["Rarity"] = "Celestial",
	},
	["King"] = {
		["Name"] = "King",
		["Rarity"] = "Secret",
	},
	["The Admin"] = {
		["Name"] = "The Admin",
		["Rarity"] = "Immortal",
	},
}


return TowerInfo
