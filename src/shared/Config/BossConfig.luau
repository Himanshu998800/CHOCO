-- Boss IDs must match entries in BossRosterConfig. Add approved rig templates and day schedules here.
-- Boss templates must be rigged models in ServerStorage.ChocoChaosBossTemplates.
-- Each model must include HumanoidRootPart, Humanoid, MaxHealth, MoveSpeed,
-- AttackDamage, AttackRange, and AttackCooldown attributes.
return table.freeze({
	BalanceApproved = false,
	Bosses = {},
	BossesByDay = {},
	FinalBossId = nil,
})