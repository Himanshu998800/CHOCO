-- Configure only approved NPC customer assets and spawn pacing.
-- TemplateName must exist under ServerStorage.ChocoChaosCustomerTemplates.
-- SpawnIntervalSeconds and MaxActiveCustomers must be approved before spawning begins.
return table.freeze({
	TemplateName = nil,
	SpawnIntervalSeconds = nil,
	MaxActiveCustomers = nil,
})