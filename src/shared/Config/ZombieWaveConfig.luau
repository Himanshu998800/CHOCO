-- Populate only with owner-approved wave counts, creature unlock days and boss schedules.
-- Waves[day][difficulty] = {{Template = "Chocolate Walker", Count = approvedInteger}}
-- Difficulty keys: Easy, Medium, Hard, Insane. No balance values are invented.
return table.freeze({Waves = {}})