local ADDON_NAME, ns = ...

local Eligibility = {}
ns.Eligibility = Eligibility

function Eligibility.IsHunter()
    local _, classFile = UnitClass("player")
    return classFile == "HUNTER"
end

-- The talent check is isolated here (research.md R5). While the Forever spell IDs of
-- "Improved Tracking" are unknown, a hunter who knows a hunter tracking counts as eligible.
function Eligibility.HasTalent()
    local ids = ns.data.ImprovedTrackingSpellIDs
    if #ids > 0 then
        if not (C_SpellBook and C_SpellBook.IsSpellKnown) then return false end
        for _, spellID in ipairs(ids) do
            if C_SpellBook.IsSpellKnown(spellID) then return true end
        end
        return false
    end

    for spellID in pairs(ns.Tracking.GetSnapshot().available) do
        if ns.data.HunterTrackingSet[spellID] then return true end
    end
    return false
end

function Eligibility.IsEligible()
    return Eligibility.IsHunter() and Eligibility.HasTalent()
end
