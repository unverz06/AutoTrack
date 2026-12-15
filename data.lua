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
