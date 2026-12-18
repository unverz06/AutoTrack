local ADDON_NAME, ns = ...

local Eligibility = {}
ns.Eligibility = Eligibility

function Eligibility.IsHunter()
    local _, classFile = UnitClass("player")
    return classFile == "HUNTER"
end

-- The talent check is isolated here (research.md R5).
function Eligibility.HasTalent()
    if not (C_SpellBook and C_SpellBook.IsSpellKnown) then return false end
    for _, spellID in ipairs(ns.data.ImprovedTrackingSpellIDs) do
        if C_SpellBook.IsSpellKnown(spellID) then return true end
    end
    return false
end

function Eligibility.IsEligible()
    return Eligibility.IsHunter() and Eligibility.HasTalent()
end
