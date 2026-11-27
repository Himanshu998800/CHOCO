-- DRAFT match-shop prices. Owner balance review is still required before release.
-- Prices are paid with temporary Match Cash earned from NPC chocolate sales.
-- Tool and consumable effects are server validated; permanent Choco Coins are not used here.
return table.freeze({
	BalanceApproved = false, -- Set true only after the owner approves every listed shop price.
	HealingItems = table.freeze({
		Bandage = table.freeze({Name = "Bandage", Price = 10, ConsumableId = "Bandage"}),
		FirstAidKit = table.freeze({Name = "First Aid Kit", Price = 28, ConsumableId = "FirstAidKit"}),
		RevivalKit = table.freeze({Name = "Revival Kit", Price = 75, ConsumableId = "RevivalKit"}),
		HealingPotion = table.freeze({Name = "Healing Potion", Price = 22, ConsumableId = "HealingPotion"}),
		SpeedBoostPotion = table.freeze({Name = "Speed Boost Potion", Price = 30, ConsumableId = "SpeedBoostPotion"}),
		JumpBoostPotion = table.freeze({Name = "Jump Boost Potion", Price = 30, ConsumableId = "JumpBoostPotion"}),
		DamageBoostPotion = table.freeze({Name = "Damage Boost Potion", Price = 40, ConsumableId = "DamageBoostPotion"}),
	}),
	Weapons = table.freeze({
		Knife = table.freeze({Name = "Knife", Price = 15, ToolTemplate = "Knife"}),
		LollipopHammer = table.freeze({Name = "Lollipop Hammer", Price = 25, ToolTemplate = "LollipopHammer"}),
		CocoaScepter = table.freeze({Name = "Cocoa Scepter", Price = 76, ToolTemplate = "CocoaScepter"}),
		GumdropBow = table.freeze({Name = "Gumdrop Bow", Price = 56, ToolTemplate = "GumdropBow"}),
		MarshmallowBlaster = table.freeze({Name = "Marshmallow Blaster", Price = 45, ToolTemplate = "MarshmallowBlaster"}),
		Sword = table.freeze({Name = "Sword", Price = 25, ToolTemplate = "Sword"}),
		DesertEagle = table.freeze({Name = "Desert Eagle", Price = 45, ToolTemplate = "DesertEagle"}),
		Revolver = table.freeze({Name = "Revolver", Price = 48, ToolTemplate = "Revolver"}),
		SemiAutomaticPistol = table.freeze({Name = "Semi-Automatic Pistol", Price = 42, ToolTemplate = "SemiAutomaticPistol"}),
		PumpShotgun = table.freeze({Name = "Pump Shotgun", Price = 62, ToolTemplate = "PumpShotgun"}),
		BarrelShotgun = table.freeze({Name = "Barrel Shotgun", Price = 58, ToolTemplate = "BarrelShotgun"}),
		sk12 = table.freeze({Name = "SK12", Price = 64, ToolTemplate = "sk12"}),
		ump = table.freeze({Name = "UMP", Price = 68, ToolTemplate = "ump"}),
		m416 = table.freeze({Name = "M416", Price = 82, ToolTemplate = "m416"}),
		akm = table.freeze({Name = "AKM", Price = 78, ToolTemplate = "akm"}),
		p90 = table.freeze({Name = "P90", Price = 88, ToolTemplate = "p90"}),
		minimum = table.freeze({Name = "Mini Blaster", Price = 105, ToolTemplate = "minimum"}),
		laserGun = table.freeze({Name = "Laser Gun", Price = 96, ToolTemplate = "laserGun"}),
		rocketLauncher = table.freeze({Name = "Cocoa Rocket Launcher", Price = 125, ToolTemplate = "rocketLauncher"}),
		grenadeLaucher = table.freeze({Name = "Candy Grenade Launcher", Price = 118, ToolTemplate = "grenadeLaucher"}),
	}),
})
