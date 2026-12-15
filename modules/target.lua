local ADDON_NAME, ns = ...

local Target = {}
ns.Target = Target

-- Values can be "secret" in restricted contexts: treat them as unknown instead of using them.
local function Readable(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return value
end

-- Snapshot of the current target: { exists, dead, hostile, creatureTypeID }.
function Target.Build()
    if not Readable(UnitExists("target")) then
        return { exists = false }
    end

    local hostile = false
    local reaction = Readable(UnitReaction("player", "target"))
    if reaction then
        -- 1 hated, 2 hostile, 3 unfriendly, 4 neutral: hostile or neutral; 5+ is friendly.
        hostile = reaction <= 4
    else
        hostile = Readable(UnitCanAttack("player", "target")) == true
    end

    local _, typeID = UnitCreatureType("target")
    typeID = Readable(typeID)
    if type(typeID) ~= "number" then typeID = nil end

    return {
        exists = true,
        dead = Readable(UnitIsDead("target")) == true,
        hostile = hostile,
        creatureTypeID = typeID,
    }
end
