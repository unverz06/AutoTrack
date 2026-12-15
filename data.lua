local ADDON_NAME, ns = ...

local data = {}
ns.data = data

local function ReadOnly(source)
    return setmetatable({}, {
        __index = source,
        __newindex = function() error("AutoTrack: data tables are read-only", 2) end,
        __metatable = false,
    })
end

-- UnitCreatureType id -> spellID of the hunter tracking that matches it (Forever).
-- Creature types that are absent have no useful tracking.
local creatureTracking = {
    [1] = 1494,  -- Beast      -> Track Beasts
    [2] = 19879, -- Dragonkin  -> Track Dragonkin
    [3] = 19878, -- Demon      -> Track Demons
    [4] = 19880, -- Elemental  -> Track Elementals
    [5] = 19882, -- Giant      -> Track Giants
    [6] = 19884, -- Undead     -> Track Undead
    [7] = 19883, -- Humanoid   -> Track Humanoids
}
data.CreatureTracking = ReadOnly(creatureTracking)

local hunterTrackingSet = {}
for _, spellID in pairs(creatureTracking) do
    hunterTrackingSet[spellID] = true
end
data.HunterTrackingSet = ReadOnly(hunterTrackingSet)

-- Rank spell IDs of the "Improved Tracking" talent on Forever. Still to be read in game
-- (research.md R5): while empty, eligibility falls back to "knows a hunter tracking".
data.ImprovedTrackingSpellIDs = {}

-- UnitCreatureType ids, in order, with the locale key of their name (used by /at test,
-- where there is no real unit to ask).
data.CreatureTypes = {
    { id = 1, key = "CREATURE_BEAST" },
    { id = 2, key = "CREATURE_DRAGONKIN" },
    { id = 3, key = "CREATURE_DEMON" },
    { id = 4, key = "CREATURE_ELEMENTAL" },
    { id = 5, key = "CREATURE_GIANT" },
    { id = 6, key = "CREATURE_UNDEAD" },
    { id = 7, key = "CREATURE_HUMANOID" },
    { id = 8, key = "CREATURE_CRITTER" },
    { id = 9, key = "CREATURE_MECHANICAL" },
    { id = 10, key = "CREATURE_NOT_SPECIFIED" },
    { id = 11, key = "CREATURE_TOTEM" },
    { id = 12, key = "CREATURE_NON_COMBAT_PET" },
    { id = 13, key = "CREATURE_GAS_CLOUD" },
    { id = 14, key = "CREATURE_WILD_PET" },
}

-- Test cases of /at test. Expected spellIDs are written out on purpose, not read from
-- CreatureTracking, so that a typo in that table is caught.
-- A case overrides a base context: `false` removes a field, `availableExcept` removes one
-- spell from the available set. Spell 2580 is Find Minerals (a gathering tracking).
local hostileBeast = { exists = true, dead = false, hostile = true, creatureTypeID = 1 }

data.TestCases = {
    decide = {
        { name = "decide: addon disabled", ctx = { enabled = false }, expect = { kind = "none", reason = "disabled" } },
        { name = "decide: pause key held", ctx = { paused = true }, expect = { kind = "none", reason = "paused" } },
        { name = "decide: not eligible", ctx = { eligible = false }, expect = { kind = "none", reason = "ineligible" } },
        { name = "decide: no target", ctx = { target = false }, expect = { kind = "none", reason = "no-target" } },
        { name = "decide: target does not exist", ctx = { target = { exists = false } }, expect = { kind = "none", reason = "no-target" } },
        { name = "decide: dead target", ctx = { target = { exists = true, dead = true, hostile = true, creatureTypeID = 1 } }, expect = { kind = "none", reason = "dead" } },
        { name = "decide: friendly target", ctx = { target = { exists = true, dead = false, hostile = false, creatureTypeID = 7 } }, expect = { kind = "none", reason = "not-hostile" } },
        { name = "decide: unreadable creature type", ctx = { target = { exists = true, dead = false, hostile = true } }, expect = { kind = "none", reason = "unknown-type" } },
        { name = "decide: type without tracking", ctx = { target = { exists = true, dead = false, hostile = true, creatureTypeID = 9 } }, expect = { kind = "none", reason = "no-useful-tracking" } },
        { name = "decide: tracking not learned", ctx = { target = hostileBeast, availableExcept = 1494 }, expect = { kind = "none", reason = "unavailable" } },
        { name = "decide: already active", ctx = { target = hostileBeast, active = { hunterSpellID = 1494 } }, expect = { kind = "none", reason = "already-active" } },
        { name = "decide: gathering kept out of combat", ctx = { target = hostileBeast, active = { gatheringSpellID = 2580 } }, expect = { kind = "none", reason = "gathering-protected" } },
        { name = "decide: gathering replaced in combat", ctx = { target = hostileBeast, inCombat = true, active = { gatheringSpellID = 2580 } }, expect = { kind = "switch", spellID = 1494 } },
        { name = "decide: hunter tracking replaced out of combat", ctx = { target = hostileBeast, active = { hunterSpellID = 19883 } }, expect = { kind = "switch", spellID = 1494 } },
        { name = "decide: Beast", ctx = { target = { exists = true, dead = false, hostile = true, creatureTypeID = 1 } }, expect = { kind = "switch", spellID = 1494 } },
        { name = "decide: Dragonkin", ctx = { target = { exists = true, dead = false, hostile = true, creatureTypeID = 2 } }, expect = { kind = "switch", spellID = 19879 } },
        { name = "decide: Demon", ctx = { target = { exists = true, dead = false, hostile = true, creatureTypeID = 3 } }, expect = { kind = "switch", spellID = 19878 } },
        { name = "decide: Elemental", ctx = { target = { exists = true, dead = false, hostile = true, creatureTypeID = 4 } }, expect = { kind = "switch", spellID = 19880 } },
        { name = "decide: Giant", ctx = { target = { exists = true, dead = false, hostile = true, creatureTypeID = 5 } }, expect = { kind = "switch", spellID = 19882 } },
        { name = "decide: Undead", ctx = { target = { exists = true, dead = false, hostile = true, creatureTypeID = 6 } }, expect = { kind = "switch", spellID = 19884 } },
        { name = "decide: Humanoid", ctx = { target = { exists = true, dead = false, hostile = true, creatureTypeID = 7 } }, expect = { kind = "switch", spellID = 19883 } },
    },
    -- Base restore context: tracking 2580 was active before the combat, 1494 is active now.
    restore = {
        { name = "restore: addon disabled", ctx = { enabled = false }, expect = { kind = "none", reason = "disabled" } },
        { name = "restore: manual change in combat", ctx = { restoreCancelled = true }, expect = { kind = "none", reason = "manual-change" } },
        { name = "restore: nothing remembered", ctx = { preCombatSpellID = false }, expect = { kind = "none", reason = "no-snapshot" } },
        { name = "restore: tracking no longer available", ctx = { availableExcept = 2580 }, expect = { kind = "none", reason = "unavailable" } },
        { name = "restore: already active", ctx = { activeSpellID = 2580 }, expect = { kind = "none", reason = "already-active" } },
        { name = "restore: previous tracking comes back", ctx = {}, expect = { kind = "switch", spellID = 2580 } },
        { name = "restore: pause key does not matter", ctx = { paused = true }, expect = { kind = "switch", spellID = 2580 } },
    },
    -- Extra targets of the real phase, besides one target per creature type.
    realTargets = {
        { key = "TEST_CASE_FRIENDLY", target = { exists = true, dead = false, hostile = false, creatureTypeID = 7 }, reason = "not-hostile" },
        { key = "TEST_CASE_DEAD", target = { exists = true, dead = true, hostile = true, creatureTypeID = 1 }, reason = "dead" },
    },
}
