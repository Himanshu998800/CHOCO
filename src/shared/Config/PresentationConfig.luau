-- Asset IDs stay empty until animations are authored and published by the experience owner.
-- Keep visual profiles separate from zombie gameplay stats.
return table.freeze({
	Profiles = table.freeze({
		Walker = table.freeze({Idle = "", Walk = "", Run = "", Attack = "", HitReact = "", Death = "", Spawn = ""}),
		Runner = table.freeze({Idle = "", Walk = "", Run = "", Attack = "", HitReact = "", Death = "", Spawn = ""}),
		Heavy = table.freeze({Idle = "", Walk = "", Run = "", Attack = "", HitReact = "", Death = "", Spawn = ""}),
		Crawler = table.freeze({Idle = "", Walk = "", Run = "", Attack = "", HitReact = "", Death = "", Spawn = ""}),
		Exploder = table.freeze({Idle = "", Walk = "", Run = "", Attack = "", HitReact = "", Death = "", Spawn = "", Special = ""}),
		Boss = table.freeze({Idle = "", Walk = "", Run = "", Attack = "", HitReact = "", Death = "", Spawn = "", Special = ""}),
	}),
	Customer = table.freeze({Idle = "", Walk = "", Eat = "", Happy = ""}),
	WeaponDefault = table.freeze({Equip = "", Idle = "", Use = "", Reload = ""}),
	Weapons = table.freeze({}),
	Sounds = table.freeze({
		ZombieSpawn = "", ZombieDeath = "", ZombieAttack = "", ZombieHit = "",
		ExploderWarning = "", ExploderBurst = "",
		MixerStart = "", MixerFinish = "", ChocolateEat = "",
		CustomerEnter = "", CustomerHappy = "",
		DayAmbience = "", NightAmbience = "", BloodMoonAmbience = "", BossNightAmbience = "", Sunrise = "",
	}),
	Playback = table.freeze({FadeTime = 0.18, MovementThreshold = 0.08, RunSpeedThreshold = 15}),
})
