return table.freeze({
	ItemTag = "RR_Item", EnemyTag = "RR_Enemy", CorpseTag = "RR_Corpse",
	LightTag = "RR_StreetLight", TrainTag = "RR_Train",
	Reach = 16, HoldDistance = 7, DragRate = 20, DragTimeout = 1,
	RailClearance = 12, PlacementAttempts = 32,
	Ammo = { AmmunitionAK47 = "ak47", AmmunitionGun = "gun", AmmunitionMiniGun = "minigun",
		AmmunitionRocketLauncher = "rocketlauncher", AmmunitionShotGun = "shotgun" },
	Recyclable = { WoodenChair = true, Battery = true, ["Small Table"] = true,
		["Old Table"] = true, Chair = true, Gramophone = true },
})
