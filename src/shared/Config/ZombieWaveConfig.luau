-- Zombie Template names should match entries in ZombieRosterConfig.
-- Wave counts and difficulty schedules remain unconfigured until approved.
-- Populate only with owner-approved wave counts, creature unlock days and boss schedules.
-- Waves[day][difficulty] = {{Template = "Chocolate Walker", Count = approvedInteger}}
-- Difficulty keys: Easy, Medium, Hard, Insane. No balance values are invented.
return table.freeze({BalanceApproved = false, Waves = {}})