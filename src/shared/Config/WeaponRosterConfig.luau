-- Original candy-fantasy weapons with draft abstract match-only game stats.
-- Owner balance review is still required before release; these are not real-world weapon specifications.
return table.freeze({
	BalanceApproved = false, -- Draft values remain unavailable until the owner approves the balance.
	Weapons = {
		{Id = "Knife", Name = "Knife", Damage = 25, Range = 14, FireRate = 1.1, Class = "Melee"},
		{Id = "LollipopHammer", Name = "Lollipop Hammer", Class = "Melee", Damage = 36, Range = 18, FireRate = 0.85},
		{Id = "CocoaScepter", Name = "Cocoa Scepter", Class = "Magic", Damage = 22, Range = 100, FireRate = 2.4},
		{Id = "GumdropBow", Name = "Gumdrop Bow", Class = "Ranged", Damage = 34, Range = 125, FireRate = 1.0},
		{Id = "MarshmallowBlaster", Name = "Marshmallow Blaster", Class = "Blaster", Damage = 38, Range = 140, FireRate = 1.3},
		{Id = "Sword", Name = "Sword", Damage = 36, Range = 18, FireRate = 0.85, Class = "Melee"},
		{Id = "DesertEagle", Name = "Desert Eagle", Damage = 38, Range = 140, FireRate = 1.3, Class = "Blaster"},
		{Id = "Revolver", Name = "Revolver", Damage = 44, Range = 130, FireRate = 1.0, Class = "Blaster"},
		{Id = "SemiAutomaticPistol", Name = "Semi-Automatic Pistol", Damage = 24, Range = 105, FireRate = 3.0, Class = "Blaster"},
		{Id = "PumpShotgun", Name = "Pump Shotgun", Damage = 52, Range = 55, FireRate = 0.8, Class = "Blaster"},
		{Id = "BarrelShotgun", Name = "Barrel Shotgun", Damage = 48, Range = 48, FireRate = 0.75, Class = "Blaster"},
		{Id = "sk12", Name = "sk12", Damage = 32, Range = 68, FireRate = 2.2, Class = "Blaster"},
		{Id = "ump", Name = "ump", Damage = 19, Range = 95, FireRate = 8, Class = "Blaster"},
		{Id = "m416", Name = "m416", Damage = 20, Range = 120, FireRate = 9, Class = "Blaster"},
		{Id = "akm", Name = "akm", Damage = 25, Range = 112, FireRate = 7, Class = "Blaster"},
		{Id = "p90", Name = "p90", Damage = 17, Range = 100, FireRate = 11, Class = "Blaster"},
		{Id = "minimum", Name = "Mini Blaster", Damage = 14, Range = 100, FireRate = 14, Class = "Blaster"},
		{Id = "laserGun", Name = "Laser Gun", Damage = 30, Range = 135, FireRate = 4, Class = "Energy"},
		{Id = "rocketLauncher", Name = "Cocoa Rocket Launcher", Damage = 60, Range = 150, FireRate = 0.55, Class = "HeavyEnergy"},
		{Id = "grenadeLaucher", Name = "Candy Grenade Launcher", Damage = 48, Range = 120, FireRate = 0.7, Class = "HeavyEnergy"},
	},
})
